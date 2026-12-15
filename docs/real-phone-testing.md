# Real-phone testing policy

Applies to future real-device UI/computer-use smoke tests, deployment acceptance,
lifecycle tests and headless Android device runs. Historical evidence retains its
original operator and date. Host-only bridge/JVM tests do not need a phone operator.

## Operator selection

Use **GPT-6.1 Terra**, via the **Pi provider** with model ID
**`openai/gpt-6.1-terra`**, to operate the phone using the **Pi-droid extensions**.
In T3 delegation this is `target: { providerInstanceId: "pi", model:
"openai/gpt-6.1-terra" }`; verify current capabilities first. Resolve through the
available orchestrator rather than inventing a model alias or changing global
Pi configuration. Unavailable model/tools means **blocked**; ask the user before
any substitution. Record the actual provider/model used.

This selects the **test operator**, not the bridge's Pi inference model. Keep app
backend configuration unchanged unless separately authorized. A valid Terra UI test
does not prove that the app backend uses Terra. Do not relabel past tests as Terra.

Use one device-driving agent per physical phone. Parent agents and other workers
may edit unrelated files, but must not send concurrent device commands. Child
agents perform the assigned test themselves without further delegation.

## Ordered procedure

1. **Scope:** read the selected task, latest `PROGRESS.md`, `next-steps.md` and
   validation blockers. Announce visible interaction before running it. Establish
   the intended package, installed-app versus newly built-source claim, allowed
   provider turns and fixture/production boundaries. Authorization for UI testing
   does not include installation, bridge maintenance or production migration.
2. **Readiness:** read the Pi-droid automation, screen and interaction skills.
   Call `android_ensure_ready`, then `android_preflight`. If disconnected, locked,
   unauthorized or ambiguous between devices, stop and report what the user needs
   to do. Secure reconnection to an already-authorized device may be attempted
   within agreed scope; pairing and settings changes remain user-controlled.
   Keep existing IME, screen lock, battery, network and other settings unchanged.
   Inspect individual preflight checks: Gboard active / ADBKeyboard inactive alone
   is a text-entry capability warning, not a blocker to observation/navigation
   when connectivity, authorization and unlocked-screen readiness are verified.
   Record the warning and continue only actions supported by verified capabilities.
   Use `android_type` only when its keyboard requirements are satisfied; otherwise
   use bounded, safely quoted ASCII `input text`/key events through Pi-droid's
   shell/key tool if appropriate, without switching IME. If safe text entry cannot
   be verified, retain observation-only scope and stop before Send.
3. **Identity:** verify the actual package/version and, for source-build claims,
   the tested APK/build hash and installation provenance. The normal package is
   `dev.fantasticpimobile`; isolated fixture packages are
   `dev.fantasticpimobile.reliability` and `.reliability.test`. Installation or
   replacement needs separate agreement and package/signature/preservation gates.
4. **Runtime:** establish fresh existing-bridge readiness and exact ownership
   before any Send. Missing lock or failed health is not proof of idle. Preserve
   the single independently owned production bridge. Archived recovery databases,
   lock/PID files and old worktree paths must remain inactive.
5. **Observe and act:** use fresh `android_look`/UI observations and selector-based
   Pi-droid actions, not remembered coordinates. Preserve original selection,
   unsent drafts, organization, pairing/history and pending operation IDs. Use a
   new clearly named test chat and an explicitly safe/disposable project for any
   allowed coding effects. No deletion of test history without agreement.
6. **Bounded smoke:** when authorized and healthy, verify launch/navigation,
   send/completion and same-chat recall with harmless no-tool/no-edit prompts.
   Check fresh status, transcript uniqueness, unchanged-workspace Changes behavior
   and safe navigation/reopen as applicable. Provider turns require their own
   authorized scope; unresolved project safety blocks Send. Approval, Stop,
   terminal detach, offline, screen-off or host-death cases require an explicitly
   scoped scenario; never cancel unrelated work or infer these from a short smoke.
7. **Evidence:** write a dated test record with actual operator/provider/model,
   commands/tools, device readiness (without serial/secrets), APK/source scope,
   assertions, failures, preservation and any test chat left behind. Distinguish
   **pass**, **fail** and **blocked**. Keep raw screenshots, private text, tokens,
   databases and full transcripts outside Git. Link the record from current
   progress/validation docs; leave older results historically accurate.

## Completion and publication gate

A pass requires actual completion of every assertion in the agreed scenario, with
fresh package/source identity and preservation evidence. Failed readiness is a
blocked attempt, not an app pass or app defect. An installed-app smoke is not a
claim that the current checkout/APK was built or tested.

The user currently requires a real-phone check **before the next commit**. While
that check is blocked/failing, keep code and instruction/evidence edits uncommitted
unless the user explicitly allows a different gate. Record results before any
otherwise authorized commit/push, and keep a PR draft while independent regression,
build/controller or migration gates remain open. Permission to create a PR does
not authorize merging it or deploying production.

## Latest attempt

[2026-10-29 Terra attempts](real-phone-test-2026-10-29.md): **partial**. Secure
ADB reconnection succeeded; installed package 0.7.0 (8) and launch/navigation were
observed with Gboard preserved. Shared status was unavailable/conflicting, blocking
Send/recall. Source-build provenance remains unverified; no provider turn occurred. [Publication validation](pr-validation.md) retains the separate failed
and cancelled regression/controller gates.

Short continuation prompt:

> Use GPT-6.1 Terra through Pi with Pi-droid. Read docs/real-phone-testing.md and
> docs/real-phone-test-2026-10-29.md, then resume the bounded real-phone smoke after
> fresh readiness checks. Record evidence; no installation, bridge restart or commit.
