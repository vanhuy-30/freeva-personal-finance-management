# ADR 005 — PostgreSQL

- **Status:** accepted
- **Date:** 2026-08-26

## Decision

PostgreSQL 16 làm source of truth. Redis cho queue/cache/session sau này. Local qua Docker Compose.

Region dữ liệu production: không ràng buộc (2026-12-04, thay quyết định Việt Nam của 2026-09-18) — [DECISIONS-OPEN](../../project-state/DECISIONS-OPEN.md) #5. Vendor hosting production cụ thể chốt khi Store.

Staging: Render (API+Postgres, region Singapore trên platform) + Vercel (admin) — [staging.md](../../infrastructure/staging.md).
