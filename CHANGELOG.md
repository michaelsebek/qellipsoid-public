# Changelog

## 0.1.1 funding/documentation correction - 2026-12-07

Correction identifier: ROBOPROX-20261207.1. Software version remains 0.1.1.

- Add the exact ROBOPROX funding acknowledgement supplied by the author.
- Update README, CFF abstract, Zenodo metadata, publication text and manual.
- Provide a standalone ACKNOWLEDGMENTS.txt and a distinct corrected archive.
- Preserve every MATLAB source and original native verification file.
- Retain the original release tag and published assets as historical evidence.

## 0.1.1 - prepared 2026-12-07

- Promote the accepted 0.1.1-rc.2 numerical implementation to final release.
- Record the actual native MATLAB R2024b Update 2 / PCWIN64 PUBLIC runs:
  44 regression cases without failures or skips, and separate E01-E10 with
  76 scalar checks, plots and complete exports.
- Include the unchanged native result archives, their integrity audits and
  the exact source comparison against the tested candidate.
- Synchronize version, citation and Zenodo metadata, current validation,
  installation notes and rebuilt offline manuals.
- Make the public manual's copyable export examples exclusively public;
  use portable installation paths in the main English guide.
- Correct release-note duplication and ignore default article result files.

No numerical function, test body or exporter changes in this promotion.
The native experiments retain version 0.1.1-rc.2; final metadata packaging
does not relabel them or claim another native computation.

## 0.1.1-rc.2 - 2026-12-07

- Expanded MATLAB help, complete script invocation examples and output
  contracts; rebuilt the source-generated reference and improved typography.
- Added reproducible documentation build tools and help/source hashes.
- Preserved numerical executable code. This candidate subsequently passed
  its complete native PUBLIC acceptance on 7 December 2026.

## 0.1.1-rc.1 - 2026-12-06

- Added the complete E01-E10 article catalogue, standard help and HTML/PDF
  manual, and documentation path integration.
- Retained the existing numerical algorithms; native candidate acceptance
  was pending at preparation time.

## 0.1.0 — prepared 2026-12-05

First public release package based on the completed native rc.2 acceptance.

- Record the actual MATLAB R2024b Update 2 / PCWIN64 run with public qstab
  0.20.0-rc.2: 44 passed, 0 failed, 0 skipped; article checks, plots and full
  result export passed.
- Preserve the original native result archive and its numerical provenance.
- Retain all mathematical functions, existing runners, exporter and existing
  tests unchanged. The only modified existing MATLAB source is `about.m`,
  whose version and validation metadata now describe this release.
- Add MATLAB help indexes and a base-MATLAB geometry example illustrating
  coupled real parameters, singular value images, contact reachability,
  operating budgets and reproducible samples.
- Add a public quick start, example guide, current validation record and
  source comparison against the native baseline.
- Prepare citation and Zenodo metadata, release notes and publication steps
  for the independent add-on; actual identifiers are supplied at publication.
- Keep the historical Octave fixtures needed by focused export tests.

The native run remains identified as 0.1.0-rc.2. The added example is checked
separately in an auxiliary environment. No new native numerical execution or
online publication is asserted by this packaging step.

## 0.1.0-rc.2 — 2026-12-05

Repair of report export following the user's successful native 44/44 main tests.

- Replace direct `jsonencode(R)` with an explicit representation of complex,
  nonfinite, typed and small floating-point values; preserve all numeric values
  in the saved reference report on a JSON round trip.
- Add `export_qellipsoid_results` to finish an existing MAT checkpoint without
  repeating tests, stability searches, or article calculations.
- Keep MAT bytes, original package/runtime and source hashes unchanged during
  recovery; put current exporter identity in a separate sidecar.
- Preserve a diagnostic ZIP if JSON fails, report missing saved plot assets,
  and exclude stale/unrelated files from rebuilt archives.
- Add 13 focused JSON checks and 9 export/recovery checks.
- Record native rc.1 test evidence separately from auxiliary exporter checks.
- Regenerate the historical auxiliary JSON from its unchanged MAT. The old
  Octave JSON had lost imaginary components and some tiny nonzero residuals.

No mathematical function, main numerical test, public qstab source, or article
calculation changed in this patch. Native corrected-export acceptance was
pending when rc.2 was prepared and was subsequently completed successfully
on 5 December 2026; see the 0.1.0 entry and current validation record.

## 0.1.0-rc.1 — 2026-12-04

First public implementation candidate of the separate qstab Ellipsoids add-on.

- Correlated coefficient families from physical generators, real factors, or
  PSD shapes; SPD weights, singular shapes, actual degree and declared grade.
- Right-evaluation value ellipsoids, range-checked minimum-norm contacts,
  physical member extraction, deterministic sampling with RNG restoration.
- Canonical finite designs, full-matrix observations, reconstruction, linear
  consistency and rank diagnostics, optional checked PSD lifts, endpoints.
- Normalized observation-error bounds and conditional radius propagation.
- Numerical full-sphere robustness search, sufficient global lower bounds,
  isotropic subdivision, first-order structural cases, degree loss, witnesses.
- Explicit canonical feedback and unit-ball analytic certificates with bounded
  integer rational enclosure checks.
- Literal manuscript observation data, independent analytic test oracles,
  public regression suite, reproducible article runner and portable reports.
- Public component data interface; no private qstab or personal-class calls.

Native MATLAB acceptance was pending when rc.1 was prepared. Its later
44/44 native main-test result exposed the complex-JSON export defect fixed
in rc.2. These historical candidate notes do not imply a public repository
release or an assigned DOI.
