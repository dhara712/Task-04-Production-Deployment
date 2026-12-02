# Task 04: Capstone – Production-Shaped Deployment (InternTrack)

## 1. Project Overview

This folder contains the **production-shaped cloud deployment design** for **InternTrack – Student Internship & Task Management System** (Cloud Computing Internship Task 04).

Building on InternTrack's existing React frontend (deployed on **Cloudflare Pages** at `https://interntrack-bj1.pages.dev/`) and **Supabase** PostgreSQL + Auth design (`supabase/schema.sql`), this project adds four production engineering pillars:
1. **Infrastructure as Code (IaC)** using **Terraform** reference templates (`terraform/`)
2. **Backup & Disaster Recovery Strategy** (`backup-strategy.md`)
3. **Monitoring & Alerting Plan** (`monitoring-alerts.md`)
4. **Incident Troubleshooting Runbook** (`runbook.md`)
5. **Production-Shaped Architecture Diagram** (`architecture.png`)

> **Important Transparency Note:** The Terraform templates, backup schedule, and monitoring/alerting rules in this folder are **design and IaC reference artifacts**. They have **not** been applied to provision paid cloud resources, and automated paid backups/alerts are not active unless explicitly configured.

---

## 2. Technologies Used

| Layer | Technology | Role in InternTrack |
| :--- | :--- | :--- |
| **Frontend Hosting & CDN** | Cloudflare Pages (Free Tier) | Hosts static React `dist/` bundle with HTTPS, CDN caching (`_headers`), and SPA routing (`_redirects`) |
| **Backend & Database** | Supabase (Auth + PostgREST + PostgreSQL) | Manages student authentication (JWT) and relational tables (`profiles`, `tasks`, `submissions`) with RLS |
| **Infrastructure as Code** | Terraform (`>= 1.6.0`) | Declarative templates for `cloudflare_pages_project` and `supabase_project` |
| **Backups & Recovery** | `pg_dump` / Supabase Backups (Plan) | Logical exports & retention plan documented in `backup-strategy.md` |
| **Observability** | External Uptime + Cloudflare + Supabase Metrics (Plan) | Health checks, error tracking, and alert thresholds documented in `monitoring-alerts.md` |

---

## 3. Terraform-Managed Definitions vs. Managed Cloud Services

Understanding what **Terraform declares** versus what the **cloud provider manages automatically** is a core cloud engineering concept:

| Resource / Capability | Managed By | Purpose |
| :--- | :--- | :--- |
| `cloudflare_pages_project.interntrack_web` | **Terraform (IaC Definition)** | Declares Pages project name, `npm run build`, `dist` output directory, and public `VITE_SUPABASE_*` env vars |
| Global Edge CDN, SSL/TLS Certs, DDoS Protection | **Cloudflare (Managed Service)** | Automatically operated by Cloudflare—no servers or certificates to patch manually |
| `supabase_project.interntrack_backend` | **Terraform (IaC Definition)** | Declares Supabase project name, region (`ap-south-1`), compute size, and organization |
| PostgreSQL Engine, GoTrue Auth, PostgREST API, RLS | **Supabase (Managed Service)** | Automatically operated by Supabase; tables & RLS policies are applied via `supabase/schema.sql` |
| Uptime Checks & Scheduled Off-Site Backups | **External / Scheduled Services (Designed)** | Configured outside Terraform or on paid tiers as described in `monitoring-alerts.md` & `backup-strategy.md` |

---

## 4. Folder Structure & File Guide

```text
Task-04-Production-Deployment/
├── README.md                     # Project & IaC guide (this file)
├── architecture.png              # Production-shaped architecture diagram
├── backup-strategy.md            # Database backup schedule, retention & recovery plan
├── monitoring-alerts.md          # Uptime checks, DB monitoring & alert rules
├── runbook.md                    # Step-by-step troubleshooting for Site Down & DB Failure
└── terraform/
    ├── main.tf                   # Provider config + Cloudflare Pages & Supabase resources
    ├── variables.tf              # Input variables (sensitive flags on secrets)
    ├── outputs.tf                # Output values (Pages URL, project IDs)
    ├── terraform.tfvars.example  # Safe placeholder values (no real secrets)
    └── .gitignore                # Ignores .terraform/, *.tfstate, and *.tfvars secrets
```

---

## 5. Safe Instructions to Review or Validate Terraform (Without Deploying Paid Resources)

Reviewers with Terraform installed locally can verify syntax and formatting safely **without creating or modifying any cloud resources**:

```bash
cd Task-04-Production-Deployment/terraform

# 1. Check HCL code formatting (read-only, offline)
terraform fmt -check

# 2. Initialize providers locally without backend state changes (downloads provider plugins only)
terraform init -backend=false

# 3. Validate syntax and variable references (read-only, creates zero cloud resources)
terraform validate
```

> **Safety Reminder:** Do **not** run `terraform apply` unless you intentionally supply your own `CLOUDFLARE_API_TOKEN`, `SUPABASE_ACCESS_TOKEN`, and `terraform.tfvars` and wish to provision live resources. Never commit `.tfstate` or `.tfvars` files to GitHub.
