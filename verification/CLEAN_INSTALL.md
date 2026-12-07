# Fresh installation check — 5 December 2026

The complete corrected 0.1.0-rc.2 ZIP was extracted into a new directory.
There was no qellipsoid_test_results directory or results ZIP before the run.
The standard run_qellipsoid_public with Plots=true performed new tests and
article calculations, saved a new MAT, and invoked the corrected exporter.

## Observed result

- Runtime: auxiliary GNU Octave 10.3.0 with public qstab 0.20.0.
- Main suite: **43 passed, 0 failed, 1 skipped** (optional native MathWorks
  quaternion unavailable in Octave).
- Article checks passed and PNG/PDF plots were created.
- The complete runner and exporter both returned success.
- A new results ZIP contained exactly seven files: MAT, JSON, TXT, export
  sidecar, CSV, PNG and PDF. All archive entries matched the generated files.
- All **52** MATLAB source hashes matched the code in this distribution.
- This was a fresh numerical run, not recovery of a previously saved report.

Package setup intentionally adds its root to the current path. It is an
installation action, separate from the runner's computation and export.

The native MATLAB main tests already passed 44/44 in the user's earlier rc.1
console transcript. Native completion of the corrected export remains to be
confirmed by the new clean MATLAB run. No new native MATLAB result is claimed.

See [clean_install_check.json](clean_install_check.json) and
[clean_install_report.txt](clean_install_report.txt). Source code remains
byte-identical to corrected rc.2; only installation instructions and this
verification record were added or updated.
