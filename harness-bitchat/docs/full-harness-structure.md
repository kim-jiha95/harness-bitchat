# `harness-bitchat` full structure (methodology-applied, runnable)

This document maps Anthropic-style harness concepts (role separation, file handoffs, verification loops) to this Bitchat workspace.

## 1. Repository view

```text
<workspace-root>/
├── bitchat/                 # production app + tests (source of truth)
└── harness-bitchat/         # harness layer
    ├── README.md
    ├── config/
    ├── agents/
    ├── prompts/
    ├── policies/
    ├── artifacts/
    ├── scripts/
    ├── docs/
    ├── ci/
    ├── Package.swift
    ├── Sources/
    ├── Tests/
    ├── orchestrator/
    └── hooks/
```

Minimum definition of “runnable end-to-end”:

1. `swift build` and `swift test` succeed in `bitchat/`
2. the same checks are reproducible by harness scripts/CLI
3. optional orchestrator can call those checks as subprocesses

## 2. Harness directory responsibilities

- `agents/`: Planner / Generator / Evaluator prompt personas
- `prompts/`: sprint contract + handoff templates
- `policies/`: coding and grading constraints
- `artifacts/`: generated spec/contract/QA/handoff state
- `scripts/`: shell gates (`verify-project.sh`, `run-tests.sh`)
- `Package.swift` + `Sources/`: Swift harness implementation
- `orchestrator/`: optional LLM runtime integration

## 3. Data flow (single sprint cycle)

```mermaid
flowchart LR
  U[User intent] --> P[Planner]
  P --> PS[product-spec.md]
  PS --> C[sprint contract]
  C --> SC[sprint-NN-contract.md]
  SC --> G[Generator]
  G --> BC[bitchat code + tests]
  BC --> V[verify-project / bitchat-harness verify]
  V --> Q[qa-report-NN.md]
  Q -->|FAIL| G
  Q -->|PASS| N[next sprint / done]
```

## 4. Verification mapping

| Gate | What it runs |
|------|---------------|
| `scripts/run-tests.sh` | `swift test --parallel` in `bitchat/` |
| `scripts/verify-project.sh` | `swift build` + `swift test --parallel` |
| `scripts/run-swift-harness.sh verify` | `swift run bitchat-harness verify` |
| `bitchat-harness check-readiness` | file-based prereqs for a sprint (spec, contract, Package.swift) |
| `bitchat-harness run` | `HarnessWorkflowEngine`: prereq checks → verify → `qa-report-NN.md` |
| `bitchat-harness eval-write-report` | verify + QA skeleton artifact |

## 5. CI alignment

`ci/evaluator-smoke.yml` mirrors local verification behavior on macOS runners.

## 6. Swift implementation already present

The Swift package provides:

- workspace/path modeling
- harness roles and sprint phases
- automated package verification (`SwiftPackageVerifier`, `HarnessEvaluationPipeline`)
- **`HarnessWorkflowEngine`:** readiness snapshot + full Evaluator cycle (verify + QA report)
- sprint contract heuristics (`SprintContractInspector`)
- Planner/Generator file seams (`FilePlannerArtifactWriter`, `FileGeneratorCompletionLogger`)
- artifact status inspection
- handoff initializer
- CLI: `paths`, `check-readiness`, `run`, `verify`, `artifacts-status`, `init-handoff`, `eval-write-report`

## 7. Optional full automation

To fully automate Planner/Generator/Evaluator with LLM APIs:

1. Planner writes `product-spec.md`
2. contract negotiation writes `sprint-NN-contract.md`
3. Generator edits `bitchat/`
4. Evaluator runs `bitchat-harness run --sprint N` (or `verify`) and performs skeptical review
5. FAIL loops to Generator

The core verification spine stays identical whether run manually, via shell, Swift CLI, CI, or external orchestrator.
