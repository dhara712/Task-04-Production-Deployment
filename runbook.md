# Operational Runbook — InternTrack

This runbook gives step-by-step troubleshooting instructions for two common production incidents in **InternTrack**.

---

## Scenario A: Website Is Unavailable (`https://interntrack-bj1.pages.dev/`)

### 1. Identify
- **Symptoms:** Uptime monitor reports non-200 status, browser shows **"This site can't be reached"**, SSL error, `404 Not Found` on routes like `/tasks`, or a **blank white screen**.

### 2. Investigate
1. **Check Cloudflare Status:** Confirm Cloudflare Pages has no regional outage.
2. **Check Latest Deployment in Cloudflare Dashboard:**
   - Go to **Workers & Pages -> `interntrack-bj1` -> Deployments**.
   - Check if a recent upload failed or missed files (`index.html`, `assets/`, `_headers`, `_redirects`).
3. **Inspect Browser DevTools (`F12` -> Network & Console):**
   - Look for `404` or MIME-type errors on `/assets/index-*.js` and `/assets/index-*.css` (for example, if a `.zip` was uploaded with Windows backslash paths `assets\...`, Cloudflare serves `index.html` instead of JS/CSS).
   - If direct navigation to `/tasks` gives `404`, check that `public/_redirects` (`/* /index.html 200`) is present in `dist/`.

### 3. Recover
1. **Quickest Fix (Rollback):** In Cloudflare Pages -> **Deployments**, find the last known working deployment and click **Rollback to this deployment**.
2. **If Assets Were Missing/Corrupted:**
   - Run `npm run build` locally to generate a clean `dist/` folder.
   - Verify `dist/index.html`, `dist/assets/`, `dist/_headers`, and `dist/_redirects` exist.
   - Re-upload the `dist/` folder directly via **Create deployment** in Cloudflare Pages.

### 4. Verify
- Open `https://interntrack-bj1.pages.dev/` in an incognito window.
- Confirm HTTP `200 OK`, login page renders cleanly with zero console errors, and refreshing `/tasks` works.
- Confirm `Cache-Control` headers match `public/_headers`.

---

## Scenario B: Database Connection or Database Service Failure

### 1. Identify
- **Symptoms:** Students see error alerts on Login, Dashboard, Tasks, Submissions, or Profile (`Failed to load tasks`, network `5xx`/`503` from `*.supabase.co`, or requests timing out), or the sidebar displays `Local Preview Mode` unexpectedly.

### 2. Investigate
1. **Check if Supabase Free Project Paused:**
   - Log in to **Supabase Dashboard** -> select your project.
   - Free-tier projects automatically pause after **7 days** of zero activity.
2. **Check Supabase Service Status & Logs:**
   - Inspect **Supabase -> Logs (API / Postgres / Auth)** for connection errors, quota exhaustion (500 MB storage), or SQL errors.
3. **Check Frontend Environment Variables:**
   - Open **Cloudflare Pages -> Settings -> Environment Variables**.
   - Verify `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` match your Supabase project's **Settings -> API** values (note: Vite bakes `VITE_*` variables at **build time**, so changing env vars requires a new build/deploy!).
4. **Check RLS / Schema Integrity:**
   - If users authenticate (`200` on `/auth/v1/token`) but get empty data or `403`/`42501` errors on `/rest/v1/tasks`, verify `supabase/schema.sql` policies exist and `auth.uid() = user_id` is enabled.

### 3. Recover
1. **If Project Was Paused:** Click **Restore / Resume project** in the Supabase Dashboard and wait 1–2 minutes for PostgreSQL to boot.
2. **If Env Vars Were Wrong or Missing:** Update `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in Cloudflare Pages, rebuild (`npm run build`), and redeploy.
3. **If Database Data/Schema Was Corrupted:** Follow **Section 4 of `backup-strategy.md`** to restore `supabase/schema.sql` and the latest verified backup.

### 4. Verify
- Sign in on InternTrack with a student account.
- Create a test task on `/tasks`, refresh the browser (`F5`), and confirm the task persists from Supabase PostgreSQL.
- Delete the test task and verify Dashboard KPI counts update accurately with zero errors.
