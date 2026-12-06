-- Settliv Groups & Invites Hardening (idempotent, additive, non-destructive)
-- Run in Supabase Dashboard > SQL Editor.
-- Rollback note at bottom.

-- 1. Ensure join_code generator uses unambiguous 8-char alphabet (A-Z, 2-9 without I, L, O, 0, 1)
create or replace function public._generate_join_code()
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  alphabet constant text := '23456789ABCDEFGHJKMNPQRSTUVWXYZ';
  result text := '';
  i int;
  candidate text;
begin
  loop
    result := '';
    for i in 1..8 loop
      result := result || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1);
    end loop;
    select g.join_code into candidate from public.groups g where g.join_code = result limit 1;
    exit when candidate is null;
  end loop;
  return result;
end;
$$;

-- 2. Backfill any non-personal groups lacking owner_id or join_code
update public.groups
set owner_id = user_id
where owner_id is null;

update public.groups
set join_code = public._generate_join_code()
where (join_code is null or trim(join_code) = '')
  and coalesce(is_personal, false) = false;

-- 3. Creator triggers: auto-assign join_code/owner_id and add creator as owner in group_members
create or replace function public._tg_groups_before_insert()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.owner_id is null then
    new.owner_id := coalesce(auth.uid(), new.user_id);
  end if;
  if coalesce(new.is_personal, false) = false
     and (new.join_code is null or trim(new.join_code) = '') then
    new.join_code := public._generate_join_code();
  end if;
  return new;
end;
$$;

drop trigger if exists trg_groups_before_insert on public.groups;
create trigger trg_groups_before_insert
  before insert on public.groups
  for each row
  execute function public._tg_groups_before_insert();

create or replace function public._tg_groups_after_insert()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_owner uuid := coalesce(new.owner_id, new.user_id, auth.uid());
begin
  if coalesce(new.is_personal, false) = false and v_owner is not null then
    insert into public.group_members (group_id, user_id, role)
    values (new.id, v_owner, 'owner')
    on conflict (group_id, user_id) do nothing;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_groups_after_insert on public.groups;
create trigger trg_groups_after_insert
  after insert on public.groups
  for each row
  execute function public._tg_groups_after_insert();

-- 4. Restrict direct client inserts into group_members (must go through SECURITY DEFINER RPCs/triggers)
drop policy if exists "group_members_select" on public.group_members;
create policy "group_members_select"
  on public.group_members for select
  to authenticated
  using (public.is_group_member(group_id));

drop policy if exists "group_members_insert" on public.group_members;
create policy "group_members_insert"
  on public.group_members for insert
  to authenticated
  with check (false);

-- Ensure invitees can read their own pending invites
drop policy if exists "group_invites_select" on public.group_invites;
create policy "group_invites_select"
  on public.group_invites for select
  to authenticated
  using (
    invitee_id = auth.uid()
    or inviter_id = auth.uid()
    or public.is_group_admin(group_id)
  );

-- 5. Helper to normalize join code in SQL
create or replace function public._normalize_join_code(p_code text)
returns text
language sql
immutable
as $$
  select upper(regexp_replace(coalesce(p_code, ''), '[\s-]+', '', 'g'));
$$;

-- 6. preview_group_by_code(p_code text) -> returns only name, avatar, member_count, status flags
create or replace function public.preview_group_by_code(p_code text)
returns table (
  id text,
  name text,
  avatar text,
  member_count int,
  is_archived boolean,
  is_member boolean,
  join_code_enabled boolean
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_code text := public._normalize_join_code(p_code);
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Authentication required';
  end if;
  if length(v_code) <> 8 then
    raise exception 'INVALID_CODE: Join code must be 8 characters.';
  end if;

  return query
  select
    g.id,
    g.name,
    coalesce(g.avatar_emoji, g.emoji, '')::text as avatar,
    coalesce(
      (select count(*)::int from public.group_members gm where gm.group_id = g.id),
      coalesce(array_length(g.member_ids, 1), 1)
    ) as member_count,
    coalesce(g.is_archived, false) as is_archived,
    exists (
      select 1 from public.group_members gm
      where gm.group_id = g.id and gm.user_id = v_uid
    ) as is_member,
    coalesce(g.join_code_enabled, true) as join_code_enabled
  from public.groups g
  where g.join_code = v_code
    and coalesce(g.is_personal, false) = false
  limit 1;
end;
$$;

-- 7. join_group_by_code(p_code text) + keep rpc_join_by_code(p_code text) in sync
create or replace function public.join_group_by_code(p_code text)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_code text := public._normalize_join_code(p_code);
  v_attempt public.group_join_attempts%rowtype;
  v_group record;
  v_uid uuid := auth.uid();
  v_uid_text text := auth.uid()::text;
begin
  if v_uid is null then
    raise exception 'Authentication required';
  end if;

  select * into v_attempt
  from public.group_join_attempts
  where user_id = v_uid;

  if found and v_attempt.window_start > (now() - interval '1 hour') and v_attempt.fail_count >= 10 then
    raise exception 'RATE_LIMITED: Too many failed attempts. Try again in an hour.';
  end if;

  select g.id, coalesce(g.is_archived, false) as is_archived, coalesce(g.join_code_enabled, true) as join_code_enabled
  into v_group
  from public.groups g
  where g.join_code = v_code
    and coalesce(g.is_personal, false) = false
  limit 1;

  if v_group.id is null or v_group.join_code_enabled = false then
    insert into public.group_join_attempts (user_id, window_start, fail_count)
    values (v_uid, now(), 1)
    on conflict (user_id) do update
      set fail_count = case
            when group_join_attempts.window_start <= (now() - interval '1 hour') then 1
            else group_join_attempts.fail_count + 1
          end,
          window_start = case
            when group_join_attempts.window_start <= (now() - interval '1 hour') then now()
            else group_join_attempts.window_start
          end;
    raise exception 'INVALID_CODE: Invalid or disabled join code.';
  end if;

  -- Already a member -> return group id cleanly without error
  if exists (select 1 from public.group_members gm where gm.group_id = v_group.id and gm.user_id = v_uid) then
    delete from public.group_join_attempts where user_id = v_uid;
    return v_group.id;
  end if;

  if v_group.is_archived then
    raise exception 'GROUP_ARCHIVED: This group has been archived.';
  end if;

  delete from public.group_join_attempts where user_id = v_uid;

  insert into public.group_members (group_id, user_id, role)
  values (v_group.id, v_uid, 'member')
  on conflict (group_id, user_id) do nothing;

  update public.groups
  set member_ids = array_append(member_ids, v_uid_text)
  where id = v_group.id
    and not (v_uid_text = any(coalesce(member_ids, '{}')));

  return v_group.id;
end;
$$;

create or replace function public.rpc_join_by_code(p_code text)
returns text
language sql
security definer
set search_path = public
as $$
  select public.join_group_by_code(p_code);
$$;

-- 8. invite_user_to_group(p_group_id text, p_username text)
create or replace function public.invite_user_to_group(p_group_id text, p_username text)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_uname text := lower(trim(leading '@' from trim(coalesce(p_username, ''))));
  v_target record;
  v_invite_id uuid;
begin
  if v_uid is null then
    raise exception 'Authentication required';
  end if;
  if not public.is_group_member(p_group_id) then
    raise exception 'NOT_MEMBER: Only group members can send invites.';
  end if;
  if v_uname = '' then
    raise exception 'USER_NOT_FOUND: Enter a username.';
  end if;

  select p.id, coalesce(p.allow_username_invites, true) as allow_invites
  into v_target
  from public.profiles p
  where lower(p.username) = v_uname
  limit 1;

  if v_target.id is null then
    raise exception 'USER_NOT_FOUND: No user found with that username.';
  end if;
  if v_target.id = v_uid then
    raise exception 'SELF_INVITE: You cannot invite yourself.';
  end if;
  if not v_target.allow_invites then
    raise exception 'INVITES_DISABLED: This user is not accepting username invites.';
  end if;
  if exists (select 1 from public.group_members gm where gm.group_id = p_group_id and gm.user_id = v_target.id) then
    raise exception 'ALREADY_MEMBER: This user is already a member of the group.';
  end if;
  if exists (
    select 1 from public.group_invites gi
    where gi.group_id = p_group_id
      and gi.invitee_id = v_target.id
      and gi.status = 'pending'
      and gi.expires_at > now()
  ) then
    raise exception 'ALREADY_INVITED: An invite is already pending for this user.';
  end if;

  insert into public.group_invites (group_id, inviter_id, invitee_id, status)
  values (p_group_id, v_uid, v_target.id, 'pending')
  returning id into v_invite_id;

  return v_invite_id;
end;
$$;

-- 9. respond_to_invite(p_invite_id uuid, p_accept boolean) + rpc_get_incoming_invites()
create or replace function public.respond_to_invite(p_invite_id uuid, p_accept boolean)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_inv public.group_invites%rowtype;
  v_uid_text text := auth.uid()::text;
begin
  if v_uid is null then
    raise exception 'Authentication required';
  end if;

  select * into v_inv
  from public.group_invites
  where id = p_invite_id
    and invitee_id = v_uid
  limit 1;

  if not found then
    raise exception 'INVITE_NOT_FOUND: Invite not found.';
  end if;
  if v_inv.status <> 'pending' then
    raise exception 'INVITE_USED: This invite has already been handled.';
  end if;

  if p_accept then
    insert into public.group_members (group_id, user_id, role)
    values (v_inv.group_id, v_uid, 'member')
    on conflict (group_id, user_id) do nothing;

    update public.groups
    set member_ids = array_append(member_ids, v_uid_text)
    where id = v_inv.group_id
      and not (v_uid_text = any(coalesce(member_ids, '{}')));

    update public.group_invites
    set status = 'accepted', responded_at = now()
    where id = p_invite_id;
  else
    update public.group_invites
    set status = 'declined', responded_at = now()
    where id = p_invite_id;
  end if;

  return v_inv.group_id;
end;
$$;

create or replace function public.rpc_get_incoming_invites()
returns table (
  id uuid,
  group_id text,
  group_name text,
  inviter_id uuid,
  inviter_name text,
  invitee_id uuid,
  status text,
  created_at timestamptz,
  expires_at timestamptz
)
language sql
security definer
set search_path = public
as $$
  select
    gi.id,
    gi.group_id,
    coalesce(g.name, 'Shared group') as group_name,
    gi.inviter_id,
    coalesce(p.display_name, p.username, 'Group member') as inviter_name,
    gi.invitee_id,
    gi.status,
    gi.created_at,
    gi.expires_at
  from public.group_invites gi
  left join public.groups g on g.id = gi.group_id
  left join public.profiles p on p.id = gi.inviter_id
  where gi.invitee_id = auth.uid()
    and gi.status = 'pending'
    and gi.expires_at > now()
  order by gi.created_at desc;
$$;

-- 10. Explicit table & RPC GRANTs (revoke from public/anon, grant to authenticated)
grant select, insert, update, delete on public.group_members to authenticated;
grant select, insert, update, delete on public.group_invites to authenticated;
grant select, insert, update, delete on public.group_join_attempts to authenticated;
grant usage on all sequences in schema public to authenticated;

revoke all on function public.preview_group_by_code(text) from public, anon;
grant execute on function public.preview_group_by_code(text) to authenticated;

revoke all on function public.join_group_by_code(text) from public, anon;
grant execute on function public.join_group_by_code(text) to authenticated;

revoke all on function public.rpc_join_by_code(text) from public, anon;
grant execute on function public.rpc_join_by_code(text) to authenticated;

revoke all on function public.invite_user_to_group(text, text) from public, anon;
grant execute on function public.invite_user_to_group(text, text) to authenticated;

revoke all on function public.respond_to_invite(uuid, boolean) from public, anon;
grant execute on function public.respond_to_invite(uuid, boolean) to authenticated;

revoke all on function public.rpc_get_incoming_invites() from public, anon;
grant execute on function public.rpc_get_incoming_invites() to authenticated;

-- ROLLBACK NOTE:
-- To roll back, drop triggers trg_groups_before_insert / trg_groups_after_insert on public.groups,
-- drop the new functions (preview_group_by_code, join_group_by_code, invite_user_to_group,
-- respond_to_invite, rpc_get_incoming_invites, _normalize_join_code), and restore the prior
-- group_members_insert policy from supabase/migrations/202611270004_sharing.sql.
