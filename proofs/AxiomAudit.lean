import Lean.Elab.Command
import PowerEvidence

/-! Fails the build if any theorem or definition of this package rests on an axiom outside Lean's
three standard ones. That rules out `sorry`, `native_decide` and hand-written axioms. -/

open Lean Elab Command in
run_cmd liftCoreM do
  let header := (← getEnv).header
  for module in [`PowerEvidence] do
    let some index := header.moduleNames.idxOf? module | throwError "{module} is not imported"
    for name in header.moduleData[index]!.constNames do
      for ax in ← collectAxioms name do
        unless [``propext, ``Classical.choice, ``Quot.sound].contains ax do
          throwError "{name} depends on the axiom {ax}"
