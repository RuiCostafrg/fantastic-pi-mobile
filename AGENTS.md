# Project instructions

## Real-phone tests

Before planning or running real-device UI, smoke, lifecycle, deployment acceptance,
or headless Android device tests, read [docs/real-phone-testing.md](docs/real-phone-testing.md).
Use **GPT-6.1 Terra through Pi** (`providerInstanceId: pi`, model
`openai/gpt-6.1-terra`) with the **Pi-droid extensions** as the device-test operator.
If that exact model or the device tools are unavailable, report the gate blocked
and ask before substituting. One agent controls a physical phone at a time.

Keep the test operator model separate from the app backend's model configuration.
Preserve existing chats, drafts, pairing, project/worktree identities and original
request IDs; test with disposable data within the user's explicit scope.

## Current validation and commit gate

Read [docs/pr-validation.md](docs/pr-validation.md) before claiming this branch is
ready to merge. Earlier milestone results are historical, not fresh passes.
The user requires a real-phone check before the next commit; leave changes
uncommitted while that check is blocked or failing unless the user explicitly
changes that gate. A phone smoke does not replace bridge/controller or build tests.

## Continuation

Read `PROGRESS.md` and `docs/next-steps.md` for the selected step. C01 is design
only; C02a and later implementation require explicit scope. Runtime deployment,
bridge restarts, APK installation, data migration and destructive tests need their
own authorization; permission to test or publish does not imply permission for these.
Keep secrets, runtime databases/history, recovery snapshots and build outputs out
of Git. Never merge a PR automatically.
