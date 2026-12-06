# Settliv Supabase Email & Auth Configuration

## 1. Email Templates
In **Supabase Dashboard → Authentication → Emails → Templates**:

1. **Confirm signup**:
   - **Subject**: `Confirm your Settliv email`
   - **Body**: Paste the full contents of `confirm-signup.html`.
2. **Reset password**:
   - **Subject**: `Reset your Settliv password`
   - **Body**: Paste the full contents of `reset-password.html`.

Click **Save** on each template.

## 2. URL Configuration
In **Supabase Dashboard → Authentication → URL Configuration**:
- **Site URL**: `https://settliv.vercel.app`
- **Redirect URLs**:
  - `https://settliv.vercel.app/**`
  - `http://localhost:*/**`

Click **Save**.

## 3. Email Provider
In **Supabase Dashboard → Authentication → Sign In / Providers → Email**:
- Ensure **Confirm email** is **ON**.

## 4. Rate Limits
In **Supabase Dashboard → Authentication → Rate Limits**:
- Set **Rate limit for sending emails** to at least `30` per hour.

## 5. How to Test
1. **Signup confirmation (same browser)**: Sign up with a real email → check inbox → click **Confirm email** → lands in `/app/` signed in.
2. **Signup confirmation (cross-browser / code)**: Sign up in Browser A → copy the 6-digit code from the email → paste into **Enter the 6-digit code** in Browser A (or open the link in Browser B, see `"Your email is confirmed. Please sign in with your email and password."`, and sign in).
3. **Forgot password (link)**: On Sign in → Email tab → **Forgot password?** → enter email → click **Reset password** in email → lands on Set New Password screen.
4. **Forgot password (code)**: On Forgot password → **Enter the 6-digit code from the email** → enter code + new password → **Reset password**.
