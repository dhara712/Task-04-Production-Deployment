# Backup & Disaster Recovery Strategy — InternTrack

> **Status Note:** This is the **designed production-shaped backup strategy** for Task 04. Automated daily Supabase backups are **not currently active** on the Free Plan (this document defines the planned schedule, retention, and recovery steps without creating paid cloud resources).

---

## 1. What Data Needs to Be Backed Up?

InternTrack's frontend code and configuration live in source files and static builds (`dist/`), which can always be rebuilt from source. The **critical stateful data** that cannot be recreated if lost is inside the **Supabase PostgreSQL database** (`supabase/schema.sql`):
- `public.profiles` — Student name, email, college name, internship domain, bio
- `public.tasks` — Task titles, descriptions, due dates, priorities, statuses
- `public.submissions` — Project names, URLs, descriptions, submission dates, statuses
- `auth.users` — Student authentication identities (managed by Supabase Auth)
- Schema definitions, triggers (`handle_new_user`, `set_updated_at`), and Row Level Security (RLS) policies (`supabase/schema.sql`)

---

## 2. Backup Methods (Free Tier vs. Production Tier)

| Option | How It Works | Current Status |
| :--- | :--- | :--- |
| **Scheduled `pg_dump` Export (Free-Tier Compatible)** | A scheduled script or admin job exports the PostgreSQL database (`pg_dump --format=custom`) to encrypted private storage (e.g., private GitHub/cloud bucket outside public access). | Designed (not yet scheduled) |
| **Supabase Automated Daily Backups (Paid Pro Tier)** | Supabase automatically takes daily database snapshots and optional Point-in-Time Recovery (PITR). | Not enabled (requires Supabase Pro paid tier) |
| **Schema Version Control** | `supabase/schema.sql` stores exact table definitions, triggers, and RLS policies. | Available locally in project |

---

## 3. Backup Frequency & Retention Policy

| Backup Type | Frequency | Retention Period | Purpose |
| :--- | :--- | :--- | :--- |
| **Daily Logical Backup** | Every 24 hours (off-peak, e.g. 02:00 IST) | **7 to 14 days** | Recover quickly from accidental deletions or bad updates |
| **Weekly Snapshot** | Every Sunday | **4 weeks** | Roll back from delayed data corruption bugs |
| **Pre-Migration Backup** | Before any schema change (`ALTER TABLE`) | **30 days** | Safe rollback if a database migration fails |

- **Target RPO (Recovery Point Objective):** Up to **24 hours** (maximum data loss window with daily backups).
- **Target RTO (Recovery Time Objective):** **30–60 minutes** to restore schema and data into a clean PostgreSQL database.

---

## 4. Realistic Recovery Plan (Step-by-Step)

If InternTrack's database is corrupted, accidentally wiped, or needs to be moved to a fresh Supabase project:

1. **Assess & Freeze Writes:**
   - Identify when the failure or accidental deletion occurred and stop any ongoing schema/data imports.
2. **Provision or Select Clean Database Target:**
   - Open an existing healthy Supabase project or create a new Supabase PostgreSQL project.
3. **Restore Schema & Security Policies First:**
   - Run `supabase/schema.sql` in the Supabase SQL Editor to recreate `profiles`, `tasks`, `submissions`, triggers, and **Row Level Security (RLS)** policies.
4. **Restore Data from Latest Valid Backup:**
   - Restore the latest verified dump file (`pg_restore` or SQL import) in a staging test first, or directly into the recovery database if approved by Admin.
5. **Re-point Frontend Environment Variables:**
   - If the Supabase project URL or anon key changed, update `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in **Cloudflare Pages -> Settings -> Environment Variables** and redeploy.
6. **Verify Recovery:**
   - Log in as a test student, confirm tasks/submissions appear, verify a student **cannot** read another student's rows (confirming RLS is active), and confirm the dashboard KPIs match.
