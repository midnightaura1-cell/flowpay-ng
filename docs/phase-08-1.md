# Phase 08.1 — Compliance lab

Development only; apply migration to a disposable Supabase project, never the live database. No actual certificates, customer data or credentials in this public repository.

The schema tracks authority references, documents, reported authorization, requirements, test reviews and change events. No status constitutes regulatory approval. Audit events are not tamper-proof against database administrators. Client access is denied by default; no API or dashboard is connected yet.

Acceptance checks: apply migration on a clean test database; verify anonymous and authenticated roles cannot read/write; insert synthetic records as test database owner; verify audit events for insert/update/delete; verify invalid statuses are rejected; verify rollback on failure. Tests have not yet been run.

References: https://www.cbn.gov.ng/ and https://supabase.com/docs/guides/database/postgres/row-level-security
