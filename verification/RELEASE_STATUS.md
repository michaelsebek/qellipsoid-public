# Public release 0.1.1 - 7 December 2026

## Accepted native implementation

Candidate **0.1.1-rc.2** was tested in a clean PUBLIC MATLAB session on
7 December 2026. Runtime: **MATLAB 24.2.0.2773142 (R2024b) Update 2,
PCWIN64**. Selected stability dependency: **qstab 0.20.0-rc.2**.

| Separate run | Result | Export |
|---|---|---|
| Public regression, starting 10:12:54 local | 44 passed, 0 failed, 0 skipped; focused feedback checks and plots passed | EXPORTED_SAVED_RESULTS |
| Complete article, 10:13:03-10:13:10 local | E01-E10 passed, 76 scalar checks; ten CSV and five PNG/PDF pairs | EXPORTED_SAVED_PAPER_RESULTS |

Both 70-file runtime manifests match the exact delivered candidate. The
article's selected core matches all 42 core files; its 109 dependency records
are identical before and after the run. The eight documentation scripts
P01-P08 are outside those runtime manifests and are not claimed as executed
by these two runs. Earlier auxiliary documented-example checks remain separate.

The two original ZIPs, candidate identity and detailed audits are in
[native_20261207](native_20261207/README.md). Their MAT files match export
receipts; tagged JSON and CSV match the saved arrays. Saved numerical
results, test outcomes and original source/version fields were not modified.

## Promotion to final 0.1.1

Final packaging changes `qellipsoid.about` version/validation metadata,
version comments in the two Contents indexes, public documentation,
citation/release metadata and current packaging records. All other 75
MATLAB files are byte identical to the accepted candidate. No numerical
function, test body or exporter changes. The exact comparison is recorded
in RELEASE_COMPARISON.json.

The public guide now contains only public executable runner/export examples
and portable installation paths. Its complete help reference is regenerated
from the final MATLAB sources. Documentation and archive checks are packaging
checks, not a new native numerical run under the final version label.

## Scope and history

General stability intervals are numerical bounds, not outward-rounded proof
intervals. Analytic named-template certificates, conditional field results,
sampled curves and physical witnesses retain their separate meanings.
The E04 saved tetrahedron figure has a minor central-label overlap; geometry
and data are correct, and the original evidence is retained without rerendering.

Earlier dated verification files, historical baselines and auxiliary Octave
records retain the versions they actually tested. This file and
RELEASE_CHECKS.json describe the current distribution. GitHub/Zenodo publication
and DOI assignment are separate from this local release preparation.
