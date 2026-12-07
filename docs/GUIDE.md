---
title: "qellipsoid public"
subtitle: "User manual, worked examples and complete MATLAB reference"
author: "qBarmish project | Michael Sebek"
date: "Version 0.1.1 | 7 December 2026"
lang: en-US
---

# How to use this manual

This manual accompanies **qellipsoid public 0.1.1**. It is the complete user guide and callable reference for scalar continuous-time quaternion polynomial families with a joint ellipsoidal uncertainty budget. The package uses ordinary MATLAB arrays and structures. Its geometry and reconstruction routines do not require a personal quaternion class. Its stability analysis uses the public `qstab` interface.

Read the installation chapter first, then run the first complete example. The family chapter explains the model before the solver chapters explain a conclusion. The reference reproduces the complete MATLAB help of every supported public namespace function and administrative entrypoint. Helpers under `+qellipsoid/+internal` are implementation details and are not an additional promised API.

For the ten reproducible studies in the supplied ellipsoid article, use `run_qellipsoid_paper`. Each study has its own identifier, source mapping, numerical data and checks. The older `run_qellipsoid_article` remains a focused feedback-study runner used by the original acceptance workflow. The new macro does not claim that a numerical sample proves a theorem from the article.

The numerical implementation was accepted in native MATLAB R2024b Update 2 on Windows on 7 December 2026: the 0.1.1-rc.2 candidate passed all 44 regression cases and the separate E01-E10 article run passed 76 scalar checks, with plots and complete export. Final version 0.1.1 updates release metadata and public documentation. The original reports retain the exact candidate identity; their source comparison is recorded in the release status.

## Three useful routes

- **First use:** installation, the complete example, member construction, value ellipsoids and contacts.
- **Robustness analysis:** the model conventions, the stability chapter, report status and witness fields, then the analytic certificate templates.
- **Identification:** the observation design, boundary-field recovery, physical realizability and bounded observation noise.

The manual is available as this PDF, an offline HTML edition, and editable Markdown source. The function reference is generated from the same comments shown by `help`; it is not a separate invented interface.

## Find the operation you need

| Task | Start with |
|---|---|
| Build a correlated family | [Family model and coordinates](#coefficient-families-value-ellipsoids-and-contacts). |
| Construct or sample actual members | [First calculation](#a-complete-first-calculation) and the function reference for `member` / `sample`. |
| Find a contact at one boundary point | [Minimum contact](#minimum-contact-at-a-specified-point). |
| Interpret a radius or an undecided result | [Stability bounds](#stability-radius-and-the-meaning-of-its-bounds). |
| Reconstruct from observations | [Recovery and physical realizability](#reconstructing-the-quaternionic-value-ellipsoid-field). |
| Run one article example | [Article catalogue E01-E10](#article-reproduction-e01-e10). |
| Recover export without solving again | [Saved reports and export](#running-tests-preserving-results-and-recovering-export). |
| Look up exact call syntax | [Complete function reference](#function-reference). |


# Installation, documentation and the MATLAB path

Unzip the complete distribution so that `qellipsoid_setup.m` is directly inside `qellipsoid_public`. Install public `qstab` separately. For the following layout, place `qellipsoid_public` and `qstab_public` beside each other. Select `qellipsoid_public` as the MATLAB Current Folder, then use:

```matlab
qellRoot = pwd;
qstabRoot = fullfile(fileparts(qellRoot),'qstab_public');
assert(isfile(fullfile(qellRoot,'qellipsoid_setup.m')));
assert(isfile(fullfile(qstabRoot,'src','+qstab','isstable.m')));
addpath(fullfile(qstabRoot,'src'));
addpath(qellRoot);
installInfo = qellipsoid_setup;
qellipsoid_check_installation
versionInfo = qellipsoid.about;
assert(strcmp(versionInfo.version,'0.1.1'));
```

The setup connects this package for the current MATLAB session. It connects the public package without initializing private object classes, rewriting `startup.m`, or saving a global path. The current folder and the search path are distinct from the list of folders visible in MATLAB's file browser. A folder being visible on disk does not make every ordinary subfolder searchable.

For automatic connection, put the same short block with explicit installation paths in your existing startup configuration. If you also use a private object toolbox, put it in the **PUBLIC branch** of that configuration. Keep public and internal environment choices in their respective startup branches. A universal recursive `genpath` over the private quaternion tree is unnecessary and can select unrelated code.

For MATLAB namespace folders such as `+qellipsoid`, add their parent, not the namespace folder itself. The setup handles its examples, paper code and documentation. Ordinary subdirectories are not searched recursively merely because their parent is visible.

## Finding help

```matlab
help qellipsoid.family
help qellipsoid.stabilityradius
doc qellipsoid.recover
qellipsoid_doc                  % offline HTML manual
qellipsoid_doc('pdf')           % this PDF
files = qellipsoid_doc;         % returns paths; opens nothing
```

The package includes `info.xml` and `docs/helptoc.xml` for MATLAB custom-documentation discovery. The direct launcher remains available even when a particular MATLAB installation has not indexed custom documentation. The PDF, HTML and `.m` help work without an Internet connection.

## Diagnosing a selected installation

```matlab
which qellipsoid_setup -all
which qellipsoid.family -all
which qellipsoid.about -all
which qstab.isstable -all
qellipsoid_check_installation
```


# A complete first calculation

Consider the quaternion polynomial family

\[
 P(\theta,s)=(s+1)^2+\theta_1(i+s)+\theta_2,
 \qquad \theta\in\mathbb R^2,
 \qquad \theta^T W\theta\le r^2,
\]

with

\[
 W=\begin{bmatrix}2&1/4\\1/4&1\end{bmatrix},\qquad r=1/4.
\]

There are two shared real parameters. The first changes both an imaginary constant coefficient and the real linear coefficient. It is one correlated generator, not two independent coefficient intervals.

```matlab
F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
    'Weight',[2 .25;.25 1],'Radius',.25, ...
    'ParameterNames',{'calibration','offset'});
theta = [.10;-.05];
[P,memberInfo] = qellipsoid.member(F,theta);
memberInfo.cost
memberInfo.admissible
[memberStable,memberStabilityInfo] = qstab.isstable(P);
[rho,contactInfo] = qellipsoid.contact(F,1,[1;0;0]);
[bounds,radiusInfo] = qellipsoid.stabilityradius(F);
[familyStable,familyInfo] = qellipsoid.robuststable(F);
```

The member is

\[
 P(s)=0.95+0.1i+2.1s+s^2,
 \qquad \sqrt{\theta^TW\theta}=\sqrt{0.02}.
\]

Its cost is about `0.1414213562`, below the operating budget `.25`. The contact at frequency one and direction `+i` has cost `sqrt(2)` and is outside this operating family. The finite opposite direction is a different query; the two polarizations must not be identified merely because they share an algebraic-zero similarity class.

The member stability result concerns one polynomial. The family result concerns all permitted parameters and may be `1`, `0` or `NaN`. The generic radius is a numerical interval `[lower upper]`; inspect `radiusInfo.status`, `assurance`, `termination` and `witness`, not just the first displayed number.

For another operating radius, construct a new family with the new `Radius` value. Do not edit only the cached `F.radius`: the implementation validates the full family against its retained definition.

## Runnable learning examples

The `docs/examples` directory contains ordinary scripts `P01` through `P08`. To run one and keep its variables in the workspace:

```matlab
files = qellipsoid_doc;
run(fullfile(files.root,'examples','P01.m'))
```

| Example | Topic |
|---|---|
| P01 | The complete weighted two-parameter family and one member |
| P02 | Unit-budget and operating value shapes |
| P03 | Reachable and unreachable signed-direction contacts |
| P04 | Reproducible sampling and RNG restoration |
| P05 | Literal article observations and off-node reconstruction |
| P06 | Conditional observation-noise bounds |
| P07 | Numerical radius versus named analytic certificate |
| P08 | Portable saved family data, revalidated on use |

These teaching scripts are separate from E01-E10, whose source is the ellipsoid article.

# Coefficient families, value ellipsoids and contacts

This document describes the public numerical representation used by
`qellipsoid.family`, `member`, `sample`, `valueellipsoid` and `contact`.
The geometry functions use base MATLAB arrays. Public `qstab` is optional
for conversion of additional coefficient types; it is required by the
stability analysis described in [STABILITY.md](#stability-radius-and-the-meaning-of-its-bounds).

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
- `whitenedParameters`, `originalParameters` and `parameterMeaning`;
- `coefficientComponents`, `polynomial` and `witness`;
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


# Reconstructing the quaternionic value-ellipsoid field

This module implements the finite observation design, angular least-squares reconstruction, signed-frequency interpolation, consistency diagnostics, and observation-error estimates in Michael Šebek's manuscript **Robust Hurwitz Stability of Quaternionic Polynomial Families from Finitely Many Value Ellipsoids**, supplied as qB04 TAC v4, especially Section IV and Appendices A–B. The article's five-matrix feedback example is supplied independently as literal table data by `qellipsoid.example('feedback')`.

These operations use ordinary real matrices and base MATLAB. They do not require qstab, quaternion classes, an optimization toolbox, or an external semidefinite solver. Searching for the stability radius through `qellipsoid.stabilityradius` is a separate operation with a public qstab dependency.

## What is measured

One observation is the **complete symmetric 4-by-4 unit-budget shape matrix** of an output ellipsoid in the common Hamilton basis `[1 i j k]`. Off-diagonal entries and orientation matter; four semiaxis lengths do not specify an observation. A singular matrix is permitted. The nominal value is not part of this matrix, and the operating radius of a coefficient family does not scale `observe` output.

Write `m` for the highest uncertain coefficient degree and `n` for the nominal polynomial degree. The reconstruction uses `m`, including when `m<n`. Its normalized field is

\[
G_m(\phi,u)=\frac{K(\tan(\phi/2),u)}{(1+\tan^2(\phi/2))^m},
\qquad 0\leq\phi\leq\pi,\quad u\in S^2.
\]

At `phi=pi` this is the normalized leading-shape endpoint. A radius calculation using nominal degree `n>m` multiplies this field by `cos(phi/2)^(2*(n-m))`. In particular, a fixed nominal leading coefficient is not replaced by an uncertain one merely because a normalized endpoint was evaluated.

## Public functions

| Function | Purpose and main contract |
| --- | --- |
| `D=qellipsoid.design(m)` | Canonical design for integer `0<=m<=64`; one zero-frequency site and four tetrahedral polarizations at each positive frequency. |
| `[K,D]=qellipsoid.observe(F)` | Generate complete, **unnormalized**, unit-budget matrices from a public family. Uses `design(F.uncertaintyDegree)`. |
| `[K,D]=qellipsoid.observe(F,D)` | Use a supplied canonical design covering every uncertain coefficient. A larger design degree is allowed. |
| `[S,I]=qellipsoid.recover(D,K,...)` | Reconstruct the boundary field and return independent consistency, positivity, lift, and error diagnostics. |
| `[K,I]=qellipsoid.shape(S,omega,u,...)` | Evaluate the reconstructed field at a nonnegative frequency and any pure unit polarization. |
| `[R,I]=qellipsoid.noisebounds(S,rhoBounds,kappa)` | Apply the relative radius-error formula **conditionally** on externally established global inputs. Does not search for a radius or verify a global floor. |

The design's positive frequencies are `tan(pi*j/(2*m+1))`, `j=1,...,m`. `D.frequency` has `4*m+1` columns; `D.direction` has three rows and the same number of columns. Column 1 is zero frequency. Each subsequent group of four uses the tetrahedral sign triples `+++`, `+--`, `-+-`, `--+`, divided by `sqrt(3)`. At zero, direction is immaterial and stored as `[1;0;0]`.

Pass measured matrices as a real `4-by-4-by-D.siteCount` array in exactly this order. A degree-zero design has one 4-by-4 matrix. Design structures are validated against the canonical definition; hand-edited frequency or direction lists are not supported.

### Recovery options

| Name | Default | Meaning |
| --- | --- | --- |
| `Normalized` | `false` | Set to `true` when the supplied matrices have already been divided by `(1+omega^2)^m`. |
| `NoiseBound` | `0` | A bound `e` on the Frobenius error of **each normalized observation**, regardless of the `Normalized` setting. |
| `Lift` | `[]` | Optional real symmetric PSD coefficient shape of size `4*(m+1)` square. It is verified against the supplied observations. |
| `Tolerance` | `1e-10` | Relative floating-point tolerance used in symmetry, consistency, local PSD, and supplied-lift diagnostics. |
| `CheckRank` | `false` | Explicitly assemble and numerically rank the linear observation map. Limited to `m<=8`; not needed for reconstruction. |

Input must be finite and real. Nonsymmetry beyond the stated tolerance is an error. Smaller skew parts are removed by averaging with the transpose, and their Frobenius magnitudes are reported in `I.inputSymmetryCorrection` in the input units. Unknown or repeated options are errors.

The default `shape` result is the **unnormalized** unit-budget matrix. Use `shape(S,omega,u,'Normalized',true)` for the degree-`m` normalized field. `omega=Inf` is accepted only with this option. A polarization may be a real three-vector or a pure real four-vector; its norm must already equal one within the documented floating tolerance. The evaluator preserves direction and only corrects norm roundoff.

Raw high-frequency shapes can overflow; normalized evaluation is available for that case. No eigenvalue clipping is applied. `shape` returns the computed matrix even when noisy or nonphysical data make it indefinite, with its minimum eigenvalue and local PSD diagnostic in the second output.

## Reconstruction and consistency

Every symmetric matrix is expanded in the ten orthogonal Hamilton matrices `I4` and `L_ea*R_eb`, `a,b=1,2,3`. All have Frobenius norm two. At each positive frequency the scalar component uses affine tetrahedral interpolation. For each of the three vector rows, the radial components use the same affine interpolation and the tangent components use the six-parameter least-squares fit in Appendix B.

The signed angular relation `G_m(-phi,u)=G_m(phi,-u)` supplies the negative frequency nodes. Degree-`m` trigonometric interpolation on `2*m+1` equally spaced signed nodes then evaluates the field everywhere, including `phi=pi`. It is not an interpolation of only one complex slice. For inconsistent observations, the tangent least-squares fit can change a supplied matrix even at an observation node.

For `m>=1`, the observation operator has the following exact mathematical dimensions:

\[
\begin{aligned}
\text{observations}&=4m+1,\\
\text{transmitted symmetric entries}&=10(4m+1),\\
\text{observable dimension}&=34m+1,\\
\text{independent consistency conditions}&=6m+9,\\
\text{coefficient-shape nullity}&=8(m-1)^2+1.
\end{aligned}
\]

The final nullity is the dimension of the kernel on symmetric `4*(m+1)` coefficient shapes; it explains why the original coefficient ellipsoid generally cannot be identified. For `m=0`, the transmitted dimension and observable dimension are both ten, with no consistency conditions and zero kernel dimension.

| `m` | Matrices | Observable rank | Independent checks | Coefficient-shape nullity |
| ---: | ---: | ---: | ---: | ---: |
| 0 | 1 | 10 | 0 | 0 |
| 1 | 5 | 35 | 15 | 1 |
| 2 | 9 | 69 | 21 | 9 |
| 3 | 13 | 103 | 27 | 33 |
| 4 | 17 | 137 | 33 | 73 |

The implementation forms six independent angular residuals per positive-frequency shell and nine endpoint compatibility residuals. The latter enforce that the leading coefficient shape, after removing its known right-multiplication conjugation, is independent of polarization.

`I.consistent` is the floating-point pass/fail decision for these linear equations. `I.consistency` contains `angularResidual`, `leadingResidual`, their norms, the decision threshold, `expectedRank`, `independentChecks`, and `coefficientNullity`. With `CheckRank=true`, it also contains `computedRank`, singular values, and the numerical rank threshold. Numerical rank is a diagnostic of the assembled matrix, not a new exact-arithmetic proof of the theorem.

Linear inconsistency does not by itself throw an error. Inspect `I.status`, `I.consistent`, and `I.inputPSD`. Status is `consistent`, `inconsistent`, `inputNotPSD`, or `noisyReconstruction`; noisy status does not suppress the other diagnostics.

## Physical realizability and witness meaning

**Linear consistency and PSD observations do not establish that one physical coefficient ellipsoid produced the data.** The additional condition is existence of a common PSD coefficient lift. By default `S.physicality` and `I.physicality` are `notChecked`, even when every supplied observation is PSD and the linear tests pass.

If a lift is available, pass it explicitly. The code checks dimensions, symmetry, PSD within the tolerance, and agreement with every normalized observation. A successful result is labelled `verifiedFloatingPointLift`. A bad PSD test or a shape mismatch is an error. `NoiseBound` does not relax this exact-data matching requirement. The lift is kept without silently projecting its eigenvalues; its minimum eigenvalue and maximum observation residual are available in `I.lift`.

There is no automatic SDP solver or assertion of exact PSD certification. Even a verified lift is **a selected compatible coefficient realization**, not recovery of a supplier's original parameter correlations or physical parameter vector. The boundary field is the invariant being reconstructed. A witness obtained through such a lift must be attributed to that selected realization.

`S` retains the primary observation definition and derived angular coefficients. Public evaluation validates those data and rebuilds the derived representation, rejecting modified caches. To change observations or reconstruction options, call `recover` again rather than editing fields. A structure is convenient transferable numerical data, not a trusted certificate or an executable callback.

## Observation error and radius bounds

For `m>=1`, the implementation reports

\[
B_m=1+2\sum_{j=1}^{m}\frac{1}{2j-1},\qquad
\delta=2B_m e.
\]

Conditional on all observations being within `e` of one common physical family, the exact mathematical reconstruction satisfies `sup norm(C-G_m,'fro')<=delta`. `I.errorBound` includes this value, the sharp angular factor two, the nodal angular factor `3/2`, and the sharper frequency Lebesgue constant

\[
\Lambda_m=\frac{1+2\sum_{j=1}^{m}\sec(\pi j/(2m+1))}{2m+1}.
\]

The alternative bound is `I.errorBound.deltaSharp=2*Lambda_m*e`. For `m=0`, both bounds equal `e`. These are observation-error estimates; **floating-point roundoff is not included**, as stated in `includesFloatingPointRoundoff=false`. `NoiseBound=0` does not turn a double-precision calculation into an exact certificate.

The shape estimate implies the Loewner bounds `C-delta*I4 <= G_m <= C+delta*I4`. To use the relative radius formula, the caller must additionally establish a uniform floor `C>=kappa*I4` at **every** frequency and polarization, with `kappa>delta`. A finite grid of positive eigenvalues does not establish this premise. Supply valid global bounds `[L U]` for the radius `rho(C)` of the same stable nominal polynomial. Then `noisebounds` computes

\[
\frac{L}{\sqrt{1+\delta/\kappa}}
\leq r_* \leq
\frac{U}{\sqrt{1-\delta/\kappa}}.
\]

The result is a structure with `lower`, `upper`, `status='conditional'`, and `isCertificate=false`. Its second output explicitly records the unverified assumptions. Values are ordinary double approximations, not directed interval enclosures. The function does not infer a floor from samples, prove supplied global radius bounds, or compensate for a failed nominal-stability check. If `n>m`, the common nominal-degree scaling preserves this relative comparison; the supplied radius bounds must already use the correct nominal convention.

## Example 1: the article's five supplied matrices

```matlab
X = qellipsoid.example('feedback');
[S,I] = qellipsoid.recover(X.design,X.observations,'CheckRank',true);
assert(I.consistent && I.consistency.computedRank==35);

w = 2^(1/3)-1;                  % Off the observation nodes.
K = qellipsoid.shape(S,w,[1;0;0]);
E = qellipsoid.valueellipsoid(X.family,w,[1;0;0]);
relativeGap = norm(K-E.unitShape,'fro')/max(1,norm(E.unitShape,'fro'));

% Optional: verify a known compatible lift from the supplied model.
B = X.family.factor(1:8,:);     % Only coefficients through degree one.
[SwithLift,J] = qellipsoid.recover(X.design,X.observations,'Lift',B*B.');
assert(strcmp(J.physicality,'verifiedFloatingPointLift'));
```

`X.observations` is the literal manuscript table divided by four; it is not regenerated by `observe`. The comparison with `X.family` therefore checks the receiver reconstruction against an independently specified coefficient model. `S` alone has `physicality='notChecked'`. The small numerical `relativeGap` is a reconstruction check, not a global stability certificate.

## Example 2: conditional noisy radius interval

```matlab
X = qellipsoid.example('unitball');
[K,D] = qellipsoid.observe(X.family);
S = qellipsoid.recover(D,K,'NoiseBound',1e-3);

% Analytic inputs for this particular example:
% rho(C)=1/sqrt(3), and C>=3/4*eye(4) over the complete boundary.
[R,J] = qellipsoid.noisebounds(S,[1 1]/sqrt(3),3/4);
radiusSquaredBounds = [R.lower^2 R.upper^2];
reference = [375/1136 375/1114];
```

Here an exact model-generated field is treated as the measured reconstruction with an allowed observation error. The radius and the floor are analytic inputs from the manuscript, not inferred by this helper. The resulting squared values reproduce the article's conditional interval up to double arithmetic. `J.assumptionsVerified` remains false.

## Validation scope

`tests/test_reconstruction_details.m` is a callable, deterministic reconstruction regression suite. It checks degrees zero through four, numerical ranks and nullities, off-node reconstruction of dense and singular families, the normalized endpoint, noisy observation bounds, the literal feedback table, and rejection of changed structures and invalid lifts. It restores the caller's RNG state. It can run with only this package on the path.

The recorded public 0.1.0-rc.2 run on 5 December 2026 passed all 44 main tests, the focused article checks, plots and export in MATLAB R2024b Update 2. That record identifies the implementation tested at the time. This documentation edition preserves executable reconstruction mathematics while updating help and release metadata. The separate detailed reconstruction suite, supplied as `tests/test_reconstruction_details.m` in the public distribution, retains its explicitly auxiliary GNU Octave 10.3 evidence. It is not relabelled as a native run. See [the release status](../verification/RELEASE_STATUS.md). All recovery and shape diagnostics have `isCertificate=false`.


# Stability radius and the meaning of its bounds

`qellipsoid.stabilityradius` computes the first loss of strict continuous-time
Hurwitz stability with the nominal degree preserved. Its general result is a
**numerical bracket**, not an interval-arithmetic certificate. Read the bracket
together with `Info.status`, `Info.assurance`, and the witness diagnostics.

```matlab
X = qellipsoid.example('feedback');
[bounds, I] = qellipsoid.stabilityradius(X.family);
[tf, R] = qellipsoid.robuststable(X.family);

% A separate, explicitly named analytic template:
[exactBracket, C] = qellipsoid.articlecertificate('feedback');
```

The first call searches the supplied ellipsoid. It does not substitute the
known article formula. The third call replays a proof for one explicitly named
model, checks an exact rational enclosure, and identifies the scope of that
certificate.

## Radius convention and prerequisites

Write the coefficient vector as `c0 + B*xi`, with the joint constraint
`norm(xi) <= r`. The returned values bracket the **absolute** unit-shape budget
`r*`. They are not a multiplier of `F.radius`. The field `F.radius` is the
operating budget used by `robuststable` and is retained in the radius report.

The implemented boundary criterion requires:

- a scalar quaternion polynomial in the continuous-time variable `s`;
- a nominal polynomial of actual degree `n >= 1` that public `qstab.isstable`
  establishes as strictly Hurwitz;
- uncertainty degree `m <= n`.

An uncertainty that raises the degree is outside this API's current scope.
A zero factor gives the checked nominal singleton and has infinite radius.
Failure to find a finite contact does **not** establish infinite radius.

`qstab.isstable` is required. Public `qstab.ballradius` is optional and supplies
one possible lower bound. No private qstab function is called. The integration
is developed against public qstab 0.20.0. Auxiliary execution with GNU Octave
does not replace native MATLAB validation.

## Boundary search and upper contacts

The finite stability boundary is `s = omega*u`, with `omega >= 0` and `u` on
the whole sphere of pure unit quaternions. The solver searches all three
direction coordinates; it does not restrict uncertainty to a single complex
slice. A deterministic sphere grid supplies starting points, followed by local
refinement. Local refinement is not a proof of global optimality.

The frequency compactification is

```text
phi = 2*atan(omega),  0 <= phi <= pi,
alpha = cos(phi/2),  beta = sin(phi/2).
```

Both the nominal evaluation and the perturbation map use the common scaling
`alpha^(n-k)*beta^k`. This avoids forming large powers of `omega`. The two
endpoints are evaluated before the interior search. `phi=0` is a zero-frequency
contact. `phi=pi` tests cancellation of the leading coefficient and is reported
as `limitingEvent='degreeLoss'`, `frequency=Inf`. It is not presented as a
finite imaginary-axis zero.

At a candidate point, the real system `A*xi = -p0` is solved with an SVD.
A finite contact is accepted only when the target lies within the numerical
range tolerance and the residual passes. A pseudoinverse applied to an
unreachable target never becomes an upper bound. Singular values discarded
by the rank threshold are reported as `rankUncertain`.

For a supplied generator parameterization, the final witness is reconstructed
as `H*theta`, with `theta = parameterMap*xi`. The report includes
`parameterConsistencyResidual`, `originalBudgetCost`, and a fresh evaluation
of the resulting polynomial. Nonfinite or materially inconsistent physical
parameter reconstruction discards the upper bound. The retained upper cost
is at least both the whitened cost and the recovered original budget cost.

These are floating-point feasibility checks. A small residual is not an exact
algebraic zero. In particular, a numerical upper contact at a singular rank
change needs the reported tolerance and assurance to be interpreted correctly.

## Where a global lower bound comes from

A finite grid minimum cannot be a sufficient global lower bound. The generic
solver starts with the valid lower value zero and may improve it using the
following arguments.

### A containing coefficient-ball family

Partition the whitened factor by coefficient degree into four-row blocks
`B_k`. Set `gamma_k = norm(B_k,2)`. Every member with `norm(xi) <= r` satisfies

```text
norm(delta_q_k) <= r*gamma_k  for every coefficient k.
```

Thus the ellipsoid is contained in the weighted quaternion coefficient family
with exponent infinity. The first loss radius of that containing family is a
sufficient lower bound for the ellipsoid. Public
`qstab.ballradius(P0,gamma,'Exponent',Inf,...)` computes its numerical bracket.
Only a nonnegative, real, non-NaN, noninverted bracket is accepted. A returned
`undetermined` status can still contain a useful global lower bound, so the
status alone does not reject the bound.

The containing family's upper witness is **never** transferred to the original
ellipsoid. Such a perturbation need not satisfy the original joint correlation
constraint. All reported ellipsoid upper contacts come from its own map.

If the coefficient covariance is exactly block-diagonal with scalar identity
blocks, the same public call uses exponent two and weights `sqrt(diag(V))`.
That special containing family has the ellipsoid's full isotropic shape.

### Isotropic correlated covariance

For `B*B' = kron(V,eye(4))`, including nondiagonal positive semidefinite `V`,
the value shape is a scalar times `eye(4)`. Minimization over the direction
sphere then reduces to the nominal class minimum modulus and a scalar search
in compactified frequency. The fast path retains the residual of the numerical
isotropy check; it does not assume a small discrepancy is exactly zero.

An adaptive subdivision of the full interval `[0,pi]` supplies an additional
global numerical lower bound. For each cell it uses a lower estimate of the
minimum nominal modulus and an upper estimate of the uncertainty gain. Valid
uniform Lipschitz constants follow from

```text
Lp = (n/2)*sum_k norm(q_k),
LA = (n/2)*sum_k norm(B_k,2).
```

The gain allowance includes the spectral isotropy residual because the squared
norm of the normalized evaluation map is at most one. Roundoff guards are
included, but calculations do not use directed rounding. These arguments are
global in exact arithmetic; the implementation reports numerical assurance,
not a validated interval proof.

### Closed first-order cases

For `p(s)=q0+q1*s`, strict Hurwitz stability is equivalent to
`dot(q1,q0)>0`, with nonzero leading coefficient. When either coefficient is
fixed, this expression is affine in the uncertainty parameters. Its distance
to zero gives a closed-form numerical radius, including possible leading
cancellation. Structurally zero uncertainty contributions can establish an
unchanging positive expression and an infinite radius. A floating cancellation
of nonzero contributions is not used as a structural infinity argument.

`Method='search'` suppresses these closed-form shortcuts; it still permits the
isotropic frequency reduction when its shape condition is satisfied.

## Reconstructed shape input

The second form is

```matlab
[S, recovery] = qellipsoid.recover(D, K);
[bounds, I] = qellipsoid.stabilityradius(P0, S);
```

A reconstructed boundary field does not identify a unique coefficient
ellipsoid. Without a verified PSD coefficient lift,
`I.conditionalOnPhysicalRealizability=true`. The numerical radius and any value
contact then concern the reconstructed field, conditional on a compatible
physical coefficient family existing. A boundary displacement is available;
an original physical parameter vector or coefficient polynomial is not.

Positive semidefinite matrices at the supplied sites and satisfied linear
consistency are insufficient to establish physical realizability. If the
search encounters a materially indefinite reconstructed value shape, the result
is `invalidBoundaryField` and both bracket entries are NaN. Failure to encounter
such a point is not a PSD-lift certificate.

When a checked `Lift` was supplied to `recover`, the radius routine works with
that selected coefficient realization and can return a coefficient witness.
It still cannot identify the original physical parameter labels.
`liftFactorizationResidual` records the numerical factorization discrepancy.
Tiny negative eigenvalues within the numerical PSD tolerance may be rounded
to zero during pointwise numerical factorization; the largest change is
explicitly reported as `shapeFactorRoundoffCorrection`. The reconstruction
itself is not modified or silently projected onto the PSD cone.

Version 0.1 rejects a recovered shape with `NoiseBound>0` or failed linear
consistency as `assumptionFailed`. The radius computation does not yet solve
the entire observation-error neighborhood. Recovery and the separate noise
bounds expose the corresponding perturbation estimates and their assumptions.

## Operating-budget decisions

`[tf,I]=qellipsoid.robuststable(F,...)` accepts a coefficient family and passes
the options through to `stabilityradius`.

| `tf` | Meaning |
| --- | --- |
| `1` | The operating budget lies strictly below a sufficient global lower bound with numerical separation, or the checked family is an unbounded stable case. A zero budget is the checked nominal singleton. |
| `0` | The nominal is nonstable, or an admissible numerical boundary/degree-loss witness has been reconstructed at a computed budget no larger than `F.radius`. Original generator families also require the recovered original budget cost to fit. |
| `NaN` | The bounds and available witness do not decide the budget, or the required assumptions/reconstruction checks failed. |

`I.isCertificate=false` for all these numerical decisions. A budget merely
close to a lower bound is not declared stable. A witness outside the operating
budget is not accepted by enlarging the budget with a tolerance. Exact first
contact belongs to the closed uncertainty family and is not strict Hurwitz
stability with preserved degree.


Handle the three results explicitly in application code. Preserve `Info` for
the reason behind the decision:

```matlab
[tf,Info] = qellipsoid.robuststable(F);
if tf == 1
    disp('Stable within the reported numerical assumptions.');
elseif tf == 0
    disp('Not robustly strictly stable at this operating budget.');
else
    disp('Undecided: inspect Info and the radius bounds.');
end
```

Do not treat an unresolved `NaN` result as either a positive stability result
or a demonstrated counterexample. Increasing a search budget can help find a
contact but does not automatically create a global lower bound.

## Options and budgets

Names are complete, case-insensitive, and may not be duplicated.

| Option | Default | Meaning |
| --- | --- | --- |
| `Method` | `'auto'` | `'search'` suppresses closed first-order shortcuts; `'isotropic'` requires an isotropic factor shape. |
| `AbsTol` | `1e-5` | Absolute requested numerical bracket-width contribution. |
| `RelTol` | `1e-4` | Relative requested numerical bracket-width contribution. |
| `Tolerance` | `1e-10` | Rank, range, residual, and numerical feasibility decisions. |
| `MaxTime` | `30` | Cooperative elapsed-time limit in seconds, including model validation and the nominal check. |
| `MaxEvaluations` | `6000` | Limit on this solver's contact evaluations. |
| `NumFrequencies` | `25` | Initial uniform grid in compactified frequency. |
| `NumDirections` | `26` | Deterministic directions on the whole sphere, including six axes. |
| `RefineStarts` | `8` | Maximum number of local refinement starts. |
| `UseBallBound` | `true` | Request the optional public qstab containing-family bound. |
| `BoundMaxCells` | `1024` | Separate qstab coefficient-bound cell budget. |

The time limit is checked between operations and cannot interrupt a running
linear algebra call or the nominal qstab call. A small overrun is therefore
possible and the actual `elapsed` time is reported. The qstab coefficient
bound receives at most ten seconds and at most one third of the remaining
time, as well as `BoundMaxCells`; its internal evaluations are not counted in
`MaxEvaluations`. Diagnostics from that call are retained in `boundReport`.

Budget exhaustion retains already established numerical lower bounds and
feasible contacts. `termination` identifies `MaxTime` or `MaxEvaluations`.
An exhausted search with no finite contact returns an infinite upper endpoint
as an unresolved bound; it does not return the `unbounded` conclusion unless
a separate sufficient argument is available.

## Result statuses

| Status | Interpretation |
| --- | --- |
| `converged` | The numerical lower/upper gap meets `AbsTol + RelTol*upper`; no exact certificate is implied. |
| `bounded` | A feasible numerical upper contact and sufficient lower bound are available, but the gap is unresolved. |
| `closedForm` | A first-order affine halfspace formula supplied the numerical radius. |
| `unbounded` | A structural singleton/first-order argument or a sufficient containing-family result gives infinite radius. |
| `undetermined` | No finite admissible contact was resolved; the upper endpoint is infinity. |
| `assumptionFailed` | The nominal, degree, variable, or recovered-data prerequisites are not satisfied. |
| `invalidBoundaryField` | A materially negative value-shape eigenvalue was encountered. |
| `inconsistentNumericalBounds` | The sufficient lower and reachable upper disagree materially; the lower is discarded and the discrepancy recorded. |
| `witnessReconstructionFailed` | The selected contact could not be reproduced reliably in the supplied parameter coordinates; the bracket is reset conservatively. |

Useful report fields include `lower`, `upper`, `estimate`, `lowerSource`,
`upperSource`, `method`, `limitingEvent`, `frequency`, `direction`, `residual`,
`rankUncertain`, `witness`, `nominal`, `options`, and the elapsed/budget fields.
`searchIsExhaustive=false` describes numerical searches. Structural shortcuts
have their argument stated explicitly and still retain numerical assurance.

## The explicit article certificates

`qellipsoid.articlecertificate` is deliberately separate from the general
optimizer. It implements two canonical rational models.

For `feedback`, the model is the article's four-channel example with
`p0=(s+1)^2`, the stated generators, and weight
`diag([1 1 4 4 1 1 4 4])`. The proof reduces the global contact cost to

```text
J(omega) = (1+omega^2)^2 / (1+(1+omega)^2),
omega* = 2^(1/3)-1,
r*^2 = 8-6*2^(1/3).
```

The direction `u=i` attains the all-sphere lower bound. The derivative changes
sign exactly once, and the leading coefficient is fixed. Exact integer cube
comparisons enclose `2^(1/3)` between `1259921/1000000` and
`1259922/1000000`. Exact integer square comparisons then give

```text
66367/100000 < r* < 66369/100000.
```

For `unitball`, `p0=s^2+s+1` and the coefficient covariance is `eye(12)`.
The identity

```text
(1-x+x^2)/(1+x+x^2)-1/3 = 2*(x-1)^2 / (3*(1+x+x^2)),  x=omega^2,
```

establishes `r*=1/sqrt(3)` at `omega=1`. The leading cancellation cost is one.
Exact integer square comparisons enclose the radius between
`57735/100000` and `57736/100000`.

All integer products used in these checks are below `2^64`, so uint64
saturation is avoided. `rationalBounds` retains the exact integer numerators
and denominators; displayed doubles are convenient approximations.
`Info.isCertificate=true` refers only to the canonical analytic theorem and
these exact rational comparisons. `numericWitness` is separately labeled
as a floating-point evaluation and is not an exact algebraic witness.

An optional supplied family can be compared with the template. The nominal
data and computed covariance must match bit for bit; no tolerance-based
matching is accepted. Equality of computed floating-point covariance arrays
is not promoted to an exact proof about arbitrary alternative factors.
`modelMatchAssurance` states that distinction, and `Info.family` returns the
canonical rational model to which the certificate applies.

There is no general symbolic quantifier elimination or general exact
anisotropic certificate in this release.


# Interpreting coordinate data

## The same physical member in two coordinate systems

![A joint ellipsoid in the original shared parameters and a ball in whitened coordinates. The marked points represent the same polynomial member; their coordinate values differ. This is an analytic illustration of the metric, not a random sample or a stability result.](figures/parameter_coordinates.png){width=95%}

For the two-parameter example, `W=[2 .25;.25 1]`, `r=.25` and `theta=[.1;-.05]`. An upper Cholesky factor satisfies `W=R'*R`, and `xi=R*theta`. The two norms being compared are `sqrt(theta'*W*theta)` and `norm(xi)`, not `norm(theta)` and `norm(xi)`.

## Six projected contacts can use six different parameters

![All six two-coordinate projections contain the origin, while the complete four-dimensional set excludes it. The orange point is the nominal value and the black cross is the origin.](figures/projection_caution.png){width=95%}

The displayed value set is `x=c+B*xi`, with `c=ones(4,1)`, `B=[eye(3);-ones(1,3)]` and `norm(xi)<=3`. Every member satisfies `sum(x)=4`, because `sum(B,1)=0`. Therefore the full zero is impossible, irrespective of how large the budget becomes. Each two-coordinate projection can nevertheless reach zero with a different parameter vector. This direct algebraic explanation shows why a projection cannot replace the original range test.

Public `qellipsoid.contact` always uses the complete four-dimensional value map.

# Article reproduction: E01-E10

The article source for this release is Michael Sebek, *Robust Hurwitz Stability of Quaternionic Polynomial Families from Finitely Many Value Ellipsoids*, **qB04 TAC version 4**, supplied as `qB04_TAC_v4.tex`. Its 60,289 source bytes have SHA-256

```text
2161a69813fece16d9fe35f32c352fcab1bcd606401d76723735c02f6e162450
```

The macro uses this particular source version. It covers the article's concrete examples, observation table, numerical illustrations and appendix sharp-constant examples. It does not claim that running the examples verifies all mathematical proofs, establishes priority, or implements a general symbolic elimination algorithm.

## Run the public article catalogue

Use `run_qellipsoid_paper`. With no arguments it prints the catalogue and runs no study. The report uses ordinary MATLAB data throughout.

```matlab
catalogue = run_qellipsoid_paper();
A = run_qellipsoid_paper('all','Plots',true);
A.ok
A.export.ok
A.files.zip
assert(A.ok && A.export.ok);
```

A case identifier or cell vector selects fewer cases:

```matlab
A = run_qellipsoid_paper({'E02','E07'}, ...
    'Plots',false,'Export',false);
```

For an explicitly supplied `OutputDir`, the directory must be new or empty. The default destination automatically receives a fresh timestamp/counter suffix on a repeated run. This makes runs separately identifiable and prevents a later attempt from silently reusing old figures or reports. An explicit separate output directory can be selected as follows:

```matlab
out = fullfile(pwd,['paper_' datestr(now,'yyyymmdd_HHMMSS')]);
A = run_qellipsoid_paper('all','OutputDir',out,'Plots',true);
```

`Plots=true` requires `Export=true`; for an in-memory run use both false. `MaxTime` defaults to 12 seconds per relevant solver call. The time limit is cooperative. `Verbose` defaults to true.

## Coverage map

| Case | Article calculation | Meaning of the computation |
|---|---|---|
| E01 | Signed polarization and the first value-set illustration | Evaluates distinct imaginary directions; preserves the sign of a quaternion boundary point. |
| E02 | Full coefficient unit ball about a real quadratic | Compares numerical contacts/radius with the explicit analytic value `1/sqrt(3)` and leading cancellation. |
| E03 | Coefficient correlation invisible on the boundary | Exhibits different coefficient-shape data with the same boundary shape; field recovery need not recover the original coefficients. |
| E04 | Tetrahedral observations and observable dimensions | Checks canonical sites, linear observation rank and reconstruction quantities used by the second illustration. |
| E05 | Noisy unit-ball radius enclosure | Applies the article's supplied global floor and radius to the conditional error transformation; does not infer a floor from a grid. |
| E06 | Cubic discontinuity without a uniform positive floor | Shows why a nondegeneracy assumption is necessary before transferring a uniform shape error into a small radius error. |
| E07 | Feedback observation table and reconstruction | Uses the literal supplied table with its `4*K` convention, direct observations and off-node field queries. |
| E08 | Optimal feedback gains and slice decision | Compares analytic gain/contact expressions with the computed physical witness and the full/sliced directional result. |
| E09 | Angular error-amplification constants | Reproduces the appendix's finite angular constructions and their stated bounds. |
| E10 | Frequency interpolation amplification | Reproduces the frequency-interpolation example and its amplification calculation. |

Each saved case records its source label, expected analytic statement, fresh numerical measurements, checks and interpretation. A printed analytic reference is not presented as a fresh solver output. Numerical data and plot/export status are separate parts of the report.

## Recover article export without another numerical run

If a paper run saved its MAT checkpoint but portable export failed, use the matching article exporter:

```matlab
E = export_qellipsoid_paper_results(A.files.mat);
assert(E.ok);
E.files.zip
```

This function preserves the original MAT bytes and numerical source identity, rebuilds text/JSON/CSV from saved data, and copies already recorded PNG/PDF assets. It does not execute the ten cases or recompute figures. A separate `OutputDir` can select a recovery destination. The export result records current exporter identity separately from the original report. Missing requested plot assets are reported rather than silently replaced.

## Run one article example as an ordinary script

The distribution supplies `examples/paper/E01.m` through `E10.m`. These execute in memory and leave variables available for inspection:

```matlab
root = fileparts(which('qellipsoid_setup'));
run(fullfile(root,'examples','paper','E07.m'))
paperCase
```


# Running tests, preserving results and recovering export

The main public runner executes 44 regression cases and the focused feedback study. The separate whole-paper macro executes ten article cases and exports its own results ZIP. Read the actual returned reports for pass/fail/skip counts, runtime, selected dependencies and export completeness.

```matlab
R = run_qellipsoid_public('Plots',true);  % PUBLIC environment
R.status
R.export.status
assert(R.ok);
assert(R.export.ok);
assert(isfile(R.files.zip));
```

Read numerical and export status separately. A JSON or ZIP problem does not change a previously saved mathematical result, and a successful ZIP does not make skipped tests pass. The runner writes its MAT checkpoint before portable export. The returned in-memory `R.export` is a convenience field; the preserved numerical MAT checkpoint need not contain that subsequently created field.

The existing export functions work from saved data:

```matlab
root = fileparts(which('run_qellipsoid_public'));
matFile = fullfile(root,'qellipsoid_test_results','qellipsoid_report.mat');
% Use the actual path if the original run selected another OutputDir.
E = export_qellipsoid_results(matFile);
E.ok
E.numericalRunOK
```

They preserve source numerical provenance and MAT bytes, regenerate text/JSON/CSV from saved arrays where supported, copy existing requested images, and build a fresh archive. They do not rerun the solver or invent missing plot assets. The export sidecar identifies the current exporter separately from the numerical package/runtime that produced the checkpoint.

A complete ZIP includes the relevant MAT, JSON, TXT, CSV and requested image assets. Native package acceptance also records actual selected dependency paths and executable source hashes. A portable audit can compare those records with the delivered ZIP; it does not replace a native MATLAB run of a changed numerical implementation.

## Recorded native validation

Both runs below used public candidate **0.1.1-rc.2**, native MATLAB R2024b
Update 2 on Windows and public qstab **0.20.0-rc.2** on 7 December 2026.

| Recorded run | Native result | Included outputs |
|---|---|---|
| Main public regression | 44 passed, 0 failed, 0 skipped | Focused feedback example, plot pair and complete MAT/JSON/CSV/ZIP export. |
| Complete article catalogue | E01-E10 passed, 76 scalar checks | Ten CSV tables, five PNG/PDF figure pairs and complete export. |

The selected 70 runtime source files and all 42 core files match the tested
candidate. The article report also records 109 unchanged dependency entries
before and after its run. Export receipts identify the authoritative MAT
files. Stored JSON and CSV were compared directly with those saved arrays.

Version **0.1.1** promotes this accepted implementation with updated release
metadata and public documentation. Numerical functions, test bodies and
exporters are unchanged. The original result archives retain their tested
version and are supplied in `verification/native_20261207`. The eight P01-P08
learning scripts are outside the runtime source manifest; their earlier
documented-example checks remain separately identified auxiliary evidence.

See `verification/RELEASE_STATUS.md` for the acceptance record and
`verification/RELEASE_COMPARISON.json` for the exact final source changes.
These two native runs are separate evidence, not one merged test count.

# Assurance and practical boundaries

The package implements scalar continuous-time quaternion polynomial families. It does not provide a discrete-time, matrix-polynomial or state-space ellipsoid solver. An existing `qss` object is not automatically converted to this polynomial uncertainty model.

A local contact, finite sample, global sufficient lower bound, feasible upper witness and exact named-template certificate answer different questions. Their report fields preserve those differences. General computations use floating-point linear algebra, range/rank thresholds and residual checks. They are not outward-rounded interval arithmetic proofs.

A quaternion value has four real coordinates. Plotting two coordinates discards information. A similarity class of algebraic zeros and a specified quaternion evaluation point are also distinct objects. The API preserves the sign of a unit imaginary direction and always uses the documented right-evaluation convention.

A reconstructed boundary field can support a conditional radius analysis without identifying original physical coordinates. Positive shape samples and successful linear consistency alone do not prove a global positive coefficient lift. Observation-noise bounds require a common physical family, a uniform global positive floor and independently justified global radius bounds.

The constructor retains exact supplied nonzero coefficients; it does not clean small leading terms. Declared grade is separate from actual degree. Leading cancellation is considered explicitly by the radius calculation, because maintaining fixed degree is part of the stated robustness question.

# Documentation sources and maintenance

The interface authority is the delivered MATLAB source. This manual's callable reference is regenerated from function and method help comments by `docs/build_documentation.py`. The narrative source is `docs/GUIDE.md`; the complete combined source is `docs/MANUAL.md`. Do not edit the generated reference independently of its MATLAB help. The mathematical article source is identified in the E-case coverage chapter. The earlier qstab manual supplied by the user guided the teaching/reference structure; it does not define the ellipsoid API.

Platform behavior and documentation conventions were checked against MathWorks primary documentation:

- [Add Help for Your Program](https://www.mathworks.com/help/matlab/matlab_prog/add-help-for-your-program.html).
- [Create Help for Classes](https://www.mathworks.com/help/matlab/matlab_prog/create-help-for-classes.html).
- [What Is the MATLAB Search Path?](https://www.mathworks.com/help/matlab/matlab_env/what-is-the-matlab-search-path.html).
- [Display Custom Documentation](https://www.mathworks.com/help/matlab/matlab_prog/display-custom-documentation.html).
- [Add Folders to the MATLAB Search Path at Startup](https://www.mathworks.com/help/matlab/matlab_env/add-folders-to-matlab-search-path-at-startup.html).

MATLAB custom-help search indexes are release-dependent generated files. The portable package supplies the source HTML and TOC rather than pretending to ship an index generated by an unavailable native MATLAB. If desired, generate one in the user's MATLAB:

```matlab
files = qellipsoid_doc;
builddocsearchdb(files.root)
```

This optional indexing operation is separate from numerical validation. The normal help command, direct HTML launcher, PDF search and browser text search do not need that index.


# JSON report format

The export record identifies the encoding as `qellipsoid.json.codec.1`.
It is a portable representation of the saved numerical report. **The original
MAT file is the authoritative MATLAB record.** Export reads its variable `R`
without repeating tests, stability searches, or model calculations.

The two JSON files have different purposes:

- `qellipsoid_report.json` contains the numerical report converted with the
  tagged representation below. Its package version, runtime and source manifest
  describe the original numerical run.
- `qellipsoid_export.json` records the exporter version, export runtime, paths,
  status and any export errors. It does not relabel an older numerical run as
  a calculation performed by the newer package.

## Reading the report

With the package root on the MATLAB path:

```matlab
raw = jsondecode(fileread('qellipsoid_report.json'));
Rjson = qellipsoid.internal.jsonRestore(raw);
```

The inverse conversion used by the exporter is:

```matlab
safe = qellipsoid.internal.jsonSafe(R);
text = jsonencode(safe);
```

These are internal helpers for this documented file format, not a general
MATLAB object serializer. Unsupported objects raise an error containing the
class and field path. The original MAT file is retained if conversion fails.

## Numeric arrays

An exceptional numeric array is represented by an object with:

- `schema = "qellipsoid.json.numeric.1"`.
- `matlabClass`, for example `"double"`, `"single"` or `"uint64"`.
- `size`, the original MATLAB dimensions.
- `isComplex` and `isSparse`.
- `encoding` and the corresponding component payload.

Complex arrays, nonfinite arrays, non-double numeric classes, empty arrays and
N-D arrays are tagged. Fractional or large floating values are tagged as well.
Only ordinary real finite integer-valued `double` arrays within `±flintmax`
remain natural JSON numbers. Scalar logical values remain JSON booleans;
nonscalar logical arrays are tagged to retain their dimensions.

### Floating components

`encoding = "decimal-components"` uses `real` and, for complex data, `imag`.
Each is a flat array in **MATLAB column-major order**. Finite components are
decimal strings with 17 significant digits. The tokens `"NaN"`, `"+Inf"` and
`"-Inf"` represent the corresponding nonfinite values. These tokens have
numeric meaning only inside a numeric tag; ordinary report text is unchanged.

For example, the scalar `1+2i` is encoded as:

```json
{
  "schema": "qellipsoid.json.numeric.1",
  "matlabClass": "double",
  "size": [1, 1],
  "isComplex": true,
  "isSparse": false,
  "encoding": "decimal-components",
  "real": ["1"],
  "imag": ["2"]
}
```

Decimal strings avoid a JSON runtime formatting tiny nonzero residuals as zero.
The decoder restores the components, casts to the stored numeric class and
reshapes them to `size`. The decoder also accepts `"split-components"` for
logical data and earlier tagged payloads containing ordinary numeric entries.

### Integer classes

`encoding = "hex-integer"` uses a flat `hex` array of fixed-width hexadecimal
strings. Widths are 2, 4, 8 and 16 digits for 8-, 16-, 32- and 64-bit classes.
Signed classes use their two's-complement bit patterns. This preserves exact
`uint64` and `int64` values that a JSON reader using only double precision
could otherwise round.

## Cells and struct arrays

Cells use `schema = "qellipsoid.json.cell.1"`, with `size` and `items`.
Each item has a `value` field containing its recursively converted contents.

Nonscalar struct arrays use `schema = "qellipsoid.json.struct-array.1"`,
with `size`, ordered `fields` and similarly wrapped `items`. Scalar structs
remain ordinary JSON objects. The wrappers prevent `jsondecode` from collapsing
homogeneous cells or losing the original container dimensions.

Natural integer-valued double vectors still follow the JSON reader's ordinary
orientation convention; a row vector can be returned as a column. Character
and string values likewise follow native JSON text conventions. Use the MAT
report when the complete original MATLAB representation is needed.

## Historical rc.1 JSON and recovery

The rc.1 runner called `jsonencode(R)` directly. MATLAB rejected complex
diagnostic values and stopped before the ZIP was created. In the auxiliary
Octave run, the same direct conversion instead lost the imaginary parts of
three diagnostics and rounded some tiny nonzero residuals to zero. Therefore,
the historical rc.1 JSON must not be used to recover those values.

The preserved rc.1 MAT report contains the original values. The corrected
exporter rebuilds JSON and the results ZIP **from that MAT file**, keeping its
numerical provenance and original bytes. This is a new export of an existing
calculation, not a new numerical run.

The focused `test_qellipsoid_json` regression includes the actual archived
rc.1 MAT report, all three complex diagnostics, nonfinite values, exact integer
classes, tiny/subnormal values and container dimensions. Its auxiliary
execution does not replace a native MATLAB export check.

## Completed native export validation

The recorded public 0.1.0-rc.2 native run on 5 December 2026 produced the complete
seven-file archive. Its MAT/JSON audit matched all 583 numeric/logical leaves,
including 3 complex and 15 nonfinite-containing leaves. That auxiliary file
comparison remains tied to the archived native run; current help changes do
not relabel it. See [the release status](../verification/RELEASE_STATUS.md).
