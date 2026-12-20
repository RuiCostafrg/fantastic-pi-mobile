"""Runs the real PowerEvidence from scripts/power_observer.py against the proven Lean model.

Each case writes a trace file, reads it, begins measuring, then appends rows and reads them, either one read per
row or all in one read. The first error the script raises must be the model's verdict for those rows.
"""
import itertools
import subprocess
import sys
import tempfile
from pathlib import Path

root = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(root / 'scripts'))
from power_observer import ObservationUnavailable, PowerEvidence  # noqa: E402

START = 1000  # Boot-clock milliseconds of the row read before measuring begins.
STEPS = [(gap, asleep, held) for gap in (500, 7500, 8000, 9000) for asleep in (True, False) for held in (True, False)]
VERDICT = {'gap': 'Gap in device power samples', 'awake': 'Screen woke during measurement',
           'unlocked': 'Termux wake lock missing during measurement', 'ok': None}


def line(ms, asleep, held):
    return f"{ms / 1000}\t{'Asleep' if asleep else 'Awake'}\t{1 if held else 0}\n"


def observe(trace, rows, per_row):
    now = [START / 1000]
    trace.write_text(line(START, True, True))
    evidence = PowerEvidence(trace, clock=lambda: now[0])
    evidence.read()
    evidence.begin()
    batches = [[row] for row in rows] if per_row else [rows]
    try:
        for batch in batches:
            with trace.open('a') as out:
                out.writelines(line(*row) for row in batch)
            if batch:
                now[0] = batch[-1][0] / 1000 + 1
            evidence.read()
    except (ObservationUnavailable, AssertionError) as error:
        return str(error)
    return None


cases = []
for count in range(4):
    for steps in itertools.product(STEPS, repeat=count):
        rows, time = [], START
        for gap, asleep, held in steps:
            time += gap
            rows.append((time, asleep, held))
        cases.append(rows)

model = root / 'proofs' / '.lake' / 'build' / 'bin' / 'power-evidence'
lines = [' '.join([str(START)] + [f'{t}:{int(a)}:{int(h)}' for t, a, h in rows]) for rows in cases]
verdicts = subprocess.run([model], input='\n'.join(lines), capture_output=True, text=True, check=True).stdout.split()
assert len(verdicts) == len(cases), (len(verdicts), len(cases))

reads = 0
with tempfile.TemporaryDirectory() as folder:
    trace = Path(folder) / 'power.tsv'
    for rows, verdict in zip(cases, verdicts):
        expected = VERDICT[verdict.rsplit('.', 1)[1]]
        for per_row in (True, False):
            assert observe(trace, rows, per_row) == expected, (rows, per_row, verdict)
            reads += 1
print(f'PowerEvidence matched the proven model on {len(cases)} traces, read per row and in one batch')
