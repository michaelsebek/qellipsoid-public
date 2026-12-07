# Validation record — qstab Ellipsoids 0.1.0-rc.2

Date: **5 December 2026**. This patch repairs saved-report serialization and
recovery. Mathematical functions and the original numerical test suite are
unchanged.

## 1. Native evidence supplied by the user

The user's pasted MATLAB transcript establishes:

- qellipsoid **0.1.0-rc.1**, public qstab **0.20.0-rc.2**.
- Public environment with no personal qpol/mquaternion classes visible.
- **44 passed, 0 failed, 0 skipped**, including native MathWorks quaternion input.
- A later failure at the direct JSON encoding of the report.

The numerical test function printed NATIVE_MATLAB_PUBLIC_OK before the enclosing
runner's article/export stage completed. Therefore the transcript proves the
main tests passed; it does not prove a successful complete report export or
establish the saved article status. No MATLAB release or hardware was supplied.

The original runner saves its MAT checkpoint before the failing JSON statement.
Recovery can use that file without rerunning numerical work. A concise evidence
record is [NATIVE_TESTS_2026_12_05.txt](NATIVE_TESTS_2026_12_05.txt).

## 2. Root cause and correction

The report contains complex diagnostic values in the qstab boundary/witness
report. MATLAB jsonencode does not accept complex arrays. The old auxiliary
Octave JSON silently lost three imaginary components; a focused round-trip
test also found small nonzero residuals converted to zero by the old formatter.
The MAT preserved the original values.

The new codec uses explicit real/imaginary component payloads, dimensions,
numeric classes, finite decimal strings, NaN/+Inf/-Inf tokens and exact integer
hexadecimal payloads. Cells and nonscalar struct arrays are tagged. See
[JSON_FORMAT.md](../docs/JSON_FORMAT.md) for precise conventions, including the
ordinary-JSON orientation limitation for untagged integer-valued double vectors.

The common saved-report exporter:

- Preserves original MAT bytes and numerical provenance.
- Writes exporter/runtime identity separately in an export sidecar.
- Restores CSV directly from saved arrays and copies existing PNG/PDF assets.
- Does not call the numerical tests, article runner, or stability solver.
- Keeps export completeness separate from the saved numerical success status.
- Creates a fresh ZIP with explicit entries; stale and unrelated files are excluded.
- Records missing assets or JSON errors and preserves a diagnostic archive.

## 3. Focused auxiliary execution

Executed with **GNU Octave 10.3.0**:

| Group | Result |
|---|---:|
| JSON representation and round-trip checks | 13 passed, 0 failed |
| Saved-report recovery and archive checks | 9 passed, 0 failed |

The actual saved rc.1 MAT report was encoded, decoded, and compared. All numeric
values passed exact isequaln comparisons without relaxed tolerances; all three
complex leaves and 15 arrays containing nonfinite values were preserved.
The transformed JSON tree was also checked to contain only real finite numeric
leaves. Tiny residuals and subnormal values have dedicated regressions.

The archive checks cover separate-output and in-place recovery, exact MAT-byte
preservation, trailing directory separators, stale ZIP entries, unrelated files,
failed numerical records, JSON output failure, missing saved plots, invalid MAT
schema, and preservation of RNG/path/current directory.

Reports:

- [export_tests.json](export/export_tests.json)
- [export_tests.mat](export/export_tests.mat)
- [patch_validation.json](export/patch_validation.json)

These are **auxiliary exporter checks**. They do not constitute a native
MATLAB execution of the corrected exporter.

## 4. Source and historical-data preservation

Of the original 47 MATLAB source files, **45 remain byte-identical**.
The changed originals are the main runner's export section and package metadata.
Five new files implement the exporter, codec/decoder, and focused tests.
All mathematical functions and the original main numerical suite are unchanged.

The historical reference MAT remains byte-identical with SHA-256:

ca57637374a1c3d880ec376ec968a9950cb80d1167a55b2d3f41fb44a1cd9790

Its JSON/TXT were regenerated using the new exporter. The numerical source
version, runtime, old sourceManifest and results remain those of rc.1.
The export sidecar identifies rc.2 separately. No historical numerical result
was recomputed or relabelled as a new MATLAB run.

The original auxiliary validation narrative remains in
[HISTORY_RC1.md](HISTORY_RC1.md).

## 5. Remaining native export acceptance

After replacing the distribution and restarting PUBLIC MATLAB, call
export_qellipsoid_results on the existing qellipsoid_report.mat in the results
directory. The complete copy-paste command is in CTI_ME.txt and README.md.

Read both E.ok (export complete) and E.numericalRunOK (saved numerical status).
The resulting ZIP permits review of the original native article results.
A new 44-case mathematical run is not required to recover this failed export.

## Clean-install distribution check

The full corrected package was also tested from a fresh extraction with a new
complete auxiliary run, including article plots and successful ZIP creation.
See [CLEAN_INSTALL.md](CLEAN_INSTALL.md). The user-facing CTI_ME.txt now starts
with clean installation and a fresh run; it does not depend on old user reports.
