# qstab Ellipsoids 0.1.1

Public MATLAB package for correlated ellipsoidal uncertainty in scalar
continuous-time quaternion polynomial families. Namespace: `qellipsoid`.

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

## Install

Download the installable ZIP, extract `qellipsoid_public`, install public
qstab separately and run `qellipsoid_setup`. Open the manual with
`qellipsoid_doc` or `qellipsoid_doc('pdf')`.

General numerical bounds are not outward-rounded proof intervals. Inspect
the report status and assumptions. MIT license.
