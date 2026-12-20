# Secret Santa Web App

A mobile-friendly Next.js + Supabase starter for private online Secret Santa exchanges.

## What is included
- Email magic-link authentication
- Create events and set a per-person INR gift budget
- Invite code / WhatsApp invite sharing
- Participant registration and optional wishlist
- Server-side, atomic random assignment via Supabase Postgres function
- RLS policy intended to let each participant read only their own assignment

## Before launch: important security review
This is a deployable starter, not a security-audited commercial product. Test with separate accounts before inviting a real group. The event organiser can see participant names and wishlists. Assignment pairings are not exposed to the organiser through the app's normal UI or RLS select policy. The SQL function uses a random cyclic permutation, so no participant is assigned to themselves and every recipient is assigned exactly once.

## 1. Create Supabase project
1. Go to https://supabase.com and create a free project.
2. Choose a strong database password and keep it private.
3. Open SQL Editor → New query.
4. Paste all contents of `supabase/schema.sql` and run it.
5. Open Project Settings → API. Copy Project URL and `anon` / publishable key.

## 2. Configure email authentication
1. In Supabase, open Authentication → URL Configuration.
2. During local development set Site URL to `http://localhost:3000`.
3. Add `http://localhost:3000/auth/callback` to Redirect URLs.
4. For production, add your Vercel URL and `https://YOUR-VERCEL-DOMAIN/auth/callback`.
5. Supabase's built-in email sender has low rate limits; configure custom SMTP before a larger event.

## 3. Run locally
Install Node.js 20+ and Git. Extract this ZIP, open a terminal in the folder:
```bash
npm install
cp .env.example .env.local
```
Edit `.env.local` with your Supabase Project URL and anon/publishable key.
```bash
npm run dev
```
Open http://localhost:3000

## 4. Deploy free on Vercel
1. Create a GitHub account and a new empty repository.
2. Upload/push this project folder to GitHub (do not upload `.env.local`).
3. Sign in at https://vercel.com with GitHub → Add New → Project → import the repository.
4. In Vercel Project Settings → Environment Variables, add:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`
5. Deploy. Copy the assigned `https://....vercel.app` URL.
6. In Supabase Authentication → URL Configuration, set Site URL to that URL and add `https://YOUR-VERCEL-DOMAIN/auth/callback` to Redirect URLs.
7. Redeploy if environment variables were added after first deployment.

## 5. Test before sharing
Use at least three separate email accounts (one per participant):
- Create an event with account A.
- Copy invite link and join with accounts B and C (and A as a participant if desired).
- Ensure at least three people are registered.
- Run the draw once.
- Sign in as each participant and open `/dashboard`; verify each sees one recipient and no one sees their own name.
- Test WhatsApp invitation link on a phone.

## Current scope / next improvements
This starter provides the event creation, invitation, joining, draw, and private assignment foundation. The participant dashboard currently reads assignments, but the UI can be expanded with participant event lists, edit profile/wishlist, exclusion pairs, reminders, delivery tracking, and organiser cancellation. WhatsApp sharing uses click-to-chat links; automated WhatsApp messages require WhatsApp Business Platform approval and credentials.

## Cost
Supabase and Vercel both have free tiers, subject to their current limits and policies. A custom domain is optional; Vercel provides a `vercel.app` address.
