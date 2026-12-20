# Power evidence model

Once a power measurement begins, `PowerEvidence.read` in `scripts/power_observer.py` checks each new row of the
trace against the row before it, in order. A gap of 8 seconds or more stops it with a gap. Otherwise the screen
must be asleep, and then the Termux wake lock must be held.

`PowerEvidence.lean` models that loop over boot-clock milliseconds and proves, for any rows:

- The loop accepts exactly when every row, against the row before it, is less than 8 s later, asleep and holding
  the lock (`strictCheck_ok_iff`).
- Checking the rows in two batches gives the same verdict as checking them at once (`strictCheck_append`). So how
  often the observer reads the trace never changes the outcome.
- A failing row stops the loop with its own reason (`strictCheck_first_failure`).

Python has no proof backend, so this is a model, not a proof of the script. `replay.py` ties the two together. It
drives the real `PowerEvidence` with a trace file and a fake clock on 4,369 traces, reading once per row and once
for all rows, and checks that the first error it raises is the model's verdict.

Outside the model: parsing the trace, the age and truncation checks, the sampler on the phone, and the file system.

## Run it

On Linux x64 or arm64 with Node 24.20 or later, npm, curl and Python 3:

```sh
bash proofs/prove.sh
```

The script installs the pinned pdd-kit and Lean, builds the model and its axiom audit, and runs the replay. The `pdd`
CI job runs the same script. `AxiomAudit.lean` fails the build if a proof uses `sorry`, `native_decide` or an axiom of
its own.
