# Tier L Templates & Reference (`smart-workflow` v2)

Load **only in Tier L**.

---

## 1. Tier L Implementation Plan Template

```markdown
# Plan: <Task Title>

## 5 Anchors
- **Deliverable:** ...
- **Coupling:** low / high / mixed
- **Untouchable Invariants:** ...
- **Cost Priority:** frontier quota / API tokens / wall-clock
- **Acceptance Criteria:** <exact test/linter/script commands>

## Node Classification & Disjoint Write Sets
| Node | Class | Write Files (strictly disjoint) | Model | Skills (<=2) |
|---|---|---|---|---|
| ... | Standard / Critical | `path/...` | `flash` / `inherit` | `...` |

## Waves
- **T0 (only if nodes >= 8 or checks >= 3):** backups/SHA-256 + deterministic gate scripts.
- **W0 (`inherit`):** skeleton, shared contracts/types, 1-round blind opponents (only if architectural fork).
- **W1 (Parallel Workers):** Tiered Routing execution (workers never edit shared files).
- **W2 (Coordinator):** apply `deltas` to shared files, cross-module integration & tests.
- **W3 (Acceptance):** domain-specific final check + 4-point Evidence Gate.
```

---

## 2. Strict JSON Schemas for Blind Verification & Arbitration

### Narrow Verifier Output (`1 verifier = 1 defect class`)
```json
{
  "type": "object",
  "required": ["verdict", "issues"],
  "properties": {
    "verdict": { "enum": ["pass", "fail"] },
    "issues": {
      "type": "array",
      "items": {
        "type": "object",
        "required": ["file", "line", "severity", "rule", "fix_hint"],
        "properties": {
          "file": { "type": "string" },
          "line": { "type": "integer" },
          "severity": { "enum": ["P0", "P1", "P2"] },
          "rule": { "type": "string" },
          "fix_hint": { "type": "string" }
        }
      }
    }
  }
}
```

### Pre-Code Blind Opponent Output (1-Round Fork Check)
```json
{
  "type": "object",
  "required": ["position", "risks", "conditions", "verdict"],
  "properties": {
    "position": { "type": "string" },
    "risks": { "type": "array", "items": { "type": "string" } },
    "conditions": { "type": "array", "items": { "type": "string" } },
    "verdict": { "enum": ["approve", "approve_with_conditions", "reject"] }
  }
}
```

---

## 3. High-ROI Deterministic Gate Scripts (0 LLM Tokens)

Build custom scripts **only when `nodes >= 8` or `repeated checks >= 3`**:
1. **Context Digest Builder (`<=200 lines` per worker):** extracts (a) role rules, (b) W0 contracts & direct neighbor interfaces, (c) output template. Blocks legacy archives and unrelated directories.
2. **Structure / Contract / Graph Validator:** checks required sections, broken imports/links, dead ends, and permission/role isolation leaks via BFS over route/dependency graphs.
3. **Static Risk / Load (`Hotspot`) Audit:**
   - **Code / Backend:** scores fan-in, file size, state/DB mutation, auth boundaries, and public API surface.
   - **UI / API Screens:** from screen metadata (`freq`, `on_open`, `on_action`, `realtime`, `pagination`, `ui_elements`, `heavy_ui`), computes `UI_Load`, `Net_Burst`, `Server_Cost`, and `App_Impact`.
   - Any **TOP-5 hotspot** or `OVERLOAD` node is automatically promoted to **Critical**.

---

## 4. 10-Point Skill Scoring Formula

Use when curating skills from a large catalog into `.agents/SKILL-MAP.md`:

$$\text{Score} = \text{Base (0..10)} - 1.5_{\text{extra setup / CLI / keys}} - 1.0_{\text{heavy (>12 KB file or >30 KB dir)}}$$

- For high-value heavy skills (`Base >= 8.5`), extract the `<=60` essential lines into `scratch/extracted_skills.md` instead of feeding full files to `flash` workers.

---

## 5. Tier L Final Acceptance Matrix by Domain

| Task Domain | Mandatory Final Verification |
|---|---|
| **Backend / API / Refactor** | Full unit + integration suite, linter/typecheck, public API contract diff |
| **Database Migration** | Dry-run on snapshot, rollback test, lock/index impact check, RLS/permission audit |
| **Architecture / Product Spec** | 1-pass `pre-mortem` on `inherit` (Tigers / Paper Tigers / Elephants) + graph validator |
| **Frontend / UI** | All states (`empty/error/loading/offline`), WCAG accessibility check, route/click verification |

---

## 6. Worker Footer Block (Decision Lock + 4-Point Self-Check)

Append to every worker prompt before `verify`:
1. **Decision Lock:** never override or reinterpret locked user decisions or W0 contracts. On conflict, return `status: "escalate"` with the exact clash.
2. **Evidence Gate:** attach real command output from tests/linters/scripts run in this turn.
3. **Blast Radius:** confirm modified files stay 100% inside your assigned `disjoint write set`.
4. **Adversarial Self-Check:** state the #1 realistic input, race condition, or bypass that could break your change and confirm it is handled.
