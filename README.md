# Tram Caroling 🚋🎄

A mobile-first PWA for a Hong Kong Island tram caroling event: participants ride a 2-hour tram loop from
the Whitty Street Tram Depot to Causeway Bay, round Happy Valley and back to Whitty Street while singing
carols and praying for each district they pass.

## Features

| Tab | What it does |
| --- | --- |
| **Route** (`/ride`) | Leaflet + OpenStreetMap map of the tram line, split into districts. Each phone uses its own GPS, snaps to the tram line and shows the **current district and its prayer items**, plus a preview of the next one. A host "district override" wins over GPS. A **Simulate** mode lets you scrub/play along the route for testing. |
| **Songs** | Song list and song pages with lyrics + chords (ChordPro), show/hide chords, transpose, adjustable text size and optional score (PDF/image). The **current song and section** chosen by the host is pinned in a live banner on every screen and highlighted in the lyrics. |
| **People** | All participants are listed (signed-in users only), with profile pages (gender, ideal day off, MBTI, opt-in social links). Shows your prayer partner once the session has started. |
| **Me** | Sign in with a personal **sign-in ID** (e.g. `ABCD-EFGH`, sent to each participant before the event) and profile editing: name, photo, church/group, gender, MBTI, bio, social accounts (ideal day off is shown read-only from the registration form), plus your private prayer-partner card (conversation starter + prayer request; read-only, set from the form import). Participants cannot hide themselves from the list. |
| **Admin** | Host controls (visible to admins): set current song + section, override the district for everyone, broadcast an announcement; import form responses (.xlsx/.csv) or add participants manually, copy/download sign-in IDs; pair prayer partners and **start the prayer partner session**. |
| **Song controls** (`/admin`) | Song leaders can set or clear the current song and section, and send or clear announcements. They keep Guide, Route, Sing, and Me, but cannot open the People list, see other people's profiles or prayer partner information, change the district, or manage participants. |

Also: dark mode, large readable text, "Keep screen on" (Screen Wake Lock), installable PWA with a
service worker for the app shell, and last-loaded songs/prayer items cached on the device for
patchy mobile reception.

**Stack:** Next.js 14 (App Router, TypeScript) · Tailwind CSS · Leaflet · Supabase (Auth, Postgres + RLS, Realtime, Storage) · Vercel.

Lyrics/chords are rendered by a small built-in ChordPro parser (`src/lib/chordpro.ts`) supporting
`{title}`, `{subtitle}`, `{key}`, `{comment}`, `{start_of_verse|chorus|bridge: Label}` / `{end_of_…}`
and inline `[Chord]` markers. Use `{arrangement: Verse 1, Chorus, Verse 2, Chorus}` to choose the
performance order. Each name must match a unique section label; repeated entries get separate host
cues such as `Chorus (2)`.

## Quick start (demo mode — no backend needed)

```bash
npm install
npm run dev
```

Open http://localhost:3000. Without Supabase environment variables the app runs in **demo mode**:
sample districts, carols and participants are bundled, the roster and your profile are stored in `localStorage`,
and host changes sync live between tabs of the same browser (open `/admin` in one tab and
`/songs` in another). Sign in on **Me** with one of the demo sign-in IDs shown there, and use
**Admin → Enable host mode (demo)** to try admin features.

## Supabase setup

1. Create a project at https://supabase.com (free tier is fine).
2. Apply the schema and seed data — either:
   - **Dashboard:** open *SQL Editor*, paste and run each file in
     [`supabase/migrations/`](supabase/migrations) in filename order,
     then [`supabase/seed.sql`](supabase/seed.sql); or
   - **CLI:** `npx supabase link --project-ref <ref>` then `npx supabase db push` and run
     `seed.sql` in the SQL editor (or `npx supabase db reset` against a local stack, which applies both).

   > The `…_participants.sql` migration replaces email sign-in with sign-in IDs and **resets all
   > existing profiles and host roles**.
3. **Auth → Providers → Anonymous sign-ins:** enable it. Each device signs in anonymously and is then
   linked to a participant by their sign-in ID (email sign-in is not used).
4. Copy `.env.example` to `.env.local` and fill in *Project Settings → API*:
   ```
   NEXT_PUBLIC_SUPABASE_URL=https://xxxx.supabase.co
   NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJ...
   NEXT_PUBLIC_EVENT_ID=00000000-0000-0000-0000-000000000001
   ```
5. Hosts: copy [`supabase/hosts.example.sql`](supabase/hosts.example.sql) to `supabase/hosts.local.sql`
   (git-ignored, so names stay out of this public repo), fill in the hosts' names and run it in the SQL
   editor; it returns each host's sign-in ID. Look them up again later with
   ```sql
   select p.display_name, c.code from public.event_roles r
   join public.profiles p on p.id = r.profile_id
   join public.sign_in_codes c on c.profile_id = p.id
   where r.role = 'admin';
   ```
   To add another host: `select public.create_host('00000000-0000-0000-0000-000000000001', 'Their Name');`
   (promotes an existing participant with that name, or creates one; returns their sign-in ID).
6. Sign in on **Me** with a host's ID, open **Admin**, and upload the Google Form responses (.xlsx or .csv
   export). Each participant gets a profile pre-filled from *Your name*, *Gender*, *ideal day off*, *MBTI* and
   their prayer-partner answers, plus a unique sign-in ID to send them. Re-upload the latest file any time:
   responses already imported are skipped (except *ideal day off*, which is re-synced from the file — participants
   can't edit it), and a response whose name matches a participant without form
   data (e.g. a host) fills in that profile.
7. In **Admin → Participants & sign-in IDs**, change a person's role to **Song leader**. For a new person,
   use **Add participant** first. Change the role back to **Participant** to remove song controls. The role applies
   to all devices using that sign-in ID; open or reload the app to pick up the change. The sign-in ID and Me
   profile stay the same.

For existing deployments, apply `supabase/migrations/20261208000000_lock_profile_visibility.sql`
with the updated app. It sets all existing profiles to `visible = true` (including previous opt-outs),
enforces visibility for future profiles, and prevents participants from changing it. Older open
clients may need to reload before saving profile edits.

For Song leader support, apply `supabase/migrations/20261213010000_song_leader.sql` before deploying the
updated app. No accounts change roles when the migration runs.

To update the song arrangements in an existing deployment, deploy the updated app and run only
the `Song arrangements` statement in [`supabase/seed.sql`](supabase/seed.sql) in the SQL Editor.
The statement replaces the ChordPro for the eight affected songs in the seeded event; back up any
custom lyrics or chords for those songs first. Other song metadata, score URLs, and event data are
left unchanged. Reload open clients and reselect the active song if its section labels changed.

### Data model

| Table | Purpose | Access (RLS) |
| --- | --- | --- |
| `events` | Event name/date | read: everyone · write: event admins |
| `districts` | Name, Chinese name, order, start point on the tram line, local story (`story_title`, `description`, `source_label`, `source_url`) | read: everyone · write: admins |
| `prayer_items` | Prayer items per district | read: everyone · write: admins |
| `songs` | Title, author, key, ChordPro text, score URL | read: everyone · write: admins |
| `event_state` | Live state: current song/section, district override, announcement, `prayer_partners_on` (Realtime) | read: everyone · write: admins; Song leaders can update only song, section, and announcement via RPC |
| `profiles` | Participant: display name, avatar, bio, church, gender, day off, MBTI, `socials` JSON, `visible` (always true), `form_key` (import dedupe) | read: signed-in participants and admins; Song leaders read only their own · write: own editable fields (not day off or visibility; hosts add/remove via RPC) |
| `sign_in_codes` | One sign-in ID per participant | read: admins only |
| `profile_logins` | Which auth user (device) is signed in as which participant | read: self · write: `claim_sign_in` RPC |
| `event_roles` | `admin` / `participant` / `song_leader` per account per event (no row means Participant) | read: self/admins · write: admins |
| `prayer_cards` | Conversation starter + prayer request | read: owner, admins, and prayer partners while the session is on · write: admins |
| `prayer_partners` | Group number per participant (same number = partners; pairs or a trio) | read: admins; own group while the session is on (not available to Song leaders) · write: admins |

Storage buckets: `avatars` (users write to `<their-auth-user-id>/…`) and `scores` (admins only); both are public-read.

### Editing content

For the MVP, edit districts, prayer items and songs in the Supabase **Table Editor**:

- **Prayer items:** add rows to `prayer_items` with the district's `id` and a `sort_order`.
- **Districts:** `start_lat`/`start_lng` is where the district's stretch of the line begins; the app
  snaps it to the route and a district runs until the next one starts. List districts once, in
  outbound `sort_order`; on the return leg the app reuses the same districts in reverse, each
  starting where the next one began outbound.
- **Songs:** paste ChordPro into `chordpro`. For a score, upload a PDF/image to the `scores` bucket
  and paste its public URL into `score_url`. Only upload editions cleared for public redistribution.
  PDF scores display inline, one page after another. Bundled scores are available for Hark!, Angels
  We Have Heard on High, Praise, The First Noel, Silent Night, Holy Forever, Joy to the World,
  and What a Beautiful Name, and open on the Score tab by default;
  Lyrics remains available. The First Noel's score view calls out the selected verses and refrain;
  the Praise score is in D major while its lyrics/chords default to A major; Joy to the World is
  bundled in D major.
- **Route geometry:** `src/data/route.ts` (approximate tram centre-line; refine if needed).

## Deploy to Vercel

1. Push this repo to GitHub and **Import** it in Vercel (framework preset: Next.js).
2. Add the three `NEXT_PUBLIC_*` environment variables (Production + Preview).
3. Deploy, then add the Vercel URL to Supabase *Auth → URL Configuration* (step 4 above).

Leave the Supabase variables unset on a Preview deployment to get a shareable demo-mode build.

## Notes & limitations

- GPS on a moving tram can be noisy; fixes more than ~400 m from the line are ignored and the
  host override is the reliable fallback. Hosts can switch back to "Automatic" at any time.
- Realtime can pause while a phone is locked; the app refetches state when it becomes visible again.
- Map tiles come from OpenStreetMap and need a connection; songs and prayer items stay available
  offline once loaded.
- Bundled carols are public-domain texts; chord arrangements are simple and original to this project.

## Scripts

```bash
npm run dev        # local dev server
npm run build      # production build
npm run start      # serve the production build
npm run typecheck  # TypeScript only
```

To check Song leader authorization, run `psql -v ON_ERROR_STOP=1 -f supabase/checks/song_leader.sql`
as `postgres` against a disposable migrated Supabase database. The test creates temporary fixtures in a
transaction and rolls them back.
