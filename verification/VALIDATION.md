# Current candidate: 0.1.1-rc.1

The complete article launcher, expanded help and manual additions require their own native MATLAB acceptance. The following preserved 0.1.0 record is historical. No later native execution is implied. See [RC4_VERIFICATION.md](RC4_VERIFICATION.md) and [RC4_REVIEW.json](RC4_REVIEW.json) for the current source and auxiliary checks. Other historical files retain the release identities recorded in their own contents.

# Validation record — qstab Ellipsoids 0.1.0

Prepared **5 December 2026**. This distribution retains the numerical
implementation accepted as 0.1.0-rc.2 and adds release documentation, metadata,
MATLAB help indexes and a base-MATLAB geometry example.

## Native acceptance baseline

The author's complete fresh **0.1.0-rc.2** run used **MATLAB
24.2.0.2773142 (R2024b) Update 2**, **PCWIN64**, and public qstab
**0.20.0-rc.2**, with no personal quaternion/polynomial classes visible.
It passed **44 main tests, 0 failed, 0 skipped**, including native MathWorks
quaternion input, and completed the configured article checks, plots and
seven-file results ZIP.

The original archive remains unchanged under `native/`. See
[NATIVE_MATLAB.md](NATIVE_MATLAB.md) for exact evidence, numerical values,
checksums and distinctions between numerical and export status. The structured
file review is [native/acceptance_audit.json](native/acceptance_audit.json).

## What changed for 0.1.0

| Source category | Comparison with the native rc.2 distribution |
| --- | --- |
| Existing MATLAB files | 52 |
| Existing files byte-identical | 51 |
| Modified existing file | `+qellipsoid/about.m`: version/dependency/validation metadata only |
| Added help files | `Contents.m`, `+qellipsoid/Contents.m` |
| Added executable example | `examples/example_qellipsoid_geometry.m` |
| Removed MATLAB files | none |
| MATLAB files in 0.1.0 | 55 |

All mathematical functions, private implementation helpers, existing examples,
runners, codec/exporter and existing tests retain their exact rc.2 bytes.
The detailed per-file comparison and hashes are in
[RELEASE_COMPARISON.json](RELEASE_COMPARISON.json).

The recorded native run remains identified as **rc.2**. No exact native
execution of the 0.1.0 metadata/help/example additions is asserted. Because
these changes do not alter the accepted numerical implementation, a repeat
of the 44-case mathematical run is not required merely to refresh its label.
The documented full runner remains available for a new environment.

## Added example and release checks

The [new geometry example check](geometry_example_octave.json) was executed
with **GNU Octave 10.3.0**, with public
qstab absent. Independent component expectations, the weighted member budget,
reachable/unreachable contacts, sample budgets, operating-shape scaling and
RNG restoration passed. Its observed contact at zero had budget approximately
one; its image at 0.7*i could not reach zero. These illustrate local value
geometry and do not claim a global stability result.

[RELEASE_CHECKS.json](RELEASE_CHECKS.json) records the packaging and metadata
checks: source continuity, retained native/auxiliary evidence, local document
links, metadata consistency and the source files included by the manifest.
No new production stability search or article calculation was needed for this
release assembly.

## Historical auxiliary checks

The following checks remain explicitly auxiliary:

| Check | Recorded evidence |
| --- | --- |
| Focused JSON codec suite | 13 passed in GNU Octave 10.3.0 |
| Focused saved-report export suite | 9 passed in GNU Octave 10.3.0 |
| Earlier full fresh rc.2 workflow | 43 passed, 0 failed, 1 skipped; article/plots/export completed in GNU Octave |
| Detailed reconstruction suite | Historical auxiliary report in `octave/` |

The omitted optional class in the auxiliary main suite is available in the
successful native run, which passed all 44 cases. These counts describe
separate executions and are not added into a fictitious larger native suite.

Historical narratives:

- [HISTORY_RC1.md](HISTORY_RC1.md): original implementation checks.
- [HISTORY_RC2_EXPORT.md](HISTORY_RC2_EXPORT.md): export-fix preparation.
- [NATIVE_TESTS_2026_12_05.txt](NATIVE_TESTS_2026_12_05.txt): earlier rc.1
  console evidence, before successful corrected export.
- [CLEAN_INSTALL.md](CLEAN_INSTALL.md): earlier auxiliary clean installation.

The historical MAT fixture in `octave/`, its plots and related files are
preserved because the focused codec/export tests use them. They are reference
data, not cached results consumed by `run_qellipsoid_public`.

## Assurance limits

The verified public scope is scalar continuous-time quaternion polynomial
families with the stated degree assumptions. General numerical bounds and
witnesses use floating arithmetic; they are not outward-rounded proofs.
Canonical analytic template certificates remain separately identified.
Boundary-field reconstruction does not identify a unique coefficient family,
and noisy propagation retains its externally supplied global assumptions.

The package prepares publication metadata without assigning a DOI, creating
a repository or publishing an online release.
