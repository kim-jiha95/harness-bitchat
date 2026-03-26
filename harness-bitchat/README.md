# Bitchat — long-running agent harness

This folder holds **orchestration for coding agents**, aligned with [Anthropic’s harness design for long-running application development](https://www.anthropic.com/engineering/harness-design-long-running-apps): separate **Planner**, **Generator**, and **Evaluator** roles, **file-based handoffs**, and optional **sprint contracts**.

The iOS/macOS app and its **test harness** (`MockBLEService`, DI, XCTest/Swift Testing) live under `../bitchat/`. This directory does **not** replace those tests; it tells agents *what to build* and *how to verify it*.

## Swift harness (Evaluator gate + layout)

This folder is also a **Swift package** (`Package.swift`) that encodes harness design in code:

- **Library `BitchatHarnessCore`**: workspace paths, `HarnessAgentRole` / `HarnessSprintPhase`, `SwiftPackageVerifier` (`swift build` + `swift test` on `../bitchat`), `HarnessEvaluationPipeline`, artifact status, handoff copy.
- **CLI `bitchat-harness`**: run from this directory (or set `HARNESS_BITCHAT_ROOT`).

```bash
cd harness-bitchat
swift build
swift test
swift run bitchat-harness paths
swift run bitchat-harness check-readiness --sprint 1
swift run bitchat-harness run --sprint 1                # require contract, verify bitchat, write qa-report-01.md
swift run bitchat-harness run --sprint 1 --strict     # also require product-spec.md
swift run bitchat-harness verify
swift run bitchat-harness artifacts-status
swift run bitchat-harness init-handoff
swift run bitchat-harness eval-write-report --sprint 1   # verify + write artifacts/qa-report-01.md
```

### Swift module map (`BitchatHarnessCore`)

| File | Role |
|------|------|
| `HarnessPhase.swift` | `HarnessAgentRole`, `HarnessSprintPhase` |
| `HarnessWorkspaceLayout.swift` | Paths to `bitchat/`, `artifacts/`, prompts |
| `SwiftPackageVerifier.swift` | Runs `swift build` + `swift test` via `Process` |
| `HarnessPipeline.swift` | `HarnessEvaluationPipeline` — verify + QA skeleton |
| `HarnessWorkflowEngine.swift` | **Full Evaluator loop:** readiness + gate + optional QA |
| `SprintContractInspector.swift` | Light parsing / heuristics for sprint contracts |
| `ArtifactWriters.swift` | `FilePlannerArtifactWriter`, `FileGeneratorCompletionLogger` |
| `ArtifactStatus.swift` | Counts artifacts for status |
| `HandoffInitializer.swift` | Template → `current-state.md` |
| `HarnessAgentProtocols.swift` | Planner / Generator / Evaluator seams |
| `HarnessDesignBridge.swift` | Factory helpers tying design phases to types |

Or: `./harness-bitchat/scripts/run-swift-harness.sh verify`

Planner/Generator remain LLM-driven (`agents/`); this Swift code is the **verifiable Evaluator spine** and shared layout for any future native orchestrator.

## Full methodology layout (structure + runnable pipeline)

See **[docs/full-harness-structure.md](docs/full-harness-structure.md)** for the **complete target tree** (config, policies, orchestrator, hooks, CI) and how **`verify-project.sh`** represents “whole project green”.

## Bitchat refactor map (ChatViewModel & singletons)

For a grep-backed **injection candidate list** and **`.shared` usage map** of the `bitchat/` app target, see [docs/bitchat-chatviewmodel-injection-and-singleton-map.md](docs/bitchat-chatviewmodel-injection-and-singleton-map.md).

## Layout

| Path | Role |
|------|------|
| `Package.swift` | Swift package: `BitchatHarnessCore` + `bitchat-harness` CLI |
| `Sources/BitchatHarnessCore/` | Phases, paths, `swift build`/`test` runner, QA skeleton writer |
| `Sources/BitchatHarness/` | CLI entry (`main.swift`) |
| `agents/` | System prompts (personas) for Planner / Generator / Evaluator |
| `prompts/` | Copy-paste templates: sprint contract, context handoff |
| `artifacts/` | Generated specs, contracts, QA reports (mostly gitignored) |
| `scripts/` | Bash helpers + `run-swift-harness.sh` → `swift run bitchat-harness` |
| `ci/` | Optional GitHub Actions snippet for automated test gate |

## Suggested loop

1. **Planner** — User’s 1–4 sentence goal → `artifacts/product-spec.md` (use `agents/planner.system.md`).
2. **Contract** — For each chunk, fill `prompts/sprint-contract.template.md` → `artifacts/sprint-NN-contract.md`; Generator and Evaluator negotiate until agreed.
3. **Generator** — Implement in `../bitchat/` following the contract; prefer existing patterns (`*Dependencies`, mocks in `bitchatTests`).
4. **Evaluator** — Skeptical QA using `agents/evaluator.system.md`; run `scripts/run-tests.sh`; record findings in `artifacts/qa-report-NN.md`.
5. **Handoff** (optional) — On context reset, use `prompts/handoff.template.md` → `artifacts/current-state.md`.

## iOS note (Playwright vs XCTest)

Anthropic’s article uses **Playwright** for web UIs. Bitchat is **native Swift**; equivalence is **`swift test`**, targeted test suites, and (when available) UI/smoke tests. The Evaluator prompt encodes that explicitly.

## Scripts

From workspace root:

```bash
./harness-bitchat/scripts/run-tests.sh
./harness-bitchat/scripts/verify-project.sh    # swift build + test (full gate)
./harness-bitchat/scripts/run-full-verify.sh   # same as verify-project
```

Requires Xcode/Swift toolchain and `../bitchat` as a Swift package (see that repo’s `Package.swift` / Xcode project).

## CI

If the **git root** is this workspace (parent of both `bitchat/` and `harness-bitchat/`), add `ci/evaluator-smoke.yml` under `.github/workflows/`. If the git root is **only** `bitchat/`, merge the job steps into `bitchat/.github/workflows/` and set `working-directory` appropriately.
