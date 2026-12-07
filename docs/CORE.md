# Coefficient families, value ellipsoids and contacts

This document describes the public numerical representation used by
`qellipsoid.family`, `member`, `sample`, `valueellipsoid` and `contact`.
The geometry functions use base MATLAB arrays. Public `qstab` is optional
for conversion of additional coefficient types; it is required by the
stability analysis described in [STABILITY.md](STABILITY.md).

## Polynomial input and order

A scalar polynomial has ascending coefficients:

```matlab
P0 = [2 3 1];                 % 2 + 3*s + s^2
```

Real and complex numeric vectors represent the real and complex subalgebras
of the quaternions. A scalar `1-by-1-by-N` coefficient tensor is also
accepted. Use an ordinary scalar structure for all four components:

```matlab
P0 = struct('a',[2 3 1], ...
            'b',[0 0 0], ...
            'c',[0 0 0], ...
            'd',[0 0 0]);
```

The fields `a,b,c,d` contain equal-size, finite, real numeric coefficient
vectors or tensors. A coefficient cell vector is accepted when every cell
contains one scalar quaternion in a supported representation. Inputs such
as a MathWorks `quaternion` array are passed to **public**
`qstab.polycomponents` when that function is available. The package does
not import private quaternion or polynomial classes.

A raw `4-by-N` numeric matrix is **not** interpreted as components. In
particular, a numeric `4-by-1` vector is a real polynomial with four
coefficients. Put component rows in `a,b,c,d` explicitly.

Internally, `C` is `4-by-(grade+1)`, with component rows in the order
`real,i,j,k`. MATLAB `C(:)` stacks all four components of coefficient zero,
then all four components of coefficient one, and so on. Every factor row
and shape index uses this same order. Four uncertainty parameters always
remain four ordinary real coordinates; they are never automatically cast
to one quaternion.

## Three ways to define the same geometry

### Shared real generators and a metric

```matlab
F = qellipsoid.family(P0,{G1,G2}, ...
    'Weight',[2 .3;.3 1], ...
    'Radius',0.5, ...
    'ParameterNames',{'calibration','coupling'});
```

This defines

\[
P(\theta)=P_0+\sum_{j=1}^{d}\theta_jG_j,
\qquad \theta\in\mathbb R^d,
\qquad \theta^T W\theta\le r^2.
\]

Each parameter is shared by every nonzero coefficient and quaternion
component in its generator. The constraint is one joint ellipsoid.
`Weight` must be a finite, exactly symmetric, real positive definite
`d-by-d` matrix. Its default is the identity. Dependent or zero generator
columns are allowed, so the resulting coefficient shape may be singular
even though the parameter metric is positive definite. An empty generator
cell vector `{}` defines a singleton family.

With `W=R'*R` from an upper Cholesky factor, the implementation stores

\[
H=[\operatorname{vec}(G_1),\ldots,\operatorname{vec}(G_d)],
\quad B=HR^{-1},\quad \xi=R\theta,
\quad \theta=R^{-1}\xi.
\]

The implementation uses triangular solves and does not form an explicit
inverse of `W`.

### Supplied coefficient factor

```matlab
F = qellipsoid.family(P0,'Factor',B,'Radius',0.5);
```

Here `B` is a finite real matrix with four rows for each ascending
coefficient, and

\[
\operatorname{vec}(P-P_0)=B\xi,\qquad\|\xi\|_2\le r.
\]

The supplied columns retain their coordinate meaning. The stored metric
and coordinate map are identities. These are *supplied factor coordinates*;
calling them physical plant parameters requires the modeler to have
supplied that interpretation. `Weight` is not accepted with this route.

### Supplied coefficient shape

```matlab
Sigma = B*B.';
F = qellipsoid.family(P0,'Shape',Sigma,'Radius',0.5, ...
    'RepairPSD',true);
```

`Shape` means the **unit-budget** coefficient matrix `Sigma=B*B.'`.
It is a finite real symmetric positive semidefinite matrix, including a
singular one. The implementation synthesizes a factor by eigendecomposition.
The factor coordinates are synthetic and do not identify the original
physical parameterization. `F.parameterMap` is empty and
`F.hasPhysicalParameters` is false for this route.

`RepairPSD` defaults to **false**. In the default mode, asymmetry or any
negative computed eigenvalue is rejected, including tiny negative values.
This makes changes to the supplied model explicit. A floating-point product
such as `B*B.'` can have a tiny negative computed eigenvalue even when its
intended shape is singular and positive semidefinite. Explicit
`'RepairPSD',true` permits symmetrization and clipping only when the
symmetry defect and the magnitude of each negative eigenvalue are at most
`Tolerance*norm(Sigma,'fro')`. The constructor still
rejects a materially indefinite shape. It records the request, whether a
correction was applied, the factorization/repair residual norm, symmetry error and most
negative eigenvalue in `F.shapeRepair`.

When a factor is already available, the `Factor` route preserves it
directly and avoids synthesizing coordinates from a shape.

## Radius, degrees and retained definition

`Radius` is a finite nonnegative operating budget and defaults to `1`.
For all three routes, the unit-budget coefficient shape is `B*B.'`; the
operating shape is `r^2*(B*B.')`. Supplying `Shape=r^2*Sigma` and also
`Radius=r` would scale the uncertainty twice. A shape is a geometric
description; no probability distribution or covariance interpretation is
assumed.

`Grade` defaults to the largest supplied coefficient/factor grade and may
only add trailing zero coefficients. It never truncates supplied data.
Three separate fields are retained:

| Field | Meaning |
|---|---|
| `F.grade` | Declared array grade, including trailing zeros |
| `F.degree` | Actual nonzero nominal degree; `-Inf` for the zero polynomial |
| `F.uncertaintyDegree` | Last power with a nonzero factor block |

A zero factor has `uncertaintyDegree=0` and
`F.isZeroUncertainty=true`. The constructor does not test stability and can
represent zero or constant nominal polynomials. The stability-radius
solver has additional assumptions, including a strictly stable
nonconstant nominal polynomial and uncertainty degree no greater than the
nominal degree. Only the continuous-time variable `'s'` is supported.

The family schema is `qellipsoid.family.1`. Its main numerical fields are
`center`, `factor`, `generator`, `weight`, `parameterMap` and
`parameterMetricFactor`. It also retains `parameterDimension`, numerical
`rank`, parameter names and source provenance. A complete canonical source
definition is stored in `F.definition`.

Public functions check the supplied structure against its retained
definition and derive the working fields again. Editing only `F.factor`,
`F.center`, the operating radius, or associated metadata is not a supported
way to modify a family. Construct a new family with the required data.

## Forming one member

```matlab
[P,I] = qellipsoid.member(F,x);
[P,I] = qellipsoid.member(F,xi,'Coordinates','whitened');
[P,I] = qellipsoid.member(F,theta,'Coordinates','original');
```

`x` is one finite real vector of length `F.parameterDimension`. The default
`Coordinates='auto'` uses original generator coordinates or supplied
factor coordinates; for a Shape family it uses synthetic whitened
coordinates. `Coordinates='original'` is unavailable for a Shape family.

The result `P` is an ordinary `a,b,c,d` coefficient structure. `I` includes
the component matrix, whitened parameters, original parameters when
available, coordinate meaning, computed budget cost and membership flag.
Original-coordinate input is formed directly with `H*theta`.
`I.parameterConsistencyResidual` reports disagreement with the equivalent
whitened representation.

The default member check uses `Tolerance=1e-10`. A zero-radius family admits
only zero parameter coordinates. A parameter norm outside floating-point
range does not pass the membership check. To inspect the associated
homothetic law outside the operating budget, set `'AllowOutside',true`;
the result then reports `I.admissible=false`. This option does not change
the stored radius.

## Reproducible parameter sampling

```matlab
[P,I] = qellipsoid.sample(F,100,'Seed',17);
[Pboundary,Ib] = qellipsoid.sample(F,100,'Seed',17,'Boundary',true);
```

`P` is a cell row of coefficient structures. The default count is `20`,
the default seed is `0`, and the default samples are uniform in the
`d`-dimensional whitened parameter ball. `Boundary=true` samples its sphere.
The caller's RNG state is restored on successful return and on error.
The routine returns nominal members for zero radius or zero parameter
dimension and accepts a zero sample count.

`I.whitenedParameters` and `I.originalParameters` hold parameter columns;
the latter is empty when no original parameterization exists.
`I.coefficientComponents` holds the corresponding `4-by-(grade+1)-by-count`
array. With redundant generators, this parameter-space distribution does
not become a uniform-volume distribution on the coefficient ellipsoid.
Sampling supplies examples and never proves robust stability.

## A value ellipsoid at one boundary point

```matlab
[E,I] = qellipsoid.valueellipsoid(F,omega,u);
```

`omega` is finite and nonnegative. `u` is a real unit three-vector or a
pure quaternion represented by a real four-vector with zero scalar part.
The sign of `u` is preserved. Evaluation uses the right-evaluation
convention

\[
P_r(\omega u)=\sum_k q_k(\omega u)^k.
\]

For the real right-evaluation map `E_lambda`, the returned fields are

| Field | Meaning |
|---|---|
| `E.centerComponents` | `vec(P0_r(omega*u))`, a real four-vector |
| `E.factor` | `E_lambda*B` |
| `E.unitShape` | `E.factor*E.factor.'`, for budget one |
| `E.shape` | `(F.radius*E.factor)*(F.radius*E.factor).'` |
| `E.frequency`, `E.direction` | The requested boundary point |

The full four-dimensional shape and its possible singularity are retained.
Different polarizations at the same frequency generally give different
ellipsoids. A norm polynomial alone is not a replacement for this field.

Use `'Normalized',true` to multiply both the nominal value and generator
by

\[
(1+\omega^2)^{-N/2},\qquad
N=\max(F.\mathrm{degree},F.\mathrm{uncertaintyDegree},0).
\]

This is the default `NormalizationDegree`; trailing zero `Grade` padding
does not increase it. An explicit normalization degree must cover every
active nominal and uncertain coefficient. Shape matrices receive the
square of the common normalization. If every monomial underflows with an
excessively large explicit degree, the function raises an error instead
of returning a spurious zero ellipsoid. Unnormalized overflow likewise
raises an error with a normalization/rescaling instruction.

`valueellipsoid` accepts finite frequencies. The separate radius solver
handles the infinite-frequency endpoint as a leading-coefficient event.

## Minimum contact at a specified point

```matlab
[rho,I] = qellipsoid.contact(F,omega,u,'Normalized',true);
```

This solves

\[
\rho(\omega,u)=\min_{\xi}\{\|\xi\|_2:
 E_\lambda B\xi=-\operatorname{vec}(P_{0,r}(\lambda))\}.
\]

The result is an **absolute** unit-shape budget. It does not divide by or
multiply `F.radius`. Common positive normalization of both sides leaves
the mathematical minimum unchanged. Options are `Tolerance=1e-10`,
`Normalized=false`, and the same normalization-degree rule as above.

The SVD calculation explicitly tests whether the right side is in the
numerical range of the evaluation map. An unreachable right side returns
`rho=Inf`, empty parameters and no witness. The routine never assigns the
finite pseudoinverse norm without a range test. Discarded positive singular
values set `I.rankUncertain`; this distinguishes uncertain numerical rank
from an exact structural claim.

The diagnostic contract includes:

- `reachable`, `status`, `rank`, `rankTolerance`, `rankUncertain` and
  `singularValues`;
- `rangeResidual`, `residual`, `relativeResidual`, `cost` and `squaredCost`;
- `frequency`, `direction`, `normalized`, `normalizationDegree` and
  `centerComponents`;
- `whitenedParameters`, `originalParameters`, `parameterMeaning`,
  `coefficientComponents`, `polynomial` and `witness`;
- `witnessResidual`, `parameterConsistencyResidual`, `originalBudgetCost`
  and `admissibleAtOperatingRadius`;
- `limitingEvent='finiteBoundaryContact'`, `isCertificate=false` and
  a numerical `assurance` description.

For an original parameterization, the coefficient witness is reconstructed
with `H*theta`, and its right value is evaluated again. The original metric
cost and discrepancy from `B*xi` are reported. The operating-membership
flag checks both the whitened and original metric costs when available.
For Shape input, original
parameters and their budget cost are unavailable. A reachable witness can
lie outside the operating radius; the operating-membership flag reports
that separately.

All range, rank and residual decisions are floating-point diagnostics.
Inspect the residuals and rank information when the evaluation map is
ill conditioned. Overflow of the right-side norm or singular values is
rejected explicitly; the range test never treats `Inf <= Inf` as evidence
of a contact. A finite contact at one point does not supply a global lower
bound, and failure to find a contact at selected points does not prove an
infinite stability radius.
