# Main branch verification

Reviewed commit: `37eaf54f3daf55a98702e9f4938d8fc1c1772983`.

PowerEvidence.read in scripts/power_observer.py rejects ages below -2 seconds or at least 8 seconds, and gaps at least 8 seconds in strict mode. The Lean model covers integer millisecond thresholds, not float parsing, real device sampling, or filesystem semantics. Ten offline source tests passed (including gaps, missing wake-lock evidence, incomplete lines and sampler exit). No live Android device was used.

Reproduce the formal checks with Lean 4.35.0:

```sh
lean docs/verification/MainAudit.lean
```

This records selected properties and is not a proof of the complete repository. No production behavior was changed.
