# Evaluator rubric (Bitchat)

A simplified native-app adaptation of sprint thresholding from Anthropic's long-running harness approach:
<https://www.anthropic.com/engineering/harness-design-long-running-apps>

| Criterion | PASS condition (example) |
|-----------|---------------------------|
| **Correctness** | All contract-defined automated checks pass; required behavior is not stubbed |
| **Depth** | The sprint scope is complete from a user perspective |
| **Privacy / safety** | Logging, identifiers, and key handling remain compliant with spec and policy |
| **Tests** | Regression tests are added/updated; no accepted flaky outcomes |
| **Manual** | Items marked MANUAL are explicitly listed when not executed |

Hard threshold: if any required item under **Correctness** or **Tests** fails, the sprint verdict is **FAIL**.
