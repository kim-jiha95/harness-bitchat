# Generator policy (Bitchat)

Rules the Generator must follow when editing `bitchat/`. The Evaluator should mark violations as **FAIL**.

- **Scope:** do not perform unrelated refactors or formatting-only broad edits outside the sprint contract.
- **Dependency injection:** for new network/time/storage boundaries, prefer `*Dependencies` or constructor injection; do not expand direct `shared` usage unless explicitly required by contract.
- **Tests:** when behavior changes, add or update tests in `bitchatTests` unless the contract explicitly grants an exemption.
- **Documentation scope:** do not add markdown/README files unless explicitly requested.
- **Harness artifacts:** keep specs, contracts, and QA reports in `harness-bitchat/artifacts/` and follow gitignore policy.
