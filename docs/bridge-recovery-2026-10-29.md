# Bridge recovery and Termux process identity — 2026-10-29

## Cause and authorization

The installed app's broad shared-status warning was reproduced while the original
configured loopback backend refused connections. The original controller reported
`owner-process-missing`; lock/PID references were absent. No live compatibility or
authentication verdict could be inferred from that unavailable service.

The user then authorized fixing/recovering the bridge and said to continue.
Recovery used the **original physical checkout**, not the new clone/archive. It
preserved pairing/configuration, databases and worktree paths. No Android APK was
installed, device setting changed, or uncertain request resubmitted.

## Pre-start gates and preservation

- No bridge/controller or process with cwd in saved Pi/worktree directories found.
- Configured port 8787 had no reachable listener.
- SQLite integrity `ok`; **30/30 Durable tasks terminal** (27 command, 3 review).
- Located the existing native Termux `work` tmux session using its explicit socket,
  rather than the proot/root-UID default socket. Preserved its original pane.
- Created a private online SQLite backup plus `.env`, Pi sessions/worktrees and
  stale ownership evidence under ignored `bridge/data/maintenance-backups/`.
  Verified backup integrity, exact task-row digest and **238 saved file hashes**.
- Rechecked those gates, then archived only the exact proved-stale lock and used
  the original `scripts/bridge-work start`. No blind lock deletion or second owner.

## Controller identity bug discovered during recovery

The server started and authenticated `/health` returned protocol 6, but the
controller reported `owner-identity-mismatch`. Fresh `/proc` evidence showed the
server executable as Android's `linker64`, with Termux's duplicated Node argv and
an executable mapping for the expected Node file. Cwd, HTTP PID, lock PID and
native tmux parent matched. This is distinct from the original absent bridge.

Fix: `bridge/src/process-identity.js` supports this narrow Android loader case
only when the allowlisted linker path, exact Node argv, executable mapping path,
file device and inode all match. Arbitrary loaders, mismatched argv, non-executable
maps, wrong device/inode and deleted mappings fail closed. The controller retains
cwd, server entry-point, start-tick and authenticated HTTP/pane ownership checks.
Direct native Node matching remains supported.

Applied only the helper and controller update to the original checkout, backing
up its prior controller privately. This did **not** restart the newly running
server or change its configuration. Admissions were paused during preservation
checks and explicitly resumed after verification.

## Fresh results

- `cd bridge && node --test test/process-identity.test.js`: initially red for the
  missing helper; after implementation **7/7 passed**. Cases include direct Node,
  supported Android argv, foreign loader/argv/map refusal, missing evidence and
  large Linux device-number handling.
- Original production controller: **verified / ready**, protocol **6**, correct
  authenticated process/owner, event/history schema **1**, eight slots and one
  dedicated native tmux window.
- Maintenance: **idle**, zero jobs/reviews; admissions explicitly resumed.
- **All original 30 task rows and 238 config/session/worktree hashes unchanged**;
  original native tmux pane unchanged. No provider dispatch during recovery.
- Full isolated `python3 scripts/check-bridge-work.py` rerun still failed its
  initial `start` command. Follow-up fixture status in the assertion had protocol
  6 and `reason: null`; this is not a passing controller lifecycle result. Startup
  timing/pane checks require further diagnosis; no environment-only cause claimed.
- Other publication regression/build gates remain open in
  [pr-validation.md](pr-validation.md). This recovery does not make them green.

## Phone and publication gate

GPT-6.1 Terra through Pi with Pi-droid must repeat the bounded phone smoke under
[the device-testing policy](real-phone-testing.md). Results belong in
[the dated phone record](real-phone-test-2026-10-29.md). Installed-app observations
do not establish a new source/APK build. Keep changes uncommitted until the user's
phone gate passes or is explicitly changed; update existing draft PR #1 rather
than creating a duplicate. Do not merge while independent gates remain open.
