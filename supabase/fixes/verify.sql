-- Read-only verification queries for Settliv groups & invites
-- Run after 2026-12-05_groups_invites.sql in Supabase Dashboard > SQL Editor.

-- 1. RLS Policies on group-related tables
select schemaname, tablename, policyname, cmd, roles, qual, with_check
from pg_policies
where schemaname = 'public'
  and tablename in ('groups', 'group_members', 'group_invites', 'group_join_attempts')
order by tablename, policyname;

-- 2. Table grants for authenticated
select table_schema, table_name, grantee, privilege_type
from information_schema.role_table_grants
where table_schema = 'public'
  and table_name in ('groups', 'group_members', 'group_invites', 'group_join_attempts')
  and grantee in ('authenticated', 'anon', 'PUBLIC')
order by table_name, grantee, privilege_type;

-- 3. Group functions & SECURITY DEFINER status
select
  n.nspname as schema_name,
  p.proname as function_name,
  p.prosecdef as security_definer,
  pg_get_function_identity_arguments(p.oid) as args
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in (
    '_generate_join_code',
    '_normalize_join_code',
    '_tg_groups_before_insert',
    '_tg_groups_after_insert',
    'is_group_member',
    'is_group_admin',
    'preview_group_by_code',
    'join_group_by_code',
    'rpc_join_by_code',
    'invite_user_to_group',
    'respond_to_invite',
    'rpc_respond_invite',
    'rpc_invite_user',
    'rpc_get_incoming_invites'
  )
order by p.proname;

-- 4. Function execute privileges
select
  routine_schema,
  routine_name,
  grantee,
  privilege_type
from information_schema.routine_privileges
where routine_schema = 'public'
  and routine_name in (
    'preview_group_by_code',
    'join_group_by_code',
    'rpc_join_by_code',
    'invite_user_to_group',
    'respond_to_invite',
    'rpc_get_incoming_invites',
    'is_group_member',
    'is_group_admin'
  )
order by routine_name, grantee;

-- 5. Triggers on public.groups
select trigger_name, event_manipulation, action_timing, action_statement
from information_schema.triggers
where event_object_schema = 'public'
  and event_object_table = 'groups'
order by trigger_name;
