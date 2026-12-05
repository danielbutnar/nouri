# Cloud sync setup

Done on 2026-12-05: project `nouri` (ref `ojgoequubgtcjiywgoqa`, Central EU Frankfurt, free), setup.sql run, Site URL and redirect URLs set, publishable key in index.html. Supabase only allows editing email templates after custom SMTP is set, so users get a sign-in **link** (Nouri handles it); adding SMTP later and the template below turns on 6-digit codes.

## Original steps

Cloud sync is built into Nouri but stays hidden until it is connected to a Supabase project. Supabase's free plan is enough.

1. Go to https://supabase.com, choose **Start your project**, and sign up (you can use **Continue with GitHub**).
2. **New project**: name `nouri`, a strong database password (save it in your password manager; Nouri never needs it), region **Central EU (Frankfurt)**, plan **Free**. Wait about a minute while it starts.
3. **SQL Editor → New query**: paste everything from `supabase/setup.sql`, then **Run**. It should say "Success. No rows returned".
4. **Authentication → Emails (Templates)**: open **Magic Link**, and also **Confirm signup**. In each, replace the body with:

   ```html
   <h2>Your Nouri code</h2>
   <p>Enter this code in Nouri to sign in:</p>
   <p style="font-size:28px;font-weight:700;letter-spacing:4px">{{ .Token }}</p>
   <p>It expires in 1 hour. If you did not ask for it, ignore this email.</p>
   ```

   Set the subject to `Your Nouri code`, then save.
5. **Authentication → URL Configuration**: set **Site URL** to `https://danielbutnar.github.io/nouri/`.
6. **Project Settings → API** (or **Connect**): copy the **Project URL** and the **anon / publishable** key. Both are meant to be public, so they are safe to paste into the chat. **Never** share the `service_role` / secret key.

Send those two values to Claude. It fills in `SUPA` in `index.html`, tests a real sign-in, and publishes.

## Before sharing widely

Supabase's built-in email sender only allows a few emails per hour. Before many people use sync, add a free email sender (for example Resend, 3,000 emails a month free) under **Authentication → Emails → SMTP Settings**.

Free projects pause after about a week with no activity at all. Any sign-in or sync counts as activity. If the project is paused, restore it from the Supabase dashboard; no data is lost.
