## User request

> What would you improve the settings ui framework to make it look more modern liquid glass apis.. and less custom (im thinking left sidebar issues)

## Follow-up user request

> ok do it

Implement the framework sidebar changes first and verify them in Schnaps. Keep the grouped form comparison separate.

## Delegated prompt

Monitor the pull request for branch `codex/gabriel/native-settings-sidebar` in `gabriel/swift-settings-ui`, using the shared framework worktree `/tmp/swift-settings-native.7mzjQk`. Check the current head for GitHub Actions and other checks. If checks run, wait for completion and fix failures attributable to the change, verify the fixes locally, commit and push, and monitor the updated head. If no checks are configured, verify the exact head with `swift build` and `git diff --check origin/main...HEAD`. Preserve unrelated changes, leave the PR open, and report the verified head and outcomes.
