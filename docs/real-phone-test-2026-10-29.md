# Real-phone smoke attempt — 2026-10-29

**Latest result: blocked — automatic secure discovery connected, but readiness reported a locked device; no provider smoke.**
Operator: Pi test sub-agent, `openai/gpt-6.1-terra` (operator model, not a claim
about the app backend). The original controller is freshly verified/ready and the
installed package version was queried, but app interaction stopped at the lock
readiness blocker. Earlier launch/navigation observations below are historical,
not a post-recovery pass or proof of the current source build.

## Fresh observations

- Read `docs/pr-validation.md`, the relevant B11 deployment and safety notes, and the pi-droid automation, screen and interaction skills before device work.
- Called `android_ensure_ready` first, without an app package. It failed with `ADB command failed: adb shell dumpsys power`.
- Called `android_preflight` next at 2026-10-29T10:19:50.507Z. It returned `ready: false`, `serial: unknown`, and **No reachable device found**. Authorization, screen state, package/IME and storage could not be checked.
- Stopped device work at the readiness blocker. The installed `dev.fantasticpimobile` package, its version and identity could not be freshly checked. Historical B11 reports version 0.7.0, but is not a fresh observation. An installed APK may predate this checkout; no source build was tested.
- No app launch, drawer/history inspection, project selection, test chat, provider turn, continuity or Changes assertion was performed. No test chat was left. Existing selection and drafts were not inspected or changed by UI actions.
- No fresh bridge readiness or absence of conflicting work was established. No production process was started, stopped or restarted; no settings changed, APK installed, history deleted, or data relocated.

## Secure reconnection retry — 2026-10-29

**Result: blocked; not a pass.** Sole device operator: Pi, `openai/gpt-6.1-terra`; this is not a claim about the app backend model.

- `android_wifi` with `action: auto` and the user-supplied host found no secure Wireless debugging service via mDNS. The user-confirmed current secure endpoint was then tried with `android_wifi` `action: connect`; ADB reported a successful connection. No discovery port was guessed, pairing performed, or network/security setting changed.
- `android_ensure_ready` reported `wasAsleep: false` and `launched: false`. `android_preflight` at 2026-10-29T10:23:18.200Z reported reachable and authorized ADB, screen on, ADBKeyboard installed and available storage, but **ready: false** because the active IME was Gboard rather than ADBKeyboard. The suggested IME change was not made: preservation was explicitly required.
- Stopped at the blocked readiness gate. No fresh package/version identity, app launch, navigation, bridge readiness, project safety, Send, provider turn, same-chat recall or Changes assertion was obtained. No test chat was created. The normal installed `dev.fantasticpimobile` and its relationship to this checkout remain unverified; no source build was tested.
- No UI selection or draft was inspected or changed; no test history was deleted. No bridge was started, stopped or restarted, APK installed, data migrated, phone settings/IME changed, or archived data activated. No screenshots or transcripts were collected. Existing data preservation is based on the actions not taken, not a fresh inventory comparison.
- To proceed, resolve the readiness/IME policy conflict with the user while preserving the existing IME; do not silently change it. Then repeat readiness and preflight and establish fresh existing-bridge ownership/readiness and an explicitly safe disposable project before any Send. The independent regression, controller, Android build/unit/lint and deployment gates remain open.

## Observation continuation — 2026-10-29

**Result: partial; provider smoke blocked, not a pass.** Sole operator: Pi, `openai/gpt-6.1-terra` (operator, not the app backend). This continuation corrects the prior retry's overly broad Gboard blocker: Gboard alone restricts `android_type`, not observation or navigation. No IME change was needed or made.

- `android_ensure_ready` reported already awake; `android_preflight` at 10:24:44Z showed reachable, authorized, screen on, ADBKeyboard installed and storage available. Its only failed check was ADBKeyboard inactive because Gboard was active. `android_screen_state` independently showed unlocked, no overlay. No reconnect or pairing was needed.
- `android_install` version and `android_app` status established installed `dev.fantasticpimobile`, version **0.7.0 (8)**, running but initially backgrounded. `android_app` launch succeeded and `android_look` confirmed its foreground UI. Installation provenance and APK/source hash were not established: this is an installed-app observation, **not a test of the current checkout build**.
- Fresh `android_look` showed the previously selected B11 chat, its locked project and **“Shared status unavailable or conflicting · saved work preserved”**. Opening the chat drawer showed chat categories and attention indicators. Opening Settings displayed the pairing dialog; its **TEST** action was attempted, but subsequent `android_look` and native-only `android_ui_dump` showed no readable test result. Cancel closed the dialog without saving; Back closed the drawer. A final `android_look` showed the original selected chat and the same unavailable/conflicting status. Launch and drawer/settings navigation passed as observations; a healthy owner, idle state and absence of conflicting work were **not established**. The status is not proof of a specific bridge failure or idleness.
- No project was established as safely disposable for this attempt; in particular historical smoke labels alone do not establish present safety. No new chat, typing, Send, provider turn, recall, transcript uniqueness or Changes check occurred. Those assertions remain blocked, not failed app behavior. No review, mutations, operation cancellation, or history deletion was performed.
- The original chat selection remained visible at the end and its composer showed a placeholder throughout; no draft was edited. Other drafts and full data inventories were not compared, so comprehensive preservation is not claimed. Pairing was not saved or changed, and no settings, APK, bridge process, archived data or source files were modified. Screenshots generated by `android_look` remain outside Git; no private transcript or credentials are recorded here.
- To resume Send, independently establish the existing bridge's healthy ownership and zero conflicting work, and identify a currently authorized disposable coding project; do not restart the bridge or change pairing/settings without separate authorization. The failed/cancelled bridge regressions, controller restart, Android build/unit/lint and deployment/migration compatibility gates remain independent and open. No commit or push was made.

## Read-only bridge diagnosis — 2026-10-29

Following the user's fix/diagnosis request, host-side read-only checks examined the
original physical checkout's controller and configured endpoint. No Terra device
interaction or app change occurred in this diagnostic phase.

- Original checkout `scripts/bridge-work status`: `unverified`, `ready: false`,
  reason `owner-process-missing`. The storage lock's referenced process was absent;
  the old saved bridge PID was also absent. These files were left untouched.
- Loaded the original private configuration internally without printing credentials:
  configured port is 8787, pairing token and workspace configuration exist, and no
  alternate data directory is configured. No config change or pairing save occurred.
- Authenticated GET `/health` at that configured loopback port failed with
  **ECONNREFUSED**. No listener was reachable, so live protocol/capabilities/owner
  comparison and app authentication compatibility could not be evaluated.
- This establishes an unavailable configured backend, not a demonstrated client
  cache/schema bug or invalid token. The broad app status does not distinguish
  transport failure from retained conflict, but must not be bypassed to enable Send.
- No production server was started/restarted/stopped, stale lock removed, database
  opened for execution, uncertain request replayed, APK installed, or pairing changed.
  No source fix or successful provider smoke is claimed from these checks.

**Recovery boundary:** obtain explicit permission for a bounded production recovery.
Before starting the existing owner from its original checkout, independently inspect
surviving children/listeners and persisted nonterminal work, create and verify a
private backup, and validate stale-lock ownership. Preserve original paths/IDs and
uncertain-action non-replay; never start from the recovered clone/archive. Then
recheck live compatibility and have Terra repeat the actual phone smoke.

## Post-recovery attempt — 2026-10-29

**Result: blocked before app observation or Send.** Sole operator: Pi,
`openai/gpt-6.1-terra` (the operator, not the app backend model). The approved
B11 Continuity Smoke project was supplied for this attempt; no project selection
or provider dispatch occurred.

- **Device readiness: blocked.** `android_ensure_ready` failed with `ADB command
  failed: adb shell dumpsys power`. `android_preflight` at 14:26:41Z reported no
  reachable device, unknown serial, and could not check authorization, screen,
  IME or storage. `android_wifi auto` with the supplied host found no secure
  Wireless debugging service; `android_wifi connect` to the explicitly supplied
  endpoint returned **Connection refused**. No guessed port, pairing or settings
  changes. Device work stopped at this blocker.
- **Bridge controller: pass with observation limit.** Read-only original native
  `scripts/bridge-work status` reported verified/ready, protocol 6, event and
  history schema 1, maxConcurrent 8, admissions open, zero jobs/reviews and
  active tasks, and 30 total tasks. It also reported `tmuxAvailable: false` and
  an empty window list in this invocation; no independent tmux-pane verification
  was obtained here. No bridge process was started, stopped or restarted.
- **Installed package/version and source provenance: blocked.** No fresh package
  check or app launch was possible. Earlier 0.7.0 (8) is historical; an installed
  APK does not prove the current source was built or tested.
- **App shared refresh, project selection, new chat, actual Send, terminal result,
  recall, ordered/unique visible results, unchanged-work Changes and navigation
  away/back: blocked, not failed.** No chat was created, text entered or provider
  turn sent. No test-chat ID exists for this attempt. The prior app warning is
  historical and was not re-observed after recovery.
- **Preservation:** no phone UI, IME, APK, pairing, selection, draft or history
  action occurred; no original request was replayed or cancelled. This is based
  on actions not taken, not a fresh inventory comparison. No screenshots or
  transcripts were collected; no build, installation, commit or push occurred.

## Automatic discovery retry — 2026-10-29

**Result: blocked at device readiness, not an app failure or smoke pass.** Sole
operator: Pi, `openai/gpt-6.1-terra`, distinct from the app backend model.

- **Discovery/connectivity: pass.** Initial `android_ensure_ready` failed its ADB
  power query; `android_preflight` at 14:44:42Z found no reachable device.
  `android_wifi auto` without a host restriction discovered and connected a secure
  Wireless debugging endpoint. Native host `adb mdns services` separately returned
  `unknown host service 'mdns:services'`; native `/system/bin/getprop
  service.adb.tls.port` returned empty, while the model property returned a model.
  No old port, guessing, scanning, pairing or settings change was used.
- **Readiness: blocked.** After reconnection, `android_ensure_ready` reported
  `Device remains locked; unlock it manually before automation`. Preflight at
  14:45:06Z showed reachable/authorized, screen on, storage and ADBKeyboard
  installed, with Gboard active. `android_screen_state` reported unlocked but also
  an overlay and unknown foreground; this conflicts with the readiness result and
  does not establish a safe unlocked app state. No IME change was made. Stop rather
  than assume the conflicting lock/overlay state is safe; the user needs to unlock
  the phone and dismiss any blocking overlay before a fresh readiness retry.
- **Package/version: pass for query only.** `android_install` version returned
  `dev.fantasticpimobile` 0.7.0 (8). Installed APK provenance and relationship to
  current source remain **blocked**; no build or installation occurred.
- **Controller: pass at observation time.** Read-only original-checkout
  `scripts/bridge-work status` using the native tmux socket reported verified,
  ready, protocol 6, admissions open, idle, zero jobs/reviews/active tasks, 30
  total tasks, and the expected bridge tmux window. No process was changed.
- **App shared refresh, explicit B11 selection, new chat, Send/completion,
  same-chat recall, ordered/unique results, unchanged Changes and navigation:
  blocked.** No app interaction, text input or provider turn was performed; no
  test chat was created. No fresh project safety recheck was needed before Send.
- **Preservation:** no selection, draft, history, pairing, IME or network setting
  was deliberately changed; no requests were replayed or cancelled. This follows
  from actions taken and is not a full inventory comparison. The readiness tool may
  wake the screen; no screenshot or transcript was collected. No bridge restart,
  source edit other than this evidence, commit or push occurred.

## Remaining gates

Unlock the already-authorized device and dismiss any blocking overlay, then repeat
readiness, controller and app shared-status checks before the bounded smoke. Gboard alone
restricts `android_type`; do not change IME. Complete Send/recall and preservation
assertions only if the fresh app status is healthy. APK/source provenance and the
independent regression/controller/build/migration gates in `docs/pr-validation.md`
remain open. The phone check is not a pass.
