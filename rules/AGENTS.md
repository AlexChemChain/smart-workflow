# Smart Workflow Trigger

- **Tier S** (<=3 files, local edit/question, no cross-cutting invariants, no auth/DB/public-contract changes): execute directly; DO NOT read `smart-workflow`.
- **Tier M** (4-15 files, 1 module/feature, complex bug, or 1-3 files touching auth/DB/contracts) or **Tier L** (>15 files, architecture, security, migrations, greenfield): read skill `smart-workflow` and follow its protocol.

Verify facts in the repo yourself; verify mechanics with tests/linters, not LLMs.
