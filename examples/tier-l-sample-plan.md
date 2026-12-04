# Example: Tier L Wave Plan (Multi-Tenant Billing & RBAC Refactor — 24 Files)

This example demonstrates how `smart-workflow` structures a high-risk **Tier L** task without burning frontier quota on boilerplate files or allowing parallel workers to collide.

---

## 5 Anchors
- **Deliverable:** Tenant-isolated Stripe webhook processor + RBAC middleware + 12 endpoint migrations + rollback-safe Postgres RLS migration.
- **Coupling:** Mixed (shared `auth/claims.ts` and `db/schema.sql` + 12 independent route handlers).
- **Untouchable Invariants:** Existing public API v1 response shapes; zero cross-tenant reads under missing `org_id`; webhook idempotency table `stripe_events`.
- **Cost Priority:** Frontier quota (`inherit` / `opus` / `pro` reserved strictly for W0 contracts, RBAC core, and conflict arbitration).
- **Acceptance Criteria:** `npm run typecheck && npm test && python tools/rls_graph_audit.py` (0 errors, 100% route guard coverage).

---

## Node Classification & Disjoint Write Sets

| Node | Class | Write Files (strictly disjoint) | Model | Attached Skills (<=2) |
|---|---|---|---|---|
| `N1-rbac-core` | **Critical** (auth boundary) | `src/auth/rbac.ts`, `src/auth/rbac.test.ts` | `inherit` + `flash` tests | `security-rls` |
| `N2-webhook-tx` | **Critical** (money + Hotspot #1) | `src/billing/webhook.ts`, `src/billing/webhook.test.ts` | `inherit` + `flash` tests | `stripe-webhooks` |
| `N3-db-migration` | **Critical** (state mutation) | `migrations/042_org_rls.sql`, `migrations/042_down.sql` | `inherit` | `postgres-best-practices` |
| `N4-routes-projects` | **Standard** | `src/routes/projects/*.ts` (4 files) | `flash` | `api-conventions` |
| `N5-routes-members` | **Standard** | `src/routes/members/*.ts` (4 files) | `flash` | `api-conventions` |
| `N6-routes-exports` | **Standard** | `src/routes/exports/*.ts` (4 files) | `flash` | `api-conventions` |

*(Shared files `src/auth/claims.ts` and `src/routes/index.ts` are locked during Wave 1; updated exclusively by Coordinator in W0/W2.)*

---

## Execution Waves

1. **T0 — Deterministic Gate (`ROI: 12 endpoints, >=3 runs`):**
   - Snapshot SHA-256 of OpenAPI v1 spec.
   - `tools/rls_graph_audit.py` verifies every `/api/v1/*` route imports `requireTenantRole()` and every SQL table in `migrations/` enables RLS.
2. **W0 — Skeleton & Pre-Code Fork Check (`inherit`):**
   - Define `TenantContext` interface in `src/auth/claims.ts`.
   - 1-round blind opponent check (Security Critic vs Latency Critic) on JWT claim caching vs per-request DB lookup -> Coordinator locks decision (`60s signed session cache + instant revocation list`).
3. **W1 — Parallel Execution (`Disjoint Write Sets`):**
   - `N4`, `N5`, `N6` run in parallel on `flash` using `<=200-line` context digests -> `npm run typecheck` + `rls_graph_audit.py` -> 1 narrow `flash` verifier.
   - `N1`, `N2`, `N3` run `inherit` core + `flash` unit tests -> 3 parallel narrow `flash` JSON verifiers (*Security/RLS*, *Idempotency/Concurrency*, *API Contract*).
4. **W2 — Integration (`Coordinator`):**
   - Apply worker `delta` registrations to `src/routes/index.ts`.
   - Run full integration suite + dry-run `042_org_rls.sql` + `042_down.sql` rollback check.
5. **W3 — 4-Point Evidence Gate:**
   - Decision Check: OpenAPI v1 SHA-256 unchanged.
   - Evidence Gate: 148/148 tests green, `rls_graph_audit.py` 0 leaks.
   - Blast Radius: `git diff --stat` matches node table.
   - Adversarial Edge-Case: replayed duplicate Stripe `invoice.paid` event under concurrent requests returns `200 OK` with single ledger write.
