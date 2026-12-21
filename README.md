<img alt="Workshop dog illustration for fantastic-pi-mobile" src="docs/workshop-mascot.webp" width="640">

# Fantastic Pi Mobile ✦

**Use Pi from an Android chat, then review the actual diff on your phone.** Type or dictate a request. Each chat works on its own Git branch so you can switch tasks without mixing edits.

[Get the app](#1-build--get-the-android-app) · [Start the bridge](#2-run-the-bridge-in-termux) · [Pair](#3-pair-and-talk) · [Review changes](#review-and-integrate-code) · [Safety](#durability-and-safety)

Android 8+ · Kotlin · Termux on the same phone · Development build

<details>
<summary>Meet the Workshop mascot 🐾</summary>

![Illustrated brindle Workshop dog, fantastic-pi-mobile mascot](docs/workshop-mascot.gif)

[View the still illustration](docs/workshop-mascot.webp).

[More project mascots at Rui’s Workshop](https://rui-dog-portfolio.joseruiacosta.chatgpt.site).

</details>

## Should I use it?

- **Use Fantastic Pi Mobile** for separate conversations, editable voice drafts, file-by-file review and saved test output. Your existing Pi CLI does the work.
- **Stay in [Termux](https://github.com/termux/termux-app)** for custom terminal widgets or full control over your [Git worktrees](https://git-scm.com/docs/git-worktree). The app cannot render every extension or resolve merge conflicts.
- **Add [Pi-Droid](https://github.com/RuiCostafrg/pi-droid)** only if you also want authorized Android device actions. Neither ADB nor a device-control extension is needed to chat about code.

> **Local bridge, not an offline model.** Pi uses your configured provider. Speech may use a cloud service. History is unencrypted on disk. A worktree separates files, not permissions. Start with a trusted, disposable project.

## Before you start

| Where                    | What you need                                                                                                                                        |
| ------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| Android phone            | The APK, Termux and a clone of this repo inside Termux. Speech input is optional.                                                                    |
| In Termux                | Node 22.19+ with `node:sqlite` (24 recommended), npm, Git with worktrees, an authenticated Pi CLI and a trusted repository with at least one commit. |
| Only if building the APK | JDK 17, Android SDK 35 and the source on your build machine.                                                                                         |

## 1. Build / get the Android app

**Get a debug APK:** open [Build and test](https://github.com/RuiCostafrg/fantastic-pi-mobile/actions/workflows/ci.yml), choose a successful run from a revision you trust and download `fantastic-pi-mobile-debug` if available. Extract the archive and install `app-debug.apk` on the test phone. This is not a signed Play Store release.

**Or build it:** open the checkout in Android Studio and build `app`, or run this from its root on Linux or macOS:

```sh
./gradlew assembleDebug lintDebug testDebugUnitTest
```

The APK is at `app/build/outputs/apk/debug/app-debug.apk`. The [CI workflow](.github/workflows/ci.yml) also runs the Node bridge tests. The app targets Android 15 and supports API 26+. Building inside Termux requires separate tools, including an ARM-native AAPT2. See [the build notes](PROGRESS.md).

## 2. Run the bridge in Termux

On the phone, clone this project once if you don't already have it:

```sh
git clone https://github.com/RuiCostafrg/fantastic-pi-mobile.git
```

First confirm Pi works in the **project you want to edit**, not the bridge directory. Replace the example paths with your own.

```sh
cd /path/to/your/trusted/project
pi
```

Confirm the provider and coding tools work, then exit Pi. Non-Git directories are rejected. Configure the bridge from the **Fantastic Pi Mobile checkout**:

```sh
cd /path/to/fantastic-pi-mobile/bridge
npm ci --omit=dev --ignore-scripts
test -f .env || cp .env.example .env
```

For first-time pairing only, generate a random secret in a private terminal:

```sh
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

Edit `.env`. Keep an existing token if you're already paired. Replace the placeholders below and never share the token in chat, logs or screenshots.

```dotenv
PI_WORKSPACE=/absolute/path/to/your/trusted/project
PI_BIN=pi
FANTASTIC_PI_MOBILE_TOKEN=replace_with_generated_secret
```

Use an absolute executable path if `pi` isn't on the bridge's `PATH`. For a local-only repository, set `PI_DEFAULT_BRANCH=main` (or the actual local default). Otherwise the default setup needs access to the remote. See [worktree behavior](#isolated-coding-worktrees).

Start **one** bridge and leave Termux running:

```sh
node --env-file=.env src/server.js
```

The bridge listens only on `127.0.0.1:8787`. The APK does not start Termux, install Pi, configure ADB or grant permissions. Android battery management may stop the process. A wake lock can help but cannot guarantee survival.

## 3. Pair and talk

1. Open **☰ → Settings**, or **⋮ → Settings** inside a chat. Keep `http://127.0.0.1:8787`.
2. Enter the **same token** as in `.env`, save and tap **Test**. If it fails, check that the bridge is running on this phone and both tokens match.
3. Start a **New chat** and choose or register a trusted Git project. Existing chats keep their project. Use a new chat to switch.
4. Type **“Summarize this README without editing files or controlling the phone.”** Or tap **Talk**, dictate and edit. Review the draft, then tap **Send**.
5. Check the reply against your project. A read-only answer should leave no changed files. Inspect any approval before accepting. **Stop** cancels the request, not the effects of completed actions.

Once that works, try **“Fix one typo in the README. Don't commit.”** Open **Changes** to inspect the diff. [Review and integration](#review-and-integrate-code) explains how to test, commit or merge locally.

**If the connection drops:** check the original chat before resending. **Status unknown** means the bridge hasn't confirmed the state. If a job is **interrupted**, inspect your changes first. [How recovery works](#durability-and-safety).

## How it works

```text
Android app · typed or edited speech draft
    ↓ bearer token on localhost
Termux · Node bridge + Pi Durable journal
    ↓ Pi coding-agent RPC
One Pi session and Git worktree per chat
```

The app uses Android's built-in SQLite API (no hosted database). Pi Durable commits request IDs, task intent, status, extension dialogs, and results to a second SQLite database in Termux. Pi keeps a separate persistent conversation session for each chat. There is no second “router model” and no second set of model credentials: actual work goes through your existing Pi CLI.

### Included

- Voice input using Android's installed speech activity; typing works without it.
- Review/edit before Send; no hot microphone or automatic execution.
- SQLite request history, retained across app restarts.
- Independent persistent Pi conversations, code editing, and installed Pi extension discovery.
- Slide-out chat drawer with New chat, title search, lifecycle sections, rename, pins, and running/approval badges.
- Explicit user-finished tasks, reversible archiving, and a separate searchable archive view.
- Per-chat drafts, transcripts, approvals, and Stop; up to eight chats can work simultaneously by default (configurable 1–32).
- A persistent Git worktree and dedicated branch per chat, based on the current default branch.
- Native **Changes** screen: working/committed file lists, colored diffs, selected-file commits, recorded test commands/results, and explicit local merges.
- Extension confirmation, selection, input, and editor dialogs.
- Tool progress, completed assistant messages, cancellation, and connection errors.
- Foreground request verification: Checking status / Status unknown instead of trusting saved running flags; approvals require fresh, per-request evidence.
- Stable client request IDs: reconnecting after a lost HTTP response does not create a second job.
- Durable restart handling: **an externally dispatched action is never automatically replayed**.
- Keystore-encrypted pairing token; loopback-only HTTP server; authenticated endpoints.
- Gradle wrapper and a GitHub Actions workflow for APK builds, Android lint, and bridge integration tests.

### Optional device and emulator setup

Device actions require pi-droid and its ADB/device setup to already work in the **bridge's Pi environment**. The Android APK itself does not bypass Android's sandbox.

For an emulator with a bridge on your workstation, forward the port with `adb reverse tcp:8787 tcp:8787` and keep the app's localhost URL. Remote hosts require a properly authenticated HTTPS tunnel/reverse proxy; plain HTTP to non-localhost hosts is deliberately blocked by the app.

### Existing tmux `work` setup

An explicit `scripts/bridge-work status|start|pause|resume|stop` workflow now supports a dedicated, detached `work:fantastic-pi-mobile-bridge` window, private idle backups and admission-paused graceful stops. It never changes other panes or owns/releases the shared wake lock. In one user-assisted recovery check, a single 120-second bash job finished with the expected result and the same request ID after the reported screen-off interval. Independent Asleep instrumentation, longer/Doze/stress survival remain unverified. Do not start a second bridge or stop an active one; follow [the first-migration and recovery procedure](docs/bridge-work.md). Tmux/wake locks do not guarantee Android process survival, and there is no automatic restart/replay.

### Optional pi-droid host-management plugin

The [Fantastic Pi Mobile plugin guide](plugins/pi-droid-fantastic-pi-mobile/README.md) explains installation,
configuration and the `fantastic-pi-mobile.status|start|pause|resume|stop` actions. It is **not
activated automatically**. Check `android_plugin_status` first; after explicit
installation/configuration and reload, invoke these through
`android_plugin_action` with plugin `fantastic-pi-mobile` and action such as `fantastic-pi-mobile.status`.
Status takes `{}`; mutations require `{ "confirmed": true }` plus human approval.
Do not use an autonomous cycle to manage the bridge: heartbeat is deliberately
a no-op. Host-local paths refer to the pi-droid host, not the selected ADB phone.

Reusable identity and passive power-observation helpers are TypeScript library
APIs in pi-droid; see its `docs/local-reliability-helpers.md`. They are not new
agent tools or a replacement for Fantastic Pi Mobile's Python fixture harness. No automatic
pairing, restart, stale-lock cleanup, wake/unlock or work replay is provided.
Physical screen-off acceptance remains separate and unverified by this migration.

## Multiple chats

Tap **＋** in the top bar or **☰ → New chat**. The drawer groups chats in this order:

1. **New chats** — conversations without a submitted message, including unsent drafts.
2. **Needs attention** — requests awaiting feedback/approval, completed Pi replies ready for review, and stopped/failed/interrupted requests.
3. **Working** — connecting/queued/running requests, with muted grey labels. Approval requests move up to Needs attention.
4. **Finished** — tasks you explicitly marked finished, with **✓ Finished by you**.

Search filters titles within the current view. Pins order chats **within** a lifecycle section; they never move running/finished tasks above attention items. Use **⋮** beside a chat (or long-press it) to rename or pin it. Drafts and selected chat survive normal app restarts. Completion in another chat does not switch your selection, and **Stop** targets only the current chat's request.

On returning to the app, saved active requests show **Checking status** until individually verified. Connection failures show **Status unknown**—work may still be running, so this is not a failed/completed result. Unverified chats appear under Needs attention rather than claiming current work/approval. Approvals require fresh evidence; backgrounding, connection loss or an interrupted result hides/dismisses stale dialogs. The app checks the same request IDs without replaying dispatched jobs. This does not keep Termux alive or deliver background notifications.

### Finish, archive and restore

A **completed Pi reply is not a finished task**. Review it and continue the conversation, or tap **Mark finished** (also in **⋮**). Only you mark a task finished; running/approval-waiting requests cannot be finished or archived. Finished chats remain visible at the bottom with a checkmark.

Use **⋮ → Archive chat** on a finished chat to remove it from the main sidebar. **Archive (N)** opens the separate archive list; history and Pi context are preserved. Open an archived chat to read it and tap **Restore chat** to bring it back into Finished. **Reopen chat** returns it to Needs attention; sending a new message from a finished chat also reopens it automatically. Archived chats cannot send requests until restored. Archive/finish state is local to this Android installation, not a bridge-side deletion or cross-device sync.

Each chat has its own model conversation: a new chat does not automatically receive another chat's messages. Renaming a chat does not reset its context. Existing pre-upgrade history stays in **Main chat**.

### Isolated coding worktrees

On its **first request**, each chat (including old chats after upgrade) gets a dedicated Git worktree and `pocket/<repo-key>/<chat-key>` branch. The bridge launches Pi **inside that worktree**. Later messages, reopen, restore and bridge restarts reuse it without resetting/rebasing, preserving commits and uncommitted edits.

By default, a new worktree discovers the configured remote's current default branch (`PI_GIT_REMOTE=origin`), fetches its latest tip, and starts a new branch there. The original checkout may be on another branch or dirty: neither is copied or modified. Git/network/setup failures fail the request; there is **no fallback to the shared checkout**. Existing worktrees need no fetch to continue.

For an offline/local-only repository, explicitly set `PI_DEFAULT_BRANCH=main` (or your actual local default branch). This selects the current committed **local** tip instead of discovering/fetching a remote. Uncommitted/ignored files, `.env`, installed dependencies, build outputs and untracked project-local extensions are **not copied**. Install dependencies separately in a worktree as needed. Global Pi extensions/settings remain available; project resources must be committed and trusted at their new location, or configured via trusted absolute `PI_ARGS` paths.

Worktrees and private identity/base manifests live under `bridge/data/worktrees/` by default. Workspace metadata (`cwd`, branch, base branch and base commit) is persisted with each bridge job; open **⋮ → Workspace details** to view/copy it. Finishing/archiving a chat does **not** delete its worktree, commit, merge, or push anything. To integrate work, review its diff and explicitly merge/cherry-pick the branch. Concurrent worktree edits no longer overwrite each other's working files, but merging changes to the same lines can still conflict. Do not remove/prune worktrees while the bridge is using them; missing or manually switched worktrees fail closed rather than being reset.

**Worktrees are not security sandboxes.** Git objects/configuration/remotes, provider credentials, tools and the physical phone remain shared. A tool can explicitly access other checkouts or private history if filesystem permissions allow; a workspace instruction discourages this but cannot enforce an OS boundary. Concurrent device actions, shared services/ports and Git-wide operations can still conflict.

The bridge admits one active request per chat and **eight** across chats by default. Configure `PI_MAX_CONCURRENT=1` through `32` in `.env` and restart the idle bridge to adjust this. This limits **active requests**, not the number of saved chats/worktrees. Higher limits consume more RAM/CPU, provider quota and money; the former limit of three was a conservative phone default, not a Pi limit. Additional app requests wait/retry with their original IDs. Keep Termux alive; this feature does not add an Android foreground service. There is no chat deletion/export UI yet.

Research and design rationale: [docs/session-navigation-research.md](docs/session-navigation-research.md).

## Review and integrate code

**Diff → test → commit selected files → optionally merge locally.** Commits make earlier test results stale. Run your checks again on the revision you intend to integrate.

When a chat has actual working or committed code changes, tap **Review N changed files** (or **⋮ → Changes**). Empty chats and ordinary answers do not show Changes. Committed files keep it available until integration; a running repository action or uncertain saved request also keeps an entry so you can inspect/stop/resolve it.

Tap a file for a **full-screen unified diff** with before/after line numbers, red/green line backgrounds and horizontal scrolling for long code. **Raw patch** and **Copy patch** preserve the exact original text. Generated branch names, directories, HEAD and local ahead/behind counts live under **Branch & folder details** rather than overwhelming the file list. Opening review never creates a checkout. [UI research and design](docs/mobile-review-design.md).

1. Review working files. Check only the files you intend to commit; nothing is preselected.
2. **Run tests** asks for an exact shell command. It runs in the chat’s project directory with full Termux permissions, has a two-minute timeout, and can be stopped. The app records the actual exit code/output; assistant prose is not test evidence. A changed revision—including a commit—marks older evidence stale.
3. Select working files, then **Commit N selected files** asks for a message and confirmation. It commits each selected file’s **whole current content**, not selected hunks. Unrelated pre-staged files are excluded. App-made commits/merges skip Git hooks and GPG signing; run required checks explicitly. Nothing is pushed.
4. After committing all working changes, **Merge into `<default>`** asks for explicit local-integration confirmation. The original checkout must be clean, on that branch, with no unfinished Git operation. All Pi requests must finish. Merge conflicts and local ignored/untracked path collisions are checked before updating the target. This changes the **local original checkout**, not the remote. Unexpected failures are left for inspection, never automatically reset or aborted.

Actions bind to a review revision; changed files/branch state require a refresh and new confirmation. A repository action temporarily blocks new model admissions (existing unrelated requests may continue, except a merge cannot start while any are active). Operations have persisted IDs and Durable dispatch-intent records: reconnect checks an uncertain ID, an explicit retry uses the same ID, and a dispatched action is not replayed after restart. Archived chats are read-only in the Android Changes UI until restored.

**Not a sandbox or a guarantee of code quality:** a test command can alter files or access anything Termux can; recorded success means that command exited zero for the recorded Git working revision, not that every possible test passed or that the environment is unchanged. Avoid external editors/Git commands during review actions. Previews/output are bounded; large changes, submodules/special files, conflicts, interactive signing/hooks, PR creation, remote pushing, hunk staging and destructive cleanup require manual work. Full details: [docs/changes-review.md](docs/changes-review.md).

## Extension compatibility

The bridge launches the **real installed Pi executable** in RPC mode from the chat’s bound-project worktree (`PI_WORKSPACE` bootstraps the frozen legacy default), without disabling extensions, skills, MCP, or built-in coding tools. It uses your Pi credentials/settings, user extensions, and trusted project resources.

Optional `PI_ARGS` in `.env` is a JSON array of additional CLI flags, for example explicit `-e` extension paths. This is trusted local configuration, not input the app or model can change.

**Not every terminal UI feature is portable.** Pi RPC supports confirm/select/input/editor dialogs and notification/status updates. Custom terminal components, themes, terminal input hooks, and full TUI widgets do not render in Android. Image tool results are usable by Pi where supported, but this MVP does not render attachments/screenshots in the conversation. Native pi-durable extensions and coding-agent extensions are different APIs: existing coding-agent extensions run inside Pi RPC rather than being imported into Durable.

## Durability and safety

- One active job per chat, with bounded parallelism and a separate persistent Git worktree/branch per chat. Requests in the same chat reuse only that chat's Pi conversation and checkout.
- HTTP acceptance means persisted/queued, **not completed**.
- If an app request loses its response, it retries the **same UUID and text**.
- A job not yet dispatched can resume after a bridge restart.
- Once dispatch intent is committed, a restart marks uncertain work **interrupted**, rather than executing it again. Inspect Git diffs/device state before manually issuing a new request.
- There is an unavoidable crash window between committing dispatch intent and launching Pi; even a command that never started may be marked interrupted. This chooses safety over automatic replay.
- Cancellation terminates the Pi process group; it **does not undo** prior edits, sends, purchases, or device actions. Detached/external work may outlive it.
- Provider/tool failures are displayed as failures. Inspect changes before retrying.
- The bridge enforces an exclusive storage lock. If it crashes, verify no bridge/Pi child is still running before deleting `bridge/data/bridge.lock` and restarting. Never open the same storage with multiple bridge processes.

**This is a powerful local agent, not a sandbox.** The Send button authorizes a request, and extensions may ask for approvals, but there is no universal per-tool approval gate. Pi has the permissions of your Termux user and configured tools. Do not use it on untrusted projects, expose the port publicly, or dictate secrets.

Speech recognition is handled by your installed speech provider and may use its cloud services. Conversations may be sent to your Pi model provider. SQLite history/session files are local but **not encrypted**. Tokens are Keystore-encrypted in the app; bridge secrets stay in the ignored `.env`. App backups are disabled. No credentials, conversations, APK signing keys, or private project files belong in this public repository.

## Development

From the repository root, run the bridge suite:

```sh
cd bridge
npm ci --ignore-scripts
npm test
```

To lint and check formatting with the pinned Oxlint and Oxfmt, run `npm run lint:oxc` and `npm run format:check` in `bridge` or in `plugins/pi-droid-fantastic-pi-mobile`.

Integration tests use real Pi Durable SQLite storage and a deterministic fake RPC child, with no model costs or device actions. They cover persistence/reopen, duplicate admission, conflicting IDs, atomic per-chat admission, bounded parallelism, session isolation/legacy compatibility, approval responses, cancellation, provider failures, handled extension commands, HTTP auth/validation, timeouts, and interrupted-command non-replay. Repository-review tests use real temporary Git repositories and shell commands to cover selected commits, staging isolation, stale revisions, real test evidence, dirty-target/conflict/ignored-file guards, snapshot races, and action non-replay.

### Real-phone testing

Use **GPT-6.1 Terra** through Pi (`openai/gpt-6.1-terra`) with **Pi-droid** as the
real-phone test operator. Follow [the device-testing policy](docs/real-phone-testing.md)
for model selection, readiness, preservation, authorization and commit gates.
This does not change the app backend's model. The
[latest attempt](docs/real-phone-test-2026-10-29.md) is **partial**: secure ADB
connected and installed-app launch/navigation passed, but shared status was
unavailable/conflicting. Send/recall and the current source build remain unverified.

### Diagnostics and on-device checks

Android diagnostics use the `FantasticPiMobile` Logcat tag:

```sh
adb logcat -s FantasticPiMobile:I
```

The bridge writes JSON metadata to stderr: HTTP route category/status/duration, job IDs/state transitions, and Pi subprocess acceptance/completion. Redirect stderr to a private, ignored local file if needed. The local test deployment uses `bridge/data/bridge.log`. Diagnostics deliberately omit tokens, Authorization headers, arbitrary URLs, prompts, answers, and raw exception messages. These are troubleshooting logs, not a full audit trail; existing SQLite/Pi session history still contains conversation content. Log files currently need manual retention/rotation.

With the main app screen visible, read-only ADB checks are available:

```sh
# Before pairing (does not unpair or erase existing settings):
python scripts/check-ui.py unpaired
# After the latest request completes (checks latest, not an older answer):
python scripts/check-ui.py done --contains Benfica
# After stopping the latest request:
python scripts/check-ui.py cancelled
```

These scripts require Python and authorized ADB; `ANDROID_SERIAL` selects a device when needed. They never print the UI tree or conversation contents. The unpaired screen offers **Pair bridge** and labels saved active work **WAITING FOR PAIRING**. New unpaired submissions open Settings rather than adding another undeliverable job. Existing pending requests keep their IDs and resume after pairing.

### Layout

- `app/src/main/java/dev/fantasticpimobile/` — Kotlin activity, SQLite history, HTTP client and Keystore token storage.
- `bridge/src/store.js` — Durable task definition and persisted request state.
- `bridge/src/rpc.js` — isolated Pi subprocess and JSONL protocol.
- `bridge/src/workspaces.js` — stable per-chat Git worktrees and validation.
- `bridge/src/review.js` — repository snapshots, diffs, selected commits, test commands, and guarded local integration.
- `app/src/main/java/dev/fantasticpimobile/ChangesActivity.kt` — native review/confirmation screen.
- `bridge/src/server.js` — authenticated loopback API.
- `bridge/test/` — deterministic integration suite.
- [`.github/workflows/ci.yml`](.github/workflows/ci.yml) — Android build, lint, JVM tests, debug APK and bridge tests.

### API

Every route requires `Authorization: Bearer <token>`.
B05 adds the **source/fixture-only, not deployed** protocol-6 shared interface:
[conversation API, gates and evidence](docs/conversation-api.md). Old routes remain;
B06 adds a **source/synthetic-fixture-only** non-executing history import/read lane:
[history import, receipts and limits](docs/conversation-history-import.md).
Android export/cache integration and terminal client rollout remain later steps.
The protocol-5 project contract and capability requirements are in
[docs/project-api.md](docs/project-api.md). Project discovery/selection is implemented
in the backend source. Android project/request persistence and capability checks
passed host and isolated Android database tests:
[step-06 evidence](docs/android-project-state.md). The native picker passed its
isolated UI tests ([step 07](docs/project-picker.md)); independent-worker reconnect,
response-loss and headless Android client-close tests passed
([step 08](docs/project-lifecycle.md)). See [step 09](docs/project-deployment.md) for the local app migration and two-project checks.

<details>
<summary>Authenticated routes and request fields</summary>

| Method     | Route                                                                     | Purpose                                                                                                                                                                                                                     |
| ---------- | ------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| GET        | `/health`                                                                 | Authenticated liveness, source protocol 6 with `conversationCore: true`, `eventSchemaVersion: 1`, stable `ownerId`; `projectBindings: true`, `processId`, `worktreeIsolation: true`, `changesReview: true`, `maxConcurrent` |
| GET / POST | `/v1/conversations`                                                       | Gated bounded catalogue / idempotent explicit-project empty chat creation, no execution                                                                                                                                     |
| GET        | `/v1/conversations/:id`                                                   | Consistent bounded snapshot and high-water/feed cursor                                                                                                                                                                      |
| GET        | `/v1/conversations/:id/events`                                            | Bounded ordered committed events with scoped cursor/page tokens                                                                                                                                                             |
| POST       | `/v1/conversations/:id/approvals/:approvalId/response`                    | Exact occurrence + response-ID durable receipt, no uncertain delivery replay                                                                                                                                                |
| POST       | `/v1/conversations/:id/history/imports`                                   | Gated bounded historical evidence manifest; immutable import/conflict receipt; never execution                                                                                                                              |
| GET        | `/v1/conversations/:id/history/imports/:importId`                         | Exact saved manifest and acknowledgement recovery                                                                                                                                                                           |
| GET        | `/v1/conversations/:id/history`                                           | Bounded pinned historical/unresolved evidence pages, no actionable approvals                                                                                                                                                |
| GET / POST | `/v1/maintenance`                                                         | Global model/review admission state and idle counts; POST `{paused: boolean}` pauses/resumes new IDs without cancelling work or blocking exact-ID recovery                                                                  |
| GET / POST | `/v1/projects`                                                            | List trusted projects; deliberately register `{source, name, branchPolicy, confirmRegistration: true}` without executing work                                                                                               |
| GET        | `/v1/sessions/:sessionId/project`                                         | Read immutable binding, or 404 if unbound; no checkout creation                                                                                                                                                             |
| POST       | `/v1/jobs`                                                                | Submit `{requestId, text, sessionId, projectId?}`; returns persisted job with accepted project. Omitting `sessionId` uses legacy `pocket`; omitted project uses the established binding or frozen default                   |
| GET        | `/v1/jobs/:id`                                                            | Poll status, answer, tool progress, pending dialog                                                                                                                                                                          |
| POST       | `/v1/jobs/:id/ui`                                                         | Respond with matching dialog `id` and `confirmed`, `value`, or `cancelled`                                                                                                                                                  |
| POST       | `/v1/jobs/:id/cancel`                                                     | Stop a task; no rollback                                                                                                                                                                                                    |
| GET        | `/v1/sessions/:sessionId/changes?summary=1`                               | Lightweight chat-scoped changed-file counts and active-action availability; no checkout creation or content hashing                                                                                                         |
| GET        | `/v1/sessions/:sessionId/changes`                                         | Revision-bound file/branch snapshot, last operation and test evidence; `refreshRequired` means read again before acting                                                                                                     |
| GET        | `/v1/sessions/:sessionId/diff?revision=…&scope=working\|committed&path=…` | Bounded diff for a listed file                                                                                                                                                                                              |
| POST       | `/v1/sessions/:sessionId/actions`                                         | Persist `{operationId, revision, action, projectId?}` against the chat binding; `commit` also takes `paths,message`, `test` takes `command`, `merge` needs no extra fields                                                  |
| GET        | `/v1/sessions/:sessionId/actions/:operationId`                            | Resolve an uncertain request using its exact saved ID                                                                                                                                                                       |
| POST       | `/v1/sessions/:sessionId/actions/:operationId/cancel`                     | Stop a test action only; no rollback                                                                                                                                                                                        |

</details>

Statuses: `queued`, `running`, `done`, `failed`, `cancelled`, `interrupted`. The app also stores `sending` before server acknowledgement and `rejected` for invalid/conflicting admission. Results are bounded; full coding-agent history lives in Pi's session files. The MVP retains request history indefinitely; retention/export controls are follow-up work.

## Multi-project deployment verified (2026-10-20)

The [0.7.0 / protocol 5 deployment report](docs/project-deployment.md) covers a **local installation**, not a public release or a fresh run against every commit.

| Check                   | Recorded result                                                                         |
| ----------------------- | --------------------------------------------------------------------------------------- |
| Bridge suite            | 69/69 passed                                                                            |
| JVM unit tests          | 22 tests, no failures or errors                                                         |
| Two disposable projects | Separate project bindings, one-file diffs, in-app test output and client reopen checked |

The two-project smoke test did not commit, merge or push. It tested isolation and recovery, **not** response speed or overnight survival.

<details>
<summary>Earlier checks and remaining gaps</summary>

The October 16 checkpoint reported 38 bridge-side tests and 24 Android fixture checks. These are earlier results, not additional tests to add to the table. Separate checks exercised per-chat drafts and cancellation, foreground status, scoped commits, stale test results, local integration on a disposable project, 320 dp layouts and large fonts. See [reliability baseline](docs/reliability-baseline.md) and [progress notes](PROGRESS.md).

The recorded checks do not establish end-to-end voice reliability, complete on-device extension dialog coverage or Android background survival.

</details>

## Package migration verified (2026-10-19)

The tested installation used the application ID **`dev.fantasticpimobile`**, not the former
package. Existing chats were migrated with their IDs and organization preserved;
pairing was re-encrypted under the new Android Keystore key. A real pi-droid
foreground Send/response/relaunch check passed. See [migration evidence and
rollback notes](docs/repository-rename.md) before migrating another installation.
In that migration the old app was retained but disabled, not uninstalled; an uncertain old request was
preserved as interrupted rather than replayed. This is not a background-survival guarantee.

## Next milestones

- On-device end-to-end coverage with actual voice and pi-droid actions.
- Streaming committed partial output, screenshot attachments, and optional text-to-speech.
- Cross-repository work in a single chat, conflict-resolution/PR/push and safe worktree cleanup UI, full-text history search, and data deletion/export.
- A foreground-service integration and clearer per-action approval policies.
- Release signing and installable GitHub Releases.

## License

MIT. Pi and its extensions retain their own licenses.
