# qstab Ellipsoids 0.1.1

Public MATLAB package for correlated ellipsoidal uncertainty in scalar
continuous-time quaternion polynomial families. Namespace: `qellipsoid`.

## Funding acknowledgement

This work was co-funded by the European Union under the project ROBOPROX (reg. no. CZ.02.01.01/00/22_008/0004590).

## Features

- Weighted shared real parameters, coefficient factors and singular PSD shapes.
- Four-dimensional value ellipsoids and range-sensitive boundary contacts.
- Physical member construction, reproducible samples and finite boundary reconstruction.
- Conditional observation-noise estimates and numerical Hurwitz robustness bounds.
- Separately labelled analytic certificates for canonical article models.
- Complete E01-E10 article catalogue, eight learning scripts and full
  MATLAB help with offline HTML/PDF manuals.

Geometry uses ordinary MATLAB data. Stability calculations require the
separate public qstab package. No private qpol/mquaternion classes are needed.

## Validation

The 0.1.1-rc.2 candidate passed native MATLAB R2024b Update 2 / Windows
validation with qstab 0.20.0-rc.2 on 7 December 2026:

- 44 regression cases passed, 0 failed, 0 skipped; focused article/plots/export passed.
- Separate E01-E10 run: 10 cases passed, 76 scalar checks, complete CSV,
  PNG/PDF and result export.

Final 0.1.1 updates release metadata and public documentation. Numerical
algorithms, test bodies and exporters are unchanged. Original reports and
source comparisons are included in `verification/`.

## Citation

Version 0.1.1 DOI: [10.5281/zenodo.24928124](https://doi.org/10.5281/zenodo.24928124).
All versions: [10.5281/zenodo.24928123](https://doi.org/10.5281/zenodo.24928123).
Cite the qstab dependency and mathematical manuscript separately.

## Install

Download the installable ZIP, extract `qellipsoid_public`, install public
qstab separately and run `qellipsoid_setup`. Open the manual with
`qellipsoid_doc` or `qellipsoid_doc('pdf')`.

General numerical bounds are not outward-rounded proof intervals. Inspect
the report status and assumptions. MIT license.


## Funding and documentation correction — 7 December 2026

The ROBOPROX funding acknowledgement was added to the README, citation and
archive metadata, and the HTML/PDF manual. Numerical MATLAB files and native
verification archives are unchanged. The software version remains 0.1.1.

Use the supplementary **qellipsoid_public_0_1_1_ROBOPROX.zip** for the complete
distribution with corrected funding documentation. Its manual is also supplied
as **qellipsoid_manual_ROBOPROX.pdf**. **ACKNOWLEDGMENTS.txt** records the exact
funding statement. The original release tag and original assets are retained
for provenance. The funding correction is identified as ROBOPROX-20261207.1.
