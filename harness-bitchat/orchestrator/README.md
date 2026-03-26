# Orchestrator (optional full automation loop)

The first implementation layer already exists in Swift:

- `Package.swift`
- `BitchatHarnessCore`
- `bitchat-harness` CLI

These components provide the Evaluator's automated gate (`swift build` + `swift test` on `../bitchat`) and stable artifact path conventions.

This `orchestrator/` folder is the extension point for full LLM automation (Planner -> Generator -> Evaluator) using a runtime such as an LLM SDK.

## Recommended stack

- LLM SDK + file-based artifacts (`../artifacts/*.md`)
- Evaluator executes `../scripts/verify-project.sh` or `run-swift-harness.sh verify` as subprocess and appends logs to QA reports
- For this native Swift app, QA evidence is primarily from Swift test/build outputs (instead of browser Playwright flows)

## Suggested future layout

```text
orchestrator/
  README.md
  pyproject.toml
  src/
    main.py
    phases/
      planner.py
      generator.py
      evaluator.py
    tools/
      run_swift_tests.py
```

## Minimal integration contract

1. Planner writes `artifacts/product-spec.md`
2. Generator and Evaluator agree `artifacts/sprint-NN-contract.md`
3. Generator implements changes
4. Evaluator runs verification and writes `artifacts/qa-report-NN.md`
5. FAIL loops back to Generator

To verify only the project (without orchestrator code):

```bash
../scripts/verify-project.sh
```
