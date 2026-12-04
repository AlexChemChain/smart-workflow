# Smart Workflow

**[English](README.md) | [Русский](README.ru.md)**

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Trigger Tax](https://img.shields.io/badge/Always--On_Trigger-495_bytes-brightgreen)](#the-orchestration-paradox)
[![Skill Size](https://img.shields.io/badge/Core_Skill-%3C7_KB-blue)](#architecture)
[![Agents](https://img.shields.io/badge/Works_With-Antigravity_%7C_Claude_Code_%7C_Cursor_%7C_Codex-purple)](#1-command-install)

**Stop burning 30,000 frontier-model tokens planning a 2-file edit.**

`smart-workflow` is a zero-bloat orchestration protocol and plugin for **Google Antigravity**, **Claude Code**, **Cursor**, **Codex**, and any `AGENTS.md` / `SKILL.md` coding agent. It routes tasks by blast radius **before** loading orchestration instructions, offloads mechanical checks to deterministic scripts (`0 LLM tokens`), routes routine nodes to cheap models (`flash` / `haiku`), and locks user decisions against silent agent drift.

---

## The Orchestration Paradox

Most multi-agent frameworks (`swarm`, heavy spec kits, multi-persona councils) suffer from three fatal flaws:

1. **Always-On Context Bleed:** 2,000–10,000 bytes of orchestration prompts injected into *every* chat turn—even trivial 2-file fixes.
2. **Over-Engineering Tier M Tasks:** Spawning 5 personas, writing throwaway gate scripts, and running 3-round debates for a 6-file feature.
3. **Silent Decision Drift & Rubber-Stamp Self-Review:** Cheap workers rewrite shared files, collide on edits, or quietly drop user constraints during fix loops.

`smart-workflow` fixes all three with strict byte budgets and hard structural invariants.

| Scenario | Single Frontier Agent | Heavy Multi-Agent Kit | `smart-workflow` |
|---|---|---|---|
| **Always-on prompt tax (every turn)** | 0 B | 2 KB – 15 KB | **495 B** (`rules/AGENTS.md`) |
| **Tier S (`<=3` files, local fix)** | Direct | Loads full framework + plan | **0 B skill load** (exits at Size Gate) |
| **Complex Bug (`Debug / Audit`)** | Trial & error edits | Forces spec -> wave pipeline | **Reproduce -> Root cause -> Minimal fix + test** |
| **Tier M (`4–15` files, 1 feature)** | Full frontier burn | Full ceremony | **3–5 step plan + tests + conditional diff review** |
| **Tier L (`>15` files, architecture)** | Context rot & regressions | Multi-round debate bloat | **Scripts-first + Disjoint Write Sets + Tiered Models** |

---

## Architecture

```mermaid
flowchart TD
    Req["Incoming Task"] --> Gate{"495B Size Gate (AGENTS.md)"}
    Gate -->|"Tier S: <=3 files, no auth/DB"| Direct["Execute Directly (0 Orchestration Overhead)"]
    Gate -->|"Bug Hunt / Incident"| Debug["Debug Lane: Reproduce -> Isolate -> Fix + Regression Test"]
    Gate -->|"Tier M: 4-15 files"| TierM["Lightweight Plan (3-5 steps) -> Tests -> Conditional Diff Review"]
    Gate -->|"Tier L: >15 files / Architecture / Auth / Migration"| TierL["Load tier-l-templates.md"]

    TierL --> W0["Wave 0 (Frontier): Skeleton + Contracts + 1-Round Blind Fork Check"]
    W0 --> Split{"Node Risk & Hotspot Audit"}
    Split -->|"Standard (~60-70%)"| Std[" <=200L Digest -> Flash Worker -> Scripts -> 1 Narrow Verifier"]
    Split -->|"Critical (~30-40% + TOP-5)"| Crit["Frontier Core + Flash Routine -> Scripts -> 2-3 Narrow JSON Verifiers"]
    Std --> Fix["4-Point Self-Check + Batched Reset-Context Fix (Max 2 Loops)"]
    Crit --> Fix
    Fix --> W2["Wave 2-3 (Coordinator): Apply Deltas to Shared Files + Final Acceptance"]
```

---

## 6 Core Mechanics That Save Quota & Raise Quality

1. **Pre-Skill Size Gate (`495 B` EN / `771 B` RU):** Tier S tasks (`<=3` files, no auth/DB/public-contract changes) are filtered *inside* `AGENTS.md` before the agent ever reads `SKILL.md`. Meanwhile, 1–3 file changes touching **auth, DB, or contracts** are automatically promoted to at least Tier M.
2. **Deterministic ROI Filter (`0 LLM Tokens`):** Agents use existing tests/linters/types first. Custom Python gate scripts (graph validators, context-digest builders, static `Hotspot / Load Audit`) are written **only when `nodes >= 8` or `repeated checks >= 3`**.
3. **Tiered Model Routing + Context Firewall:** Frontier models (`pro` / `opus` / `inherit`) design Wave 0 contracts and arbitrate conflicts. `flash` / `haiku` workers execute isolated nodes from a `<=200-line` context digest with at most 2 domain skills attached.
4. **Disjoint Write Sets:** Parallel workers in Wave 1 never touch overlapping files. Shared schemas, routers, and configs are updated exclusively by the Coordinator in Wave 0 / Wave 2 from typed `delta` proposals.
5. **`1 Verifier = 1 Defect Class` + 1-Round Pre-Code Opponents:** Instead of vague "review everything" prompts or 3-round debates, blind opponents run **1 turn pre-code** in strict JSON only on real architectural forks, and post-code `flash` verifiers check one defect class each (Security, UX/Completeness, Contracts/Load).
6. **Decision Lock & 4-Point Adversarial Self-Check:** Workers cannot silently reinterpret locked user decisions (`status: "escalate"` on clash) and must pass 4 checks before `verify`: **Decision Check**, **Evidence Gate** (fresh command output), **Blast Radius** (`git diff --stat`), and **Adversarial Edge-Case**—capped by a hard **2-loop circuit breaker** on `flash`.

---

## 1-Command Install

Clone once and install into your preferred coding agent (`en` default, or `ru` for Russian):

```bash
git clone https://github.com/AlexChemChain/smart-workflow.git
cd smart-workflow
```

### macOS / Linux
```bash
# Google Antigravity (global plugin)
./scripts/install.sh antigravity en

# Claude Code (current project: .claude/skills + CLAUDE.md)
./scripts/install.sh claude en

# Cursor / Codex / Windsurf / AGENTS.md projects
./scripts/install.sh agents en
```

### Windows (PowerShell)
```powershell
# Google Antigravity (global plugin)
.\scripts\install.ps1 -Target antigravity -Lang en

# Russian edition (Русская версия)
.\scripts\install.ps1 -Target antigravity -Lang ru

# Claude Code or Cursor/Codex (.agents)
.\scripts\install.ps1 -Target claude -Lang en
.\scripts\install.ps1 -Target agents -Lang en
```

---

## Self-Verification (Dogfooding)

`smart-workflow` was audited and refined by running `smart-workflow` on itself in a zero-context agent session, then locked behind a deterministic byte-budget gate:

```bash
python scripts/validate.py
```

Checks enforced:
- `AGENTS.md` trigger `< 900 bytes` (EN + RU)
- `SKILL.md` `< 10 KB` (EN + RU)
- Total skill folder `< 30 KB`
- Valid `plugin.json`, YAML frontmatter, reference links, and embedded JSON schemas

---

## Repository Layout

```text
smart-workflow/
├── plugin.json                                    # Google Antigravity plugin manifest
├── rules/AGENTS.md                                # 495B always-on Size Gate trigger (EN)
├── skills/smart-workflow/
│   ├── SKILL.md                                   # Core Tier M / Debug / Tier L router (<7 KB)
│   └── references/tier-l-templates.md             # Loaded ONLY on Tier L (JSON schemas, Hotspot Audit)
├── i18n/ru/                                       # Full Russian edition (<10 KB SKILL.md)
└── scripts/
    ├── install.sh                                 # macOS / Linux installer
    ├── install.ps1                                # Windows PowerShell installer
    └── validate.py                                # Byte-budget & JSON schema gate
```

## License

[MIT](LICENSE)
