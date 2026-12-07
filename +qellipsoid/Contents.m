% qellipsoid - qstab Ellipsoids public namespace, version 0.1.1.
%
% Families and value geometry
%   family              - Build a correlated coefficient ellipsoid.
%   valueellipsoid      - Evaluate a four-dimensional value ellipsoid.
%   contact             - Minimum parameter budget for a reachable zero.
%   member              - Build a polynomial from parameter coordinates.
%   sample              - Reproducible parameter-ball or sphere samples.
%
% Observation and reconstruction
%   design              - Canonical finite observation design.
%   observe             - Full value-shape matrices of a coefficient family.
%   recover             - Reconstruct the imaginary-boundary shape field.
%   shape               - Evaluate a reconstructed shape field.
%   noisebounds         - Conditional propagation of observation uncertainty.
%
% Robustness and references
%   stabilityradius     - Numerical bounds on the first-contact budget.
%   robuststable        - Operating-budget decision: 1, 0, or NaN.
%   articlecertificate  - Analytic certificates for named canonical models.
%   example             - Canonical feedback and unit-ball data.
%   about               - Version, dependencies, scope and validation record.
%
% Coefficients ascend in powers of s. Components are ordered [real;i;j;k].
% Geometry/reconstruction use ordinary MATLAB data. Stability requires qstab.
% See docs/QUICKSTART.md and docs/API.md before using the reported bounds.
