# Imprint, by Mudra

*See what you made possible.*

A prototype impact dashboard for [Mudra](https://www.instagram.com/mudra_ap/), a small volunteer-run initiative that sets up science and computer labs and runs classes in government schools in Tirupati, Andhra Pradesh.

A small NGO already runs on WhatsApp. Imprint turns that into three things:

- **For everyone:** a public impact story, split into what we build (labs) and what we run (classes)
- **For each donor and volunteer:** a personal page, sent as a link, showing what their contribution became
- **For the team:** WhatsApp chat import, weekly to-dos, targets vs achievement, and insights

## Try it

Download `index.html` and open it in a browser. There is no build step. Fonts and JSZip load from CDNs.

The team view is hidden: **tap the logo five times.**

## How AI is used

An exported WhatsApp chat is parsed in the browser, phone numbers are stripped, and Claude extracts donations and classes for a human to review. Nothing is saved until confirmed. Live AI works when the page runs as a Claude artifact. Opened locally, the sample chat uses a saved reading.

## What this prototype is not

- History, donors, messages, volunteers and targets are sample data. Locations outside Tirupati are imagined.
- There is no backend. State is stored in the viewer's browser.
- The team view is hidden, not secured, and personal links are guessable. A real version needs auth, a database and random links.

Built with Claude Code for the 10x Impact Labs AI Changemaker programme.

## Backend setup (Supabase)

Without a backend the app runs as a browser-only demo. To turn on the real backend:

1. Create a Supabase project. Under **Authentication → Providers → Email**, turn **off** "Allow new users to sign up".
2. In the SQL editor, run `supabase/migrations/001_init.sql`.
3. Add your team: `insert into team_members(email) values ('you@example.com');` (lowercase), then create each user under **Authentication → Users → Invite**.
4. Deploy the AI function:
   ```
   supabase functions deploy parse-chat --project-ref <ref>
   supabase secrets set ANTHROPIC_API_KEY=sk-ant-... --project-ref <ref>
   ```
5. In `index.html`, set `CFG.url` and `CFG.anon` (Project settings → API). The anon key is safe to publish; row-level security protects the data.
6. Add your site URL under **Authentication → URL Configuration** so sign-in links return to it.

How it works: the public page reads an anonymised snapshot (amounts only, no donor names) through an RPC. Personal links use random tokens (`#for-<token>`, `#thanks-<token>`). The team view needs an email sign-in link and an entry in `team_members`. The Claude call runs in the `parse-chat` Edge Function, so the API key never reaches the browser.
