# Monitoring & Alerting Plan — InternTrack

> **Status Note:** This is the **designed monitoring and alerting specification** for Task 04. External uptime monitors and automated alert webhooks are **not currently active** until configured by the project owner.

---

## 1. Monitoring Pillars

A production-shaped deployment monitors three layers end-to-end:
1. **Website Availability (External Uptime Checks)**
2. **Frontend Application & CDN Errors**
3. **Database & Authentication Health (Supabase)**

---

## 2. What Is Monitored

### A. Website Availability Checks
- **Target URL:** `https://interntrack-bj1.pages.dev/` (and `/login`)
- **Check Type:** Automated HTTPS GET request from an external uptime monitor every **1–5 minutes**.
- **Success Criteria:**
  - HTTP status code `200 OK`
  - Response latency under `2,000 ms`
  - Valid SSL/TLS certificate (alert 14 days before expiry if using a custom domain)
  - Expected page title (`InternTrack — Student Internship & Task Management`) present in HTML

### B. Application & CDN Error Monitoring
- **Cloudflare Pages Analytics / Edge Logs:**
  - Track HTTP `4xx` spikes (e.g., broken asset paths or missing `_redirects`) and `5xx` edge errors.
  - Verify `Cache-Control` headers stay intact (`max-age=0, must-revalidate` on HTML, `max-age=31536000, immutable` on `/assets/*`).
- **Client-Side Runtime Errors:**
  - Monitor browser console / unhandled promise rejections (`window.onerror` / `unhandledrejection`) when calling Supabase Auth or CRUD endpoints.

### C. Database & Auth Monitoring (Supabase Dashboard)
- **Database Storage Usage:** Track usage against the **500 MB** free-tier limit.
- **Database Connections & CPU/Memory:** Watch for connection saturation or slow queries on `tasks` and `submissions`.
- **Inactivity / Pause Risk:** On Supabase Free tier, projects pause after **7 days** of zero activity—synthetic health checks or scheduled activity prevent unexpected pauses.
- **Authentication Failure Rate:** Watch for sudden spikes in `401 Unauthorized` / `403 Forbidden` (could indicate expired anon keys, misconfigured RLS, or credential stuffing).

---

## 3. Example Alert Conditions & Actions

| Metric / Condition | Severity | Alert Threshold | Automated / Manual Action |
| :--- | :--- | :--- | :--- |
| **Site Down / Non-200 Response** | **Critical (P1)** | 2 consecutive failed uptime checks (2–5 min) | Send email/Slack alert; follow **Runbook Scenario A** (check Cloudflare status, inspect latest deploy, roll back). |
| **Blank Page / MIME Error on `/assets/*`** | **Critical (P1)** | JS/CSS asset returns `text/html` or `404` | Redeploy valid `dist/` build; verify `_redirects` and `_headers`. |
| **Database Unreachable / Paused** | **High (P1)** | Supabase health check fails or queries return `5xx` / timeout | Send alert; follow **Runbook Scenario B** (check if Free project auto-paused, resume in Supabase Dashboard). |
| **Auth / RLS Error Spike** | **Medium (P2)** | >10% of API requests return `401`/`403` over 10 min | Inspect `VITE_SUPABASE_URL` / `VITE_SUPABASE_ANON_KEY` and verify RLS policies in `supabase/schema.sql`. |
| **DB Storage Approaching Limit** | **Warning (P3)** | Storage > 80% of 500 MB (`400 MB`) | Clean old test records, archive unused rows, or plan upgrade to Supabase Pro. |
| **High Page Latency** | **Warning (P3)** | Response time > `2,500 ms` for 10 min | Inspect Cloudflare cache hit ratio and check Supabase query indexes (`tasks_user_due_idx`). |
