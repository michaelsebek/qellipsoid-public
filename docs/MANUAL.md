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

# Function reference

The following entries are extracted directly from the delivered MATLAB help comments. Code examples, option defaults and output meanings therefore share one source with `help`. Implementation helpers in `private` and `+internal`, local functions and property accessors are not additional supported calling interfaces.

Use the PDF bookmarks or the linked HTML contents to jump to a name. `docs/HELP_INDEX.json` lists every reference entry and the SHA-256 of its MATLAB source.

This chapter documents the `qellipsoid` numerical namespace with ordinary coefficient structures and numeric report data. No personal family class is required. Administrative functions and executable examples follow in their own chapters.


## qellipsoid.about

Source: `+qellipsoid/about.m`.

```text
ABOUT Version, scope, dependencies and assurance of qstab Ellipsoids.

   Syntax
     I = qellipsoid.about()

   Inputs and options
   No input arguments or options.

   Description
   Reports this distribution's identity, coefficient conventions,
   dependency contract, numerical assurance and recorded validation scope.
   It does not check the current MATLAB path or run numerical tests. Use
   qellipsoid_check_installation for the selected installation.

   Outputs
   I is an ordinary structure with version, dependency, scope and validation
   metadata. No output prints a short description.

   Examples
     I = qellipsoid.about();
     I.version

   See also qellipsoid.family, qellipsoid_setup, qellipsoid_doc.
```


## qellipsoid.articlecertificate

Source: `+qellipsoid/articlecertificate.m`.

```text
ARTICLECERTIFICATE Replay analytic certificates for two explicit templates.

   Syntax
     [bounds,Info] = qellipsoid.articlecertificate('feedback')
     [bounds,Info] = qellipsoid.articlecertificate('unitball')
     [bounds,Info] = qellipsoid.articlecertificate(name,F)

   Inputs and options
   name is 'feedback' or 'unitball'. F is an optional complete family to
   compare with the exact canonical template's stored center and computed
   covariance. There are no name/value options or generic symbolic solver.

   Description
  [BOUNDS,I]=qellipsoid.articlecertificate('feedback') returns a rational
  enclosure for the four-channel feedback example of qB04 TAC v4.
  [BOUNDS,I]=qellipsoid.articlecertificate('unitball') handles the full
  coefficient unit ball about s^2+s+1. These are explicit analytic models,
  NOT a general ellipsoid optimizer or a symbolic quantifier-eliminator.

  [BOUNDS,I]=qellipsoid.articlecertificate(NAME,F) additionally verifies
  that a supplied qellipsoid.family has EXACTLY the template centre and
  coefficient shape as stored real binary data. No tolerance-based model
  matching is promoted to a certificate. A different factor is acceptable
  only if its computed covariance is bit-for-bit the template covariance;
  coefficient shape equality is checked numerically and is identified as
  such in I.modelMatchAssurance. For a strict standalone exact statement,
  use the returned canonical I.family rather than an alternative factor.

  I.isCertificate concerns the canonical template theorem and INTEGER
  rational enclosure checks. I.numericWitness is a separate floating-point
  evaluation, NOT an exact algebraic witness. No Symbolic Math Toolbox or
  qstab dependency is needed for these pre-specified analytic templates.

  feedback: omega*=2^(1/3)-1, r*^2=8-6*2^(1/3).
  unitball: r*^2=1/3. Bounds are returned as doubles for convenience;
  I.rationalBounds retains their exact integer numerators/denominators.

   Outputs
   bounds is a double display of exact rational enclosure endpoints;
   Info.rationalBounds retains integer numerators/denominators. Info.family
   is the canonical model. Info.isCertificate applies to that analytic
   template and exact integer checks. Info.numericWitness and optional
   alternative-factor matching remain floating-point.

   Examples
     [bounds,Info] = qellipsoid.articlecertificate('feedback');
     Info.rationalBounds
     % Exact formula: r^2 = 8 - 6*2^(1/3).

   See also qellipsoid.example, qellipsoid.stabilityradius.
```


## qellipsoid.contact

Source: `+qellipsoid/contact.m`.

```text
CONTACT Least parameter budget reaching zero at one boundary point.

   Syntax
     [rho,Info] = qellipsoid.contact(F,omega,u,Name,Value,...)

   Inputs and options
   F is a complete family; omega is a finite nonnegative frequency and u a
   real pure unit direction (3 or 4 components). Options: Tolerance=1e-10,
   Normalized=false,
   NormalizationDegree=max(F.degree,F.uncertaintyDegree,0).

   Description
  [RHO,I]=qellipsoid.contact(F,OMEGA,U) minimizes norm(xi) subject to
  P0_r(OMEGA*U)+E_(OMEGA*U)*B*xi=0. The value is an ABSOLUTE budget,
  independent of the operating F.radius. An unreachable right side
  returns Inf with diagnostics; it is not assigned the pseudoinverse
  cost without testing its range.

  Options: Tolerance=1e-10, Normalized=false,
  NormalizationDegree=max(F.degree,F.uncertaintyDegree,0). A common positive normalization leaves
  the cost unchanged and helps avoid overflow at high frequency.

  I contains real whitenedParameters and originalParameters (empty when
  only a Shape was supplied), coefficientComponents and an ordinary
  a,b,c,d witness polynomial when reachable. All results are floating-
  point diagnostics, including rank decisions, not exact certificates.

   Outputs
   rho is the absolute minimum budget, or Inf for an unresolved/unreachable
   numerical range test. Info.reachable and rankUncertain qualify the
   decision. Info includes parameters, coefficientComponents, polynomial,
   witness, rank/range residuals and admissibleAtOperatingRadius. An absent
   witness has empty coefficient/parameter data.

   Examples
     F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
         'Weight',[2 .25;.25 1],'Radius',.25);
     [rho,Info] = qellipsoid.contact(F,1,[1;0;0]);
     % rho is sqrt(2); this contact exceeds the operating budget .25.

   See also qellipsoid.valueellipsoid, qellipsoid.member, qellipsoid.stabilityradius.
```


## qellipsoid.design

Source: `+qellipsoid/design.m`.

```text
DESIGN Canonical finite observation design for quaternion value ellipsoids.

   Syntax
     D = qellipsoid.design(m)

   Inputs and options
   m is the highest uncertain coefficient degree: an integer from 0 through
   64. There are no name/value options. The design is canonical; arbitrary
   measurement locations are not accepted by recovery.

   Description
  D = qellipsoid.design(M) returns the zero-frequency site followed by
  four tetrahedral polarizations at each positive frequency
      omega_j = tan(pi*j/(2*M+1)), j=1,...,M.
  M is the highest uncertain coefficient degree, not the nominal degree.
  M=0 uses one observation. This implementation accepts 0 <= M <= 64.

  D.frequency is 1-by-(4*M+1); D.direction is 3-by-(4*M+1). The four
  columns at every positive frequency have signs +++, +--, -+-, --+,
  divided by sqrt(3). At zero the direction is immaterial and is e1.
  One observation is a complete symmetric 4-by-4 unit-budget shape in
  the SAME Hamilton output basis. Semiaxis lengths alone do not suffice.
  Frequencies and directions are ordinary double approximations of the
  canonical algebraic design; no exact-arithmetic certificate is claimed.


   Outputs
   D contains degree, siteCount=4*m+1, frequency, direction and canonical
   design metadata. For m=0 it contains one zero-frequency site. Each site
   requests a full 4-by-4 symmetric shape in the same output basis.

   Examples
     D = qellipsoid.design(1);
     D.frequency
     D.direction

   See also qellipsoid.observe, qellipsoid.recover, qellipsoid.shape.
```


## qellipsoid.example

Source: `+qellipsoid/example.m`.

```text
EXAMPLE Deterministic models and reference data for qstab Ellipsoids.

   Syntax
     X = qellipsoid.example(name)

   Inputs and options
   name is 'feedback', 'unitball', 'polarization', 'degreeloss', 'infinite',
   or 'correlated'. An omitted name selects feedback. There are no
   name/value options.

   Description
  X = qellipsoid.example('feedback') supplies the four-channel feedback
  family from qB04 TAC v4, its FIVE supplied value-shape matrices, the
  canonical observation design, and separately labelled analytic values.
  The table in the manuscript reports 4*K; X.observations contains K.

  Other names: 'unitball', 'polarization', 'degreeloss', 'infinite',
  'correlated'. X.family is an ordinary public component-data family.
  Analytic references are test oracles, not newly computed experiments.
  No custom quaternion or polynomial class is required.

   Outputs
   X is a portable model/reference structure. X.family is an ordinary
   coefficient family. Further fields depend on the named fixture; feedback
   includes nominal, generators, weight, design, literal observations and
   reference. Analytic references are explicitly identified; they are not
   results of a new solver run.

   Examples
     X = qellipsoid.example('feedback');
     F = X.family;
     D = X.design;

   See also qellipsoid.family, qellipsoid.articlecertificate, run_qellipsoid_paper.
```


## qellipsoid.family

Source: `+qellipsoid/family.m`.

```text
FAMILY Define a correlated ellipsoid of scalar quaternion polynomials.

   Syntax
     F = qellipsoid.family(P0,{G1,...,Gd},Name,Value,...)
     F = qellipsoid.family(P0,'Factor',B,Name,Value,...)
     F = qellipsoid.family(P0,'Shape',Sigma,Name,Value,...)

   Inputs and options
   P0 and Gj are scalar quaternion polynomial coefficient data in ascending
   powers. B is a finite real 4*(grade+1)-by-d factor. Sigma is its
   unit-budget symmetric PSD shape. Complete options and the distinction
   between physical and synthetic coordinates are described below.

   Description
  F=qellipsoid.family(P0,{G1,...,Gd},'Weight',W,'Radius',r) means
      P(theta)=P0+sum_j theta(j)*Gj,  theta'*W*theta <= r^2,
  with REAL shared parameters theta and a real SPD metric W. Defaults:
  W=eye(d), r=1. Rank-deficient and redundant generators are allowed.

  F=qellipsoid.family(P0,'Factor',B,...) instead uses vec(delta q)=B*xi,
  norm(xi)<=r. B has four rows per ascending coefficient. Its real
  coordinates remain the supplied factor coordinates.
  F=qellipsoid.family(P0,'Shape',Sigma,...) uses Sigma=B*B'. Sigma is a
  real symmetric PSD coefficient shape, including singular shapes. A
  synthesized factor does NOT identify original physical parameters.

  P0,Gj are ascending real/complex coefficient vectors, explicit scalar
  structs a,b,c,d, or coefficient cells. MathWorks quaternion inputs use
  the public qstab.polycomponents adapter when available. Raw 4-by-N
  component arrays are not guessed; put their rows in a,b,c,d fields.

  Options: Radius=1, Grade=[] (pad only), Variable='s', Weight=[],
  ParameterNames={}, Tolerance=1e-12, RepairPSD=false. Variable must be
  's' in this public release. ParameterNames is a cell vector of nonempty
  character rows, one per real coordinate. Weight is only
  valid with generators. RepairPSD is only valid for a Shape: it permits
  symmetrization and clipping negative eigenvalues whose size is at most
  Tolerance times the shape norm; every correction is reported. Without
  that explicit option even tiny negative eigenvalues are rejected.

  F.center is 4-by-(grade+1), F.factor is the whitened real factor B,
  F.generator is the original H (or supplied/synthesized factor), and
  theta=F.parameterMap*xi when original coordinates are known. With
  W=R'*R the factor is H/R; no explicit inverse of W is formed.
  A separate actual nominal degree, uncertaintyDegree and declared grade
  are retained. The constructor performs no stability test. Analysis of
  the paper's fixed-degree radius requires a stable nonconstant nominal
  polynomial and uncertaintyDegree<=degree.

  Example: one shared real calibration error, not independent intervals:
    F=qellipsoid.family([1 2 1],{[1i 1]},'Radius',0.5);
    E=qellipsoid.valueellipsoid(F,1,[1;0;0]);

   Outputs
   F is an ordinary validated coefficient-family structure. Main fields are
   center, generator, factor, weight, parameterMap, parameterMetricFactor,
   radius, grade, degree, uncertaintyDegree, parameterNames and definition.
   It contains no custom objects and no stability decision.

   Examples
     F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
         'Weight',[2 .25;.25 1],'Radius',.25);
     [P,Info] = qellipsoid.member(F,[.1;-.05]);

   See also qellipsoid.member, qellipsoid.sample, qellipsoid.valueellipsoid.
```


## qellipsoid.member

Source: `+qellipsoid/member.m`.

```text
MEMBER Form one member of a correlated quaternion polynomial ellipsoid.

   Syntax
     [P,Info] = qellipsoid.member(F,x,Name,Value,...)

   Inputs and options
   F is a complete family; x is one finite real vector of length
   F.parameterDimension. Options: Coordinates='auto' ('original' or
   'whitened'), AllowOutside=false, Tolerance=1e-10. Original coordinates
   require a supplied generator or factor definition.

   Description
  [P,I]=qellipsoid.member(F,X) returns ordinary a,b,c,d coefficient
  arrays. X is one real column of original generator parameters, or the
  supplied Factor coordinates. For a Shape input it is a column in the
  synthesized whitened factor coordinates, with no physical labels.

  'Coordinates','whitened' always interprets X as xi, norm(xi)<=Radius.
  'Coordinates','original' uses theta'*Weight*theta<=Radius^2 and is not
  available when the original parameterization was not supplied.
  Default 'auto' follows the first paragraph. 'AllowOutside',true forms
  a member of the associated homothetic law outside the operating budget
  while reporting I.admissible=false. It never silently enlarges F.
  'Tolerance' defaults to 1e-10 for floating-point membership checks.

   Outputs
   P is a scalar ordinary a,b,c,d coefficient structure. Info contains
   coefficientComponents, originalParameters, whitenedParameters,
   coordinates, parameterMeaning, cost, radius, admissible and
   parameterConsistencyResidual. A rejected budget throws an error unless
   AllowOutside=true.

   Examples
     F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
         'Weight',[2 .25;.25 1],'Radius',.25);
     [P,Info] = qellipsoid.member(F,[.1;-.05]);
     % P = 0.95 + 0.1*i + 2.1*s + s^2; cost = sqrt(.02).

   See also qellipsoid.family, qellipsoid.sample, qellipsoid.contact.
```


## qellipsoid.noisebounds

Source: `+qellipsoid/noisebounds.m`.

```text
NOISEBOUNDS Conditional radius bounds from a uniform shape-error bound.

   Syntax
     [R,Info] = qellipsoid.noisebounds(S,rhoBounds,kappa)

   Inputs and options
   S is a recovered field with a specified normalized observation
   NoiseBound. rhoBounds is [lower upper] of GLOBAL absolute radii (or a
   structure with lower and upper). kappa is an externally justified uniform
   positive lower bound for the normalized field. No options.

   Description
  [R,INFO] = qellipsoid.noisebounds(S,[LOWER UPPER],KAPPA) transforms
  supplied GLOBAL bounds on rho(C), the stability radius of the field C
  reconstructed in S, into conditional bounds for an underlying family.
  rhoBounds may instead be a scalar structure with fields lower and upper.
  LOWER and UPPER are absolute radii, not squared radii or budget factors.

  The caller must establish ALL of the following outside this function:
    1. Each normalized observation differs by at most S.noiseBound in
       Frobenius norm from one common physical degree-m coefficient family.
    2. C(phi,u) >= KAPPA*eye(4) for EVERY phi in [0,pi] and u on S^2,
       where C is the degree-m normalized field returned by shape.
    3. LOWER <= rho(C) <= UPPER for the intended strictly stable nominal
       polynomial, with the appropriate nominal-degree normalization.
  A grid minimum of eigenvalues does not establish condition 2. A local
  numerical contact search alone does not establish a positive LOWER.

  With delta=S.errorBound.delta and KAPPA>delta, the transformation is
      R.lower = LOWER/sqrt(1+delta/KAPPA);
      R.upper = UPPER/sqrt(1-delta/KAPPA).
  The bound delta is 2*B_m*S.noiseBound for m>=1, and S.noiseBound for m=0.
  If nominal degree n>m, both shape fields acquire the same factor
  cos(phi/2)^(2*(n-m)); the relative comparison remains valid. rho(C)
  must still have been computed using that nominal-degree convention.

  This function checks data types and algebraic applicability only. It
  does NOT verify any global assumption or perform a stability search.
  All arithmetic is double; roundoff and directed interval enclosures
  are not included. R.status='conditional'; R.isCertificate=false.

  Example (the analytic unit-ball example from the manuscript):
    X=qellipsoid.example('unitball');
    [K,D]=qellipsoid.observe(X.family);
    S=qellipsoid.recover(D,K,'NoiseBound',1e-3);
    R=qellipsoid.noisebounds(S,[1 1]/sqrt(3),3/4);
    % R.lower^2 ~= 375/1136; R.upper^2 ~= 375/1114.
    % The radius and global floor in this example are analytic inputs.


   Outputs
   R.lower and R.upper are conditional numerical radius bounds. R.status is
   conditional and isCertificate is false. Info records the transformation
   and hypotheses. Input validation does not establish a common physical
   family, a uniform eigenvalue floor or a global radius bracket.

   Examples
     X = qellipsoid.example('unitball');
     [K,D] = qellipsoid.observe(X.family);
     S = qellipsoid.recover(D,K,'NoiseBound',1e-3);
     R = qellipsoid.noisebounds(S,[1 1]/sqrt(3),3/4);

   See also qellipsoid.recover, qellipsoid.shape, qellipsoid.stabilityradius.
```


## qellipsoid.observe

Source: `+qellipsoid/observe.m`.

```text
OBSERVE Complete unit-budget value shapes at a canonical finite design.

   Syntax
     [K,D] = qellipsoid.observe(F)
     [K,D] = qellipsoid.observe(F,D)

   Inputs and options
   F is a coefficient family. D is an optional canonical design whose degree
   covers F.uncertaintyDegree; absent or empty D selects the smallest
   suitable design. There are no name/value options.

   Description
  [K,D] = qellipsoid.observe(F) uses design(F.uncertaintyDegree).
  [K,D] = qellipsoid.observe(F,D) uses the supplied canonical design.
  K is 4-by-4-by-D.siteCount and is NOT frequency-normalized. F.radius
  does not multiply K: observations describe the unit-budget shape.
  D.degree must be at least the highest uncertain coefficient degree.

   Outputs
   K is 4-by-4-by-D.siteCount and stores complete UNNORMALIZED unit-budget
   shapes. F.radius does not scale K. D is the actual canonical design used.

   Examples
     X = qellipsoid.example('feedback');
     [K,D] = qellipsoid.observe(X.family);
     [S,Info] = qellipsoid.recover(D,K);

   See also qellipsoid.design, qellipsoid.recover, qellipsoid.valueellipsoid.
```


## qellipsoid.recover

Source: `+qellipsoid/recover.m`.

```text
RECOVER Reconstruct the imaginary-boundary field from complete value shapes.

   Syntax
     [S,Info] = qellipsoid.recover(D,K,Name,Value,...)

   Inputs and options
   D is a canonical design; K is its finite real 4-by-4-by-D.siteCount
   array. Options: Normalized=false, NoiseBound=0, Lift=[], Tolerance=1e-10,
   CheckRank=false. NoiseBound always refers to EACH NORMALIZED Frobenius
   observation error. Lift, if supplied, is a PSD coefficient shape.
   Optional rank construction supports degree <= 8.

   Description
  [S,INFO] = qellipsoid.recover(D,K) uses the canonical design D and the
  4-by-4-by-D.siteCount array K of UNNORMALIZED unit-budget shape matrices.
  It applies the tetrahedral scalar/radial interpolation and tangent
  least-squares fit, then signed-frequency trigonometric interpolation.
  S describes a boundary field, NOT the unique original coefficient family.

  Options (complete, nonduplicated name/value pairs):
    Normalized false  Set true for K/(1+omega^2)^D.degree input matrices.
    NoiseBound 0      Bound e on EACH NORMALIZED input Frobenius error.
    Lift       []     Optional PSD coefficient matrix, size 4*(m+1).
    Tolerance  1e-10  Floating-point symmetry/consistency/lift tolerance.
    CheckRank  false  Compute rank of the explicit observation map (m<=8).

  INFO.consistent checks the 6*m+9 independent linear conditions for m>=1.
  The observable dimension is 34*m+1. For m=0 these are 0 and 10.
  Linear inconsistency or indefinite input matrices are reported, not
  silently repaired. Symmetry differences within Tolerance are averaged
  and recorded. Tangent least squares can change samples even at a node.
  There is no eigenvalue clipping or automatic PSD-lift optimization.

  With no Lift, physical realizability is 'notChecked', even if every K
  is PSD and INFO.consistent is true. Lift checks reproduce observations
  within Tolerance; NoiseBound does not relax that check. A verified Lift
  is only a selected coefficient realization and is checked in floating
  point. It does not identify a supplier's original physical parameters.

  For m>=1 the theoretical observation-error bound is
      delta=2*(1+2*sum(1./(2*(1:m)-1)))*NoiseBound.
  For m=0 delta=NoiseBound. This assumes one underlying physical family
  within the specified observation error, and excludes floating roundoff.
  INFO.isCertificate is false. Use shape(...,'Normalized',true) at infinity.


   Outputs
   S is a boundary-field representation, not a unique coefficient family.
   Info.consistency and S.linearConsistency record the linear tests.
   Info.physicality, Info.lift and Info.errorBound separately retain lift
   checks and observation-error assumptions.
   Info.isCertificate=false. Even positive samples with satisfied linear
   identities need not have a physical PSD coefficient lift.

   Examples
     X = qellipsoid.example('feedback');
     [S,Info] = qellipsoid.recover(X.design,X.observations);
     K = qellipsoid.shape(S,.7,[1;0;0]);

   See also qellipsoid.design, qellipsoid.observe, qellipsoid.shape, qellipsoid.noisebounds.
```


## qellipsoid.robuststable

Source: `+qellipsoid/robuststable.m`.

```text
ROBUSTSTABLE Test the operating radius of a coefficient ellipsoid.

   Syntax
     [tf,Info] = qellipsoid.robuststable(F,Name,Value,...)

   Inputs and options
   F is a complete coefficient family; shape-only input is not accepted. All
   stabilityradius options apply with identical defaults: Method=auto,
   AbsTol=1e-5, RelTol=1e-4, Tolerance=1e-10, MaxTime=30,
   MaxEvaluations=6000, NumFrequencies=25, NumDirections=26, RefineStarts=8,
   UseBallBound=true, BoundMaxCells=1024.

   Description
  [TF,I]=qellipsoid.robuststable(F,...) calls stabilityradius with the same
  options. TF is 1 for a sufficient stable result, 0 for an admissible
  numerical boundary/degree-loss witness, and NaN when unresolved.
  These double-precision decisions retain the assurance of the computed
  bounds. I.isCertificate is false; inspect I.assurance and I.radiusReport.
  The closed family at its exact first contact is not strictly Hurwitz
  with preserved degree. A reconstructed shape alone does not identify a
  coefficient family and is not accepted by this operating-budget routine.

   Outputs
   tf is 1 (sufficient numerical stable result), 0 (nominal instability or a
   checked admissible first-loss witness), or NaN (unresolved).
   Info.radiusReport retains the complete radius result. Info.witness is
   only the admissible witness accepted by the decision, not an arbitrary
   searched contact.

   Examples
     F = qellipsoid.family([1 1],{1},'Radius',.25);
     [tf,Info] = qellipsoid.robuststable(F);
     assert(tf==1);

   See also qellipsoid.stabilityradius, qellipsoid.contact, qellipsoid.articlecertificate.
```


## qellipsoid.sample

Source: `+qellipsoid/sample.m`.

```text
SAMPLE Reproducible samples of the joint whitened parameter ball.

   Syntax
     [P,Info] = qellipsoid.sample(F,count,Name,Value,...)
     [P,Info] = qellipsoid.sample(F)

   Inputs and options
   F is a complete family. count is a nonnegative integer (default 20).
   Options: Seed=0, an integer from 0 to 2^32-1; Boundary=false. Pass count
   explicitly before name/value options.

   Description
  [P,I]=qellipsoid.sample(F,COUNT,'Seed',0,'Boundary',false) returns a
  cell vector of ordinary a,b,c,d polynomial structs. I holds the real
  whitened and original parameter columns and coefficient components.
  The default distribution is uniform in the d-dimensional whitened
  BALL; Boundary=true samples its sphere. With redundant generators
  this pushforward is not uniform volume on the coefficient ellipsoid.

  The caller's RNG state is restored on return or error. This uses a
  temporary local seeded sequence and never proves robust stability.
  Zero-dimensional or zero-radius models return the nominal member.

   Outputs
   P is a 1-by-count cell array of ordinary polynomial structures.
   Info.whitenedParameters is d-by-count; originalParameters contains known
   original coordinates; coefficientComponents is 4-by-(grade+1)-by-count.
   Info records seed, distribution and boundary. The caller RNG state is
   restored.

   Examples
     F = qellipsoid.family([1 2 1],{[1i 1],1},'Radius',.25);
     [P,Info] = qellipsoid.sample(F,20,'Seed',7);
     P{1}

   See also qellipsoid.family, qellipsoid.member.
```


## qellipsoid.shape

Source: `+qellipsoid/shape.m`.

```text
SHAPE Evaluate a reconstructed unit-budget value-ellipsoid shape.

   Syntax
     [K,Info] = qellipsoid.shape(S,omega,u)
     [K,Info] = qellipsoid.shape(S,omega,u,'Normalized',true)

   Inputs and options
   S is a field from recover. omega is real and nonnegative; Inf is allowed
   only with Normalized=true. u is a real unit 3-vector or pure unit
   4-vector. The only name/value option is Normalized=false.

   Description
  K = qellipsoid.shape(S,OMEGA,U) returns the unnormalized 4-by-4 shape
  at frequency OMEGA>=0 and pure unit polarization U (real 3-vector or
  pure real 4-vector). S is returned by qellipsoid.recover.
  K = qellipsoid.shape(...,'Normalized',true) returns
      K/(1+OMEGA^2)^S.degree.
  OMEGA=Inf is allowed only in normalized mode and evaluates the closed
  endpoint phi=pi. The degree here is the UNCERTAINTY degree m. A nominal
  polynomial of degree n uses an extra cos(phi/2)^(2*(n-m)) factor.

  [K,INFO] includes local PSD diagnostics and the uniform observation-error
  bound in the units of K. No eigenvalue clipping is applied: noisy or
  nonphysical observations can reconstruct indefinite matrices. Positivity
  at one query is not proof of global physical realizability.
  Original coefficients and physical parameter witnesses are not recovered.
  All arithmetic is double; INFO.isCertificate is false.

   Outputs
   K is the real symmetric 4-by-4 unit-budget shape. Info includes
   minimumEigenvalue, isPSD, consistent, physicality, normalized,
   normalizationDegree and
   uniformObservationError. No clipping, global positivity proof or original
   coefficient witness is implied.

   Examples
     X = qellipsoid.example('feedback');
     S = qellipsoid.recover(X.design,X.observations);
     [K,Info] = qellipsoid.shape(S,Inf,[1;0;0],'Normalized',true);

   See also qellipsoid.recover, qellipsoid.valueellipsoid, qellipsoid.noisebounds.
```


## qellipsoid.stabilityradius

Source: `+qellipsoid/stabilityradius.m`.

```text
STABILITYRADIUS First fixed-degree Hurwitz loss of an ellipsoidal family.

   Syntax
     [bounds,Info] = qellipsoid.stabilityradius(F,Name,Value,...)
     [bounds,Info] = qellipsoid.stabilityradius(P0,S,Name,Value,...)

   Inputs and options
   F is a complete coefficient family; alternatively P0 is a nominal
   polynomial and S a recovered boundary field. Require a strictly Hurwitz
   nominal of actual degree n>=1 and uncertain degree m<=n. The complete
   search options/defaults are listed below. Public qstab.isstable is
   required; qstab.ballradius is used when requested and available.

   Description
  [BOUNDS,I] = qellipsoid.stabilityradius(F) uses a qellipsoid.family.
  [BOUNDS,I] = qellipsoid.stabilityradius(P0,S) uses a nominal polynomial
  and a qellipsoid.recover boundary-shape description. S without a checked
  lift has conditional physical meaning; it does not identify a coefficient
  family or original physical parameters.
  A nonzero observation NoiseBound or failed linear consistency is rejected;
  use the separate recovery/noise diagnostics for observation uncertainty.

  BOUNDS=[lower upper] is the ABSOLUTE unit-shape budget r*, not a multiple
  of F.radius. The output must be read with I.status and I.assurance.
  General anisotropic upper values are feasible contacts checked in double
  precision. Lower values use sufficient GLOBAL bounds, never a grid
  minimum. These are numerical bounds, NOT outward-rounded proof intervals.
  I.isCertificate=false. qellipsoid.articlecertificate supplies separately
  identified analytic template certificates.

  Options (complete, case-insensitive names):
    Method          'auto' ('search' suppresses closed-form shortcuts;
                    'isotropic' requires an isotropic coefficient shape)
    AbsTol          1e-5       target numerical bracket width contribution
    RelTol          1e-4       target relative bracket width contribution
    Tolerance       1e-10      rank/range/residual decision tolerance
    MaxTime         30         seconds, cooperatively checked between calls
    MaxEvaluations  6000       contact evaluations (qstab bound has own cap)
    NumFrequencies  25         initial compactified frequency grid
    NumDirections   26         deterministic sphere directions, including axes
    RefineStarts    8          local refinements, not a global certificate
    UseBallBound    true       use public qstab.ballradius global lower bound
    BoundMaxCells   1024       qstab bound cell budget

  Only continuous-time scalar polynomials with stable nominal actual degree
  n>=1 and uncertain degree m<=n are covered. Leading cancellation is
  handled explicitly and reported as degreeLoss. Failure to find a contact
  does NOT imply an infinite radius. The routines require public qstab for
  nominal stability and, when selected, the coefficient-ball bound.


   Outputs
   bounds=[lower upper] are absolute numerical first-loss budgets. Info
   contains status, assurance, isCertificate=false, witness/scope,
   frequency, direction, limitingEvent, lowerSource, upperSource,
   termination, evaluations, nominal and options. A finite grid minimum
   never supplies a lower bound. Read conditionalOnPhysicalRealizability for
   field input.

   Examples
     X = qellipsoid.example('unitball');
     [bounds,Info] = qellipsoid.stabilityradius(X.family);
     Info.status
     % The separate analytic reference is 1/sqrt(3).

   See also qellipsoid.contact, qellipsoid.robuststable, qellipsoid.articlecertificate.
```


## qellipsoid.valueellipsoid

Source: `+qellipsoid/valueellipsoid.m`.

```text
VALUEELLIPSOID Right-evaluation geometry in a specified polarization.

   Syntax
     [E,Info] = qellipsoid.valueellipsoid(F,omega,u,Name,Value,...)

   Inputs and options
   F is a complete family from qellipsoid.family. omega is finite, real and
   nonnegative. u is a real unit 3-vector or a pure unit 4-vector. Options:
   Normalized=false;
   NormalizationDegree=max(F.degree,F.uncertaintyDegree,0); Tolerance=1e-10
   for rank diagnostics.

   Description
  [E,I]=qellipsoid.valueellipsoid(F,OMEGA,U) returns the centre and full
  four-dimensional ellipsoid at lambda=OMEGA*U. OMEGA is a finite
  nonnegative scalar; U is a real unit three-vector or pure real four-
  vector in the Hamilton basis. Its sign is preserved.

  E.centerComponents is vec(P0_r(lambda)); E.factor=E_lambda*B;
  E.unitShape=E.factor*E.factor' is for UNIT parameter budget;
  E.shape=F.radius^2*E.unitShape is the operating ellipsoid's shape.
  Neither shape is a norm-polynomial value or a covariance assumption.

  'Normalized',true applies a common factor
  (1+OMEGA^2)^(-NormalizationDegree/2) to centre and generator; default
  NormalizationDegree=max(F.degree,F.uncertaintyDegree,0). Use this at
  large frequency. Extra zero Grade padding does not change it. The matrix
  shape then has the square of this factor. NormalizationDegree must
  cover the active nominal and uncertain powers, not merely one of them.

  E is an ordinary struct of real arrays. Singular ellipsoids are kept
  singular. This call performs no robust-stability decision.

   Outputs
   E.centerComponents is a real 4-by-1 column; E.factor is the 4-by-d unit-budget
   image factor; E.unitShape and E.shape are unit-budget and operating
   4-by-4 shapes. Info reports singularValues, rank, rankTolerance,
   normalization and numerical assurance. A shape is geometric and implies
   no probability model.

   Examples
     F = qellipsoid.family([1 2 1],{[1i 1],1});
     [E,Info] = qellipsoid.valueellipsoid(F,1,[1;0;0]);
     E.unitShape

   See also qellipsoid.contact, qellipsoid.observe, qellipsoid.shape.
```


# Administrative and diagnostic reference


## export_qellipsoid_paper_results

Source: `export_qellipsoid_paper_results.m`.

```text
EXPORT_QELLIPSOID_PAPER_RESULTS Re-export a saved article run without solving.

  Syntax
    E = export_qellipsoid_paper_results(matPath)
    [E,R] = export_qellipsoid_paper_results(matPath,Name,Value,...)

  Inputs and options
  matPath is an existing paper-run MAT path; OutputDir is the only
  name/value option. No solver or model inputs are accepted.

  Outputs
  E is the new export receipt and R is the unchanged saved report.

  Description
  E=EXPORT_QELLIPSOID_PAPER_RESULTS(MATPATH) reads the numerical checkpoint
  written by RUN_QELLIPSOID_PAPER or RUN_QELLIPSOID_TOOLBOX_PAPER and creates
  a fresh result directory and ZIP. [E,R]=... also returns the original
  saved ordinary report, without changing its package, status or manifest.

  Name-value option:
    OutputDir  ''  Default is MATPATH's directory followed by _reexport;
                   an existing name gains a timestamp and counter. An
                   explicit directory must be empty or not yet exist.

  The source MAT is copied byte-for-byte; it is never resaved. CSV, tagged
  JSON and text are regenerated solely from its stored values. PNG/PDF
  files are copied from beside MATPATH, falling back to their recorded
  locations. No solver, contact calculation, plot rendering, class import
  or random sampling is performed. Keep stored images beside the MAT when
  moving a run. Missing requested plot files give E.ok=false and a partial
  diagnostic ZIP when the remaining files can be written.

  E.status='EXPORTED_SAVED_PAPER_RESULTS' indicates a complete export.
  E.files gives the new MAT, JSON, text, CSV, plot and ZIP paths.
  E.sourcePackage and E.sourceStatus describe the saved experiment;
  E.exporter separately identifies this export utility's installation.
  E.sourceMatSha256 identifies the original checkpoint. The original R
  may contain historical output paths; E.files identifies the new copies.
  A successful export says nothing new about the numerical result R.ok.

  Example (create a small saved run, then re-export its stored values):
    R = run_qellipsoid_paper('E01','Plots',false,'OutputDir',tempname);
    assert(R.ok && R.export.ok);
    E = export_qellipsoid_paper_results(R.files.mat,'OutputDir',tempname);
    assert(E.ok); disp(E.files.zip);

  See also run_qellipsoid_paper, export_qellipsoid_results,
      export_qellipsoid_toolbox_paper_results.
```


## export_qellipsoid_results

Source: `export_qellipsoid_results.m`.

```text
EXPORT_QELLIPSOID_RESULTS Export a saved public report without recomputation.

  Syntax
    E = export_qellipsoid_results()
    E = export_qellipsoid_results(matFile,Name,Value,...)

  Inputs and options
  matFile is an existing saved public-run MAT path. Defaults and
  supported name/value options are listed below.

  Outputs
  E is the export receipt; it does not replace the original numerical R.

  Description
   E=EXPORT_QELLIPSOID_RESULTS() reads this package's
   qellipsoid_test_results/qellipsoid_report.mat.
   E=EXPORT_QELLIPSOID_RESULTS(MATFILE,Name,Value,...) uses the specified
   saved scalar R with schema qellipsoid.public-run.1. The source may be an
   older rc.1 checkpoint left by the former MATLAB complex-JSON error.

   Name-value options and defaults:
     OutputDir  directory containing MATFILE
                Existing or new result directory. Generated named JSON,
                text, CSV, export receipt and ZIP can be replaced. Unrelated
                files in that directory are excluded from the new archive.
     Verbose    true  Print export status, paths and diagnostics.
   A missing or malformed MAT report raises an input error; the function
   never falls back to recalculating a model or rerunning a test suite.

   The source MAT is preserved byte-for-byte, including when exporting in
   place. Stored curve numbers regenerate CSV. Previously saved PNG/PDF
   files are copied; they are not rerendered. JSON preserves complex and
   nonfinite values through the package's tagged numerical representation.
   The original package, runtime, status and sourceManifest remain those of
   the saved experiment. Current exporter identity is kept separately in
   qellipsoid_export.json. No stability, article, sampling or plot calculation
   is performed and no user classes are initialized or cleared.

   E.ok and E.status concern EXPORT completeness only. A complete export has
   status EXPORTED_SAVED_RESULTS; a recoverable missing asset or JSON error
   has EXPORTED_WITH_ERRORS and a diagnostic ZIP containing available files.
   E.numericalRunOK and E.numericalStatus retain the original numerical
   outcome. Export success cannot make a failed experiment pass.
   E.files gives MAT, JSON, text, export-receipt and ZIP paths;
   E.archiveEntries lists the actual intended archive contents. Inspect
   E.jsonWritten, E.missingAssets and E.errors when E.ok is false.
   E.sourceMatSHA256 identifies the input; E.exporter and exportRuntime
   identify the exporting installation. recomputedNumerics is false.

   A ZIP creation/move failure raises qellipsoid:export:Archive while leaving
   the source MAT and individual report files available. The archive is built
   fresh so obsolete entries from a previous ZIP do not survive. Ordinary
   finite integer double vectors may follow JSON row/column conventions;
   the unchanged MAT is authoritative for exact native layout.

   Example (after RUN_QELLIPSOID_PUBLIC saved its default checkpoint):
     root = fileparts(which('run_qellipsoid_public'));
     matFile = fullfile(root,'qellipsoid_test_results','qellipsoid_report.mat');
     assert(isfile(matFile),'First supply an existing numerical checkpoint.');
     E = export_qellipsoid_results(matFile,'OutputDir',tempname);
     assert(E.ok); disp(E.numericalStatus); disp(E.files.zip);

   See also run_qellipsoid_public, test_qellipsoid_export,
       test_qellipsoid_json, export_qellipsoid_paper_results.
```


## qellipsoid_check_installation

Source: `qellipsoid_check_installation.m`.

```text
QELLIPSOID_CHECK_INSTALLATION Inspect public installation and dependencies.

  Syntax
    I = qellipsoid_check_installation()

  Inputs and options
  No input arguments or name/value options.

  Outputs
  I is the inspection structure described below.

  Description
   I=QELLIPSOID_CHECK_INSTALLATION() returns a diagnostic structure.
   QELLIPSOID_CHECK_INSTALLATION without an output prints the version,
   package directory and stability-dependency status. There are no inputs
   or name-value options. Add the package root to the path first.

   I.geometryReady checks the presence of the principal qellipsoid entry
   points. I.stabilityReady checks public qstab.isstable and qstab.ballradius.
   I.qstabVersion and I.qstabPath identify the selected qstab installation;
   I.expectedQstab describes the tested dependency baseline. I.root,
   I.version and I.isOctave describe this package and runtime.

   I.personalClassesVisible reports whether qpol or mquaternion is visible;
   I.personalClassPaths lists the resolved constructors. Their presence is
   reported without removing or changing any path. Use the user's PUBLIC
   startup for an isolated public acceptance run. This inspection does not
   construct native objects, run numerical tests, prove compatibility of all
   dependency functions or verify byte-for-byte package integrity.

   Examples:
     qellipsoid_setup;
     I=qellipsoid_check_installation();
     assert(I.geometryReady && I.stabilityReady);
     disp(I.qstabPath);

   See also qellipsoid_setup, qellipsoid.about, run_qellipsoid_public,
       test_qellipsoid, qellipsoid_doc.
```


## qellipsoid_doc

Source: `qellipsoid_doc.m`.

```text
QELLIPSOID_DOC Open the complete offline qellipsoid public documentation.

  Syntax
    qellipsoid_doc
    qellipsoid_doc('pdf')
    files = qellipsoid_doc(format)

  Description
  A call without an output opens the chosen manual in the system viewer.
  A call with an output returns ordinary paths WITHOUT opening a viewer.
  No setup, numerical analysis, custom-help indexing or path change runs.

  Input
  format is 'html' (default) or 'pdf', case-insensitive, supplied as a
  character row or scalar string. No other options are supported.

  Output
  files.root is the documentation directory; files.packageRoot is the
  installation root, and files.html, files.pdf and files.source identify
  the HTML, PDF and editable Markdown editions. files.selected follows
  format. The selected file must exist in the installed distribution.

  Examples
    files = qellipsoid_doc;
    assert(isfile(files.pdf));
    qellipsoid_doc('pdf')

  See also help, doc, web, builddocsearchdb.
```


## qellipsoid_setup

Source: `qellipsoid_setup.m`.

```text
QELLIPSOID_SETUP Connect the public package, examples and documentation.

   Syntax
     installInfo = qellipsoid_setup()
     qellipsoid_setup

   Inputs and options
   No arguments or options. Add the package root to the path first, or
   select it as the Current Folder. Public qstab is installed separately;
   add its src folder for stabilityradius and robuststable.

   Description
   Connects this root, examples, docs and (when present) paper for the
   current session. It does not recursively add docs/examples or
   examples/paper: use RUN with their full paths to execute those scripts.
   No custom quaternion or polynomial class is required.
   Reconnect the package from the existing PUBLIC startup branch after a
   restart. This function does not edit startup or call SAVEPATH.

   Outputs
   installInfo is the report from QELLIPSOID_CHECK_INSTALLATION.
   geometryReady describes the main public geometry entrypoints;
   stabilityReady describes the public qstab dependency. With no output,
   the selected root and readiness flags are printed.

   Example (once this function is on the path)
     installInfo = qellipsoid_setup();
     assert(installInfo.geometryReady);
     catalogue = run_qellipsoid_paper();
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P01.m'));

   See also qellipsoid_check_installation, run_qellipsoid_public,
       run_qellipsoid_paper, qellipsoid_doc.
```


## run_qellipsoid_article

Source: `run_qellipsoid_article.m`.

```text
RUN_QELLIPSOID_ARTICLE Reproduce the article's four-channel feedback example.

  Syntax
    A = run_qellipsoid_article(Name,Value,...)

  Inputs and options
  No positional arguments. Name/value defaults are listed below.

  Outputs
  A is the focused feedback report; this runner creates no MAT or ZIP.

  Description
   A=RUN_QELLIPSOID_ARTICLE() performs the legacy feedback study in memory.
   A=RUN_QELLIPSOID_ARTICLE(Name,Value,...) controls output and search time.
   With no output, the function prints numerical errors, radius bounds,
   reference values and the overall check result.

   This focused runner checks the literal five-matrix 4K table from qB04 TAC
   v4, reconstructs shapes at unused frequencies and polarizations including
   the normalized infinite endpoint, searches both the coefficient family
   and recovered boundary field, reconstructs the explicit physical gain
   witness, and compares the i- and j-direction contact curves. For ALL
   article examples, figures and appendix exercises use RUN_QELLIPSOID_PAPER.

   Name-value options and defaults:
     OutputDir  ''     No files by default. A nonempty directory receives
                      article_contact_curves.csv; the directory is created
                      if absent. Existing named output files are replaced.
     Plots      false  If true, also write a PNG/PDF contact-curve figure.
                      A nonempty OutputDir is required. Only the figure
                      created by this call is closed afterward.
     MaxTime    12     Cooperative seconds per general radius-search call.
                      Both family and recovered-field searches use it.
   Public qstab is required. Inputs are ordinary component arrays; no
   personal polynomial classes or Symbolic Math Toolbox are needed.

   A.familyBounds and A.fieldBounds are floating-point numerical brackets;
   their complete diagnostics are A.familyRadius and A.fieldRadius.
   A.analyticReference, A.analyticBounds and A.certificate separately retain
   the manuscript formula and its narrow canonical-template enclosure.
   A.numericWitness, A.explicitGainWitness, A.explicitGainBudget and the
   residual fields allow independent inspection of the physical gains.
   A.curves is 121-by-5, with columns named by A.curveColumns.

   A.numericChecksPassed reports the numerical comparisons;
   A.requestedPlotsPassed reports requested figure creation. A.ok requires
   both. A.plotStatus is notRequested, created or failed; plotMessage records
   a rendering error. A.validationStatus distinguishes native MATLAB from
   an auxiliary Octave run; it must be read with A.ok. This runner does not
   create a report MAT or ZIP. A generic search or finite curve is not an
   exact global certificate, and a reconstructed field does not identify
   the supplier's original coefficient parameters.

   Example:
     A=run_qellipsoid_article('OutputDir',fullfile(tempdir,'qell_feedback'), ...
         'Plots',true,'MaxTime',12);
     assert(A.ok); disp(A.familyBounds); disp(A.analyticReference.radius);

   See also run_qellipsoid_paper, run_qellipsoid_public,
       qellipsoid.example, qellipsoid.articlecertificate,
       qellipsoid.stabilityradius.
```


## run_qellipsoid_paper

Source: `run_qellipsoid_paper.m`.

```text
RUN_QELLIPSOID_PAPER Run the complete numerical examples of qB04 TAC v4.

  Syntax
    catalogue = run_qellipsoid_paper()
    R = run_qellipsoid_paper(selection,Name,Value,...)
    [R,Objects] = run_qellipsoid_paper(selection,Name,Value,...)

  Inputs and options
  selection is 'all', one E01--E10 identifier, or a cell vector of them.
  Omit it (or use 'list'/'catalogue') for the catalogue; no catalogue
  options are allowed. Name/value defaults for runs are listed below.

  Outputs
  R is the catalogue or ordinary case report. In this public launcher,
  Objects is an empty struct array; it contains no native object views.

  Description
  CATALOGUE=RUN_QELLIPSOID_PAPER() lists E01--E10 without running a case
  or writing a file. R=RUN_QELLIPSOID_PAPER('all') runs all ten cases.
  R=RUN_QELLIPSOID_PAPER('E06') runs one case; a cell row of identifiers
  selects several cases in the stated order. Identifiers are case-insensitive.

  The source is Robust Hurwitz Stability of Quaternionic Polynomial
  Families from Finitely Many Value Ellipsoids, qB04_TAC_v4.tex. R.source
  records its SHA-256, section labels and case coverage. The macro covers
  the three figures, the literal feedback table, the isotropic quadratic,
  invisible correlations, the noisy-radius example and the discontinuity
  example. Two appendix cases check the sharp error-amplification factors.

  Name-value options (complete, nonduplicated pairs):
    OutputDir  ''     Default: qellipsoid_paper_results beside this file.
    Plots      true   Save the requested case figures as PNG and PDF.
    Export     true   Save ordinary reports as MAT, tagged JSON and text,
                     per-case numeric CSV files and a results ZIP.
    MaxTime    12     Positive cooperative time budget in seconds for each
                     generic radius search. It is not a certified cutoff.
    Verbose    true   Print one result line per case and the final status.
  Plots=true requires Export=true. Use both false for an in-memory run.
  An explicitly supplied OutputDir must be empty or new. The default
  gains a timestamp and counter on repeated runs, preserving earlier files.

  R.cases contains ordinary real component data, checks, analytic
  references, computed witnesses, tables and interpretation. R.ok covers
  numerical checks and requested plots; R.export.ok is separate. A failed
  case is recorded and the remaining selected cases continue. The MAT
  checkpoint is authoritative; R.export is returned after that checkpoint.
  R.sourceManifest identifies every shipped executable; selectedCoreManifest
  and dependenciesBefore/After hash the active core and qstab sources.
  R.nativeAcceptance is false in GNU Octave. No custom classes, Symbolic
  Math Toolbox or private qstab APIs are used. Public qstab is needed for
  the two generic stability searches. Objects is always an empty struct;
  native qpol views are supplied by RUN_QELLIPSOID_TOOLBOX_PAPER instead.

  Numerical contacts and sampled curves are not global certificates.
  Analytic references are explicitly labelled, with separate exact
  bounded-integer enclosures only for the two articlecertificate models.
  No manuscript or previously saved experiment is modified.

  Examples:
    run_qellipsoid_paper()
    R=run_qellipsoid_paper('all','OutputDir',fullfile(tempdir,'qell_paper_1'));
    assert(R.ok && R.export.ok);
    C=run_qellipsoid_paper('E01','Plots',false,'Export',false);
    C.cases(1).data.positiveContact

  See also export_qellipsoid_paper_results, run_qellipsoid_article,
      run_qellipsoid_public,
      qellipsoid.example, qellipsoid.articlecertificate.
```


## run_qellipsoid_public

Source: `run_qellipsoid_public.m`.

```text
RUN_QELLIPSOID_PUBLIC Run and export the public regression acceptance study.

  Syntax
    R = run_qellipsoid_public(Name,Value,...)

  Inputs and options
  No positional arguments. Name/value defaults are listed below.

  Outputs
  R is the numerical report with a separate returned export receipt.

  Description
   R=RUN_QELLIPSOID_PUBLIC() runs the 44-case regression suite, the focused
   feedback article study and the requested plots, saves a MAT checkpoint,
   then exports tagged JSON, text, CSV, plots and a results ZIP.
   R=RUN_QELLIPSOID_PUBLIC(Name,Value,...) selects the checks and output.

   Name-value options and defaults:
     OutputDir           <package>/qellipsoid_test_results
                         Result directory, created if absent. Named results
                         from a previous run can be replaced; choose a fresh
                         directory to retain separate numerical experiments.
     Plots               true   Request the feedback study's PNG/PDF pair.
     Article             true   Run the focused RUN_QELLIPSOID_ARTICLE study.
     RequireQstab        true   Require public isstable and ballradius.
     RequireCleanPublic  true   Reject visible personal qpol/mquaternion.
     Verbose             true   Print test progress, statuses and paths.
     ArticleMaxTime      12     Cooperative seconds per article radius search.
   Plots applies only when Article=true. Article=true always requires qstab.
   RequireQstab=false permits missing stability dependencies; if they are
   available, stability tests still run. RequireCleanPublic=false permits a
   diagnostic mixed environment and marks visible personal classes in status.

   R.tests holds individual regression cases, pass/fail/skip totals and its
   own status. R.article holds the focused feedback report; articleError
   records an exception. R.installation, R.package, R.options and
   R.sourceManifest identify the selected environment and executable sources.
   R.files provides MAT, JSON, text and ZIP paths. R.export describes file
   completeness separately from the numerical checkpoint. The returned R.ok
   includes requested numerical/article checks and export success; an export
   failure sets returned R.status='EXPORT_INCOMPLETE'. The saved checkpoint
   retains its numerical status and does not contain the later R.export.

   Native success is labelled NATIVE_MATLAB_PUBLIC_OK; geometry-only and
   auxiliary Octave runs have distinct statuses. Always inspect R.tests.skipped:
   optional MathWorks quaternion support can be absent, and a geometry-only
   pass does not validate stability. This is floating-point regression
   evidence, not a proof of every general robustness theorem.

   No path reset, startup, class clearing or directory change is performed.
   Recover an existing numerical run with EXPORT_QELLIPSOID_RESULTS instead
   of repeating the solver. The complete E01--E10 article macro is separate.

   Examples:
     R=run_qellipsoid_public('Plots',true);
     assert(R.ok && R.export.ok); disp(R.files.zip);
     G=run_qellipsoid_public('RequireQstab',false,'Article',false, ...
         'Plots',false,'OutputDir',fullfile(tempdir,'qell_geometry_run'));

   See also qellipsoid_setup, qellipsoid_check_installation,
       test_qellipsoid, run_qellipsoid_article, run_qellipsoid_paper,
       export_qellipsoid_results.
```


## test_qellipsoid

Source: `test_qellipsoid.m`.

```text
TEST_QELLIPSOID Run public regression tests with independent mathematical oracles.

  Syntax
    R = test_qellipsoid(Name,Value,...)

  Inputs and options
  No positional arguments. RequireQstab and Verbose are listed below.

  Outputs
  R contains per-case outcomes, counts and the runtime-specific status.

  Description
   R=TEST_QELLIPSOID() executes the 44 registered regression cases.
   R=TEST_QELLIPSOID('RequireQstab',TF,'Verbose',TF) controls dependency
   requirements and progress output. No report files or figures are written.

   Name-value options and defaults:
     RequireQstab  true  Require public qstab.isstable and qstab.ballradius.
                        If false and these are absent, stability cases are
                        skipped. If present, stability cases still run.
     Verbose       true  Print one line per case and the final totals.
   Add this package and its selected public qstab dependency to the path
   before calling. The suite does not initialize user object classes.

   Coverage includes component inputs, weighted and singular ellipsoids,
   right-evaluation oracles, original parameter membership, RNG-preserving
   sampling, tetrahedral observations, reconstruction consistency and lifts,
   noisy fields, contacts, degree loss, robust decisions and the two exact
   article-certificate templates. MathWorks quaternion input is optional;
   its case is skipped when unavailable and in GNU Octave.

   R.cases records group, name, status, seconds, message and numeric details.
   R.passed, R.failed and R.skipped summarize the cases; R.ok means no case
   failed, not that none was skipped. R.package, R.runtime and timestamps
   identify this run. The caller's RNG, path and working directory are
   preserved. A failure is caught per case so the remaining cases continue.

   R.status distinguishes NATIVE_MATLAB_PUBLIC_OK, geometry-only MATLAB
   acceptance with stability pending, auxiliary Octave success with native
   MATLAB pending, and failures. Inspect skipped counts as well as status.
   The suite does not include article rendering, the full E01--E10 macro or
   export completeness. Use their separate runners for those checks.

   Examples:
     R=test_qellipsoid('RequireQstab',true,'Verbose',true);
     assert(R.ok && R.skipped==0);
     G=test_qellipsoid('RequireQstab',false,'Verbose',false);
     disp(G.status); disp(G.skipped);

   See also run_qellipsoid_public, run_qellipsoid_paper,
       test_qellipsoid_export, test_qellipsoid_json,
       qellipsoid_check_installation.
```


## test_qellipsoid_export

Source: `test_qellipsoid_export.m`.

```text
TEST_QELLIPSOID_EXPORT Check saved-report recovery, JSON and ZIP behavior.

  Syntax
    T = test_qellipsoid_export(Name,Value,...)

  Inputs and options
  No positional arguments. ReportFile and Verbose are listed below.

  Outputs
  T records completed export assertions. A failure raises an error.

  Description
   T=TEST_QELLIPSOID_EXPORT() validates the preserved historical report
   shipped in verification/octave/qellipsoid_report.mat.
   T=TEST_QELLIPSOID_EXPORT(Name,Value,...) selects its fixture and printing.

   Name-value options and defaults:
     ReportFile  <package>/verification/octave/qellipsoid_report.mat
                 Saved public report fixture with the expected feedback
                 curves, complex boundary diagnostics and plot assets.
     Verbose     true  Print codec checks and the export summary.
   The default fixture is historical auxiliary evidence. It is not relabelled
   as a new native numerical run. Use the shipped fixture unless deliberately
   testing another report with the same required diagnostic fields.

   The test first runs TEST_QELLIPSOID_JSON. It then verifies byte-preserving
   MAT recovery, complex values and original provenance; trailing-separator
   output paths; fresh ZIP contents without stale or unrelated entries;
   export of failed numerical records without promotion to a pass; JSON
   write failures; missing plot diagnostics; in-place recovery; invalid MAT
   rejection; and preservation of RNG, path and current directory.

   T.codec contains the serialization report, T.checks lists completed
   export checks, and T.ok is true only after all assertions pass. T.runtime,
   T.isNativeMATLAB and T.elapsed describe this export-test execution.
   A failing assertion raises an error rather than returning a partial T.
   Temporary output directories are removed with onCleanup; the original
   fixture MAT is never modified. No stability solver, article calculation,
   general numerical regression suite or plot rendering is called.

   Example:
     T=test_qellipsoid_export('Verbose',true);
     assert(T.ok && T.codec.ok);
     disp(T.checks);

   See also test_qellipsoid_json, export_qellipsoid_results,
       run_qellipsoid_public, export_qellipsoid_paper_results.
```


## test_qellipsoid_json

Source: `test_qellipsoid_json.m`.

```text
TEST_QELLIPSOID_JSON Check tagged report serialization without solving models.

  Syntax
    T = test_qellipsoid_json(Name,Value,...)

  Inputs and options
  No positional arguments. ReportFile and Verbose are listed below.

  Outputs
  T records completed serialization assertions. A failure raises an error.

  Description
   T=TEST_QELLIPSOID_JSON() executes 13 focused serialization checks.
   T=TEST_QELLIPSOID_JSON(Name,Value,...) controls the archived fixture and
   printed progress. The package root must already be on the path.

   Name-value options and defaults:
     ReportFile  <package>/verification/octave/qellipsoid_report.mat
                 Historical report containing known complex/nonfinite
                 feedback diagnostics. Use '' to omit that fixture only.
     Verbose     true  Print each completed check and final counts.

   Checks cover nested complex and nonfinite numbers, matrices and N-D
   dimensions, all supported integer classes including uint64 beyond 2^53,
   single precision, empty arrays, cells, struct arrays, sparse numeric and
   logical arrays, unsupported types with a field-path diagnostic, malformed
   tags, tiny nonzero floating values and logical orientation. The archived
   fixture must exercise the known nonreal boundaryArgument and at least
   three complex leaves. Its original MAT contents remain unchanged.

   T.ok, T.passed, T.failed and T.checks describe completed assertions.
   T.archivedComplexLeaves and T.archivedNonfiniteArrays report fixture
   coverage; they remain zero when ReportFile=''. That choice omits the
   fixture body, although the named check remains in the 13-entry list.
   T.runtime, T.nativeMATLAB, T.elapsedSeconds and T.environmentRestored
   describe this codec check, not a new numerical acceptance experiment.
   An assertion failure raises an error. No files are generated and no
   solver, plotting, object import or random sampling is performed.

   Tagged values retain numeric class, shape and exceptional components.
   Ordinary finite integer-valued double vectors use the JSON convention,
   which can change row/column orientation; the MAT remains authoritative
   for those untagged dimensions. RNG, path and working directory are checked.

   Examples:
     T=test_qellipsoid_json('Verbose',false); assert(T.ok);
     C=test_qellipsoid_json('ReportFile','','Verbose',false);
     disp(C.archivedComplexLeaves);  % zero: archived fixture was omitted

   See also test_qellipsoid_export, export_qellipsoid_results,
       run_qellipsoid_public, qellipsoid.internal.jsonSafe,
       qellipsoid.internal.jsonRestore.
```


## test_reconstruction_details

Source: `tests/test_reconstruction_details.m`.

```text
TEST_RECONSTRUCTION_DETAILS Focused deterministic reconstruction regression.
  REPORT = test_reconstruction_details checks degrees 0:4, off-node
  reconstruction, normalized endpoints, independent consistency counts,
  supplied PSD lifts, observation-error bounds, the literal article table,
  and invalid-data handling. Put qellipsoid_public and this tests folder
  on the MATLAB path before calling. No qstab dependency is needed.
  The caller's RNG state is restored, including after a failed assertion.

Syntax
  report = test_reconstruction_details()

Inputs and options
No inputs or name/value options. The tests folder must be on the path.

Outputs
report.passed is true after all assertions; ranks, independentChecks and
coefficientNullities give the five tested degrees. forwardComparisons,
noiseComparisons and worstRelativeReconstructionError summarize the
numerical checks. A failed assertion raises an error. Prints a summary.

Example
  root = fileparts(which('qellipsoid_setup'));
  addpath(fullfile(root,'tests'));
  report = test_reconstruction_details();
  assert(report.passed);

See also test_qellipsoid, qellipsoid.recover, qellipsoid.shape.
```


# Example function reference


## example_qellipsoid_feedback

Source: `examples/example_qellipsoid_feedback.m`.

```text
EXAMPLE_QELLIPSOID_FEEDBACK Inspect the article family and its critical member.
  Add this examples directory and qellipsoid_public to the MATLAB path.
  The stability portion requires public qstab.

  Syntax
    R = example_qellipsoid_feedback()

  Inputs and options
  No input arguments or name/value options.

  Outputs
  R.family, observations and boundaryShape retain the canonical model
  and its recovered field. R.bounds/radius are the numerical radius result;
  R.decision/robust are the operating-budget decision. R.analyticBounds
  and certificate separately hold the named analytic-template enclosure.
  With no output, this example prints a short summary.

  Example
    R = example_qellipsoid_feedback();
    R.bounds
    R.decision
    R.certificate.rationalBounds

  See also qellipsoid.example, qellipsoid.stabilityradius, qellipsoid.articlecertificate, qellipsoid_doc.
```


## example_qellipsoid_geometry

Source: `examples/example_qellipsoid_geometry.m`.

```text
EXAMPLE_QELLIPSOID_GEOMETRY Shared weighted parameters and value geometry.
  Q=example_qellipsoid_geometry() uses base MATLAB and ordinary component
  data only. Add qellipsoid_public and this examples directory to the path.
  Public qstab and quaternion/polynomial classes are not required.

  P(theta,s)=(1+s)^2 + theta(1)*(i+s) + theta(2)*(1+j*s),
  with REAL theta, theta'*W*theta <= r^2, W=[2 .25;.25 1], r=.4.
  The same theta(j) acts on every coefficient of its generator.
  Coefficients ascend in s; right evaluation keeps them on the left.

  The value ellipsoid is inspected at lambda=.7*i. This particular
  two-parameter image cannot reach zero there, whereas a contact exists
  at lambda=0 at a larger budget. Neither statement is a global stability
  test. CONTACT returns an absolute budget independent of operating r.
  SAMPLE draws from the whitened parameter ball and restores the RNG.

  Syntax
    Q = example_qellipsoid_geometry()

  Inputs and options
  No input arguments or name/value options.

  Outputs
  Q.family is the weighted two-parameter model. Q.value and valueInfo
  describe the four-dimensional image at .7*i. fixedPointContact and
  zeroFrequencyContact retain the two range checks, while Q.member,
  memberInfo, samples and sampleInfo expose actual coefficients and budgets.
  Q.shapeScalingResidual checks operating-versus-unit shape scaling.
  With no output, this example prints a short summary.

  Example
    Q = example_qellipsoid_geometry();
    Q.memberInfo.cost
    Q.fixedPointContact.reachable
    Q.zeroFrequencyCost

  See also qellipsoid.family, qellipsoid.contact, qellipsoid.sample, qellipsoid_doc.
```


## example_qellipsoid_reconstruction

Source: `examples/example_qellipsoid_reconstruction.m`.

```text
EXAMPLE_QELLIPSOID_RECONSTRUCTION Recover literal article observations.
  Geometry/reconstruction only; public qstab is not required.

  Syntax
    R = example_qellipsoid_reconstruction()

  Inputs and options
  No input arguments or name/value options.

  Outputs
  R.shape is recovered without a coefficient lift; R.diagnostics
  includes computed observation rank. offNodeShape and normalizedInfinity
  are queried shapes. selectedLiftShape and selectedLiftDiagnostics retain
  the separately supplied, checked coefficient lift. It is not a recovery
  of the original physical parameter coordinates.
  With no output, this example prints a short summary.

  Example
    R = example_qellipsoid_reconstruction();
    R.diagnostics.consistency.computedRank
    R.shape.physicality
    R.selectedLiftShape.physicality

  See also qellipsoid.recover, qellipsoid.shape, qellipsoid.observe, qellipsoid_doc.
```


# Teaching script reference


## P01

Source: `docs/examples/P01.m`.

```text
P01 Weighted shared-parameter family and one member.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P01.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   Uses ordinary data; public qstab is not needed for this script. It defines its own model and
   does not need variables created by another manual example.

   Outputs and side effects
   Leaves F, theta, P and memberInfo. The weighted cost is sqrt(.02);
   P represents .95+.1*i+2.1*s+s^2.
   Like other scripts, it can replace same-named caller variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P01.m'));
     memberInfo.cost
    assert(memberInfo.admissible)

   See also qellipsoid.family, qellipsoid.member, qellipsoid_doc.
```


## P02

Source: `docs/examples/P02.m`.

```text
P02 Unit-budget and operating value shapes.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P02.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   Uses ordinary data; public qstab is not needed for this script. It defines its own model and
   does not need variables created by another manual example.

   Outputs and side effects
   Leaves F, V and valueInfo. V.unitShape has unit parameter budget;
   V.shape equals F.radius^2 times that matrix.
   Like other scripts, it can replace same-named caller variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P02.m'));
     V.unitShape
    V.shape

   See also qellipsoid.valueellipsoid, qellipsoid.family, qellipsoid_doc.
```


## P03

Source: `docs/examples/P03.m`.

```text
P03 Distinct signed-direction contacts.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P03.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   Uses ordinary data; public qstab is not needed for this script. It defines its own model and
   does not need variables created by another manual example.

   Outputs and side effects
   Leaves F, rhoPlus, rhoMinus, plusInfo and minusInfo. The weighted
   cost at +i is sqrt(2); zero is unreachable at -i.
   Like other scripts, it can replace same-named caller variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P03.m'));
     [rhoPlus rhoMinus]
    plusInfo.admissibleAtOperatingRadius

   See also qellipsoid.contact, qellipsoid.valueellipsoid, qellipsoid_doc.
```


## P04

Source: `docs/examples/P04.m`.

```text
P04 Reproducible parameter sampling and RNG restoration.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P04.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   Uses ordinary data; public qstab is not needed for this script. It defines its own model and
   does not need variables created by another manual example.

   Outputs and side effects
   Leaves F, rngBefore, P, P2, sampleInfo and sampleInfo2. Two calls
   with Seed=7 give identical parameter columns and restore the caller RNG.
   Like other scripts, it can replace same-named caller variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P04.m'));
     P{1}
    sampleInfo.whitenedParameters(:,1)

   See also qellipsoid.sample, qellipsoid.member, qellipsoid_doc.
```


## P05

Source: `docs/examples/P05.m`.

```text
P05 Literal feedback observations and off-node recovery.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P05.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   Uses ordinary data; public qstab is not needed for this script. It defines its own model and
   does not need variables created by another manual example.

   Outputs and side effects
   Leaves X, S, recoveryInfo, V, valueInfo, K and shapeInfo. The
   assertion compares a recovered off-node shape with direct evaluation.
   Like other scripts, it can replace same-named caller variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P05.m'));
     recoveryInfo.consistent
    norm(K-V.unitShape,'fro')

   See also qellipsoid.recover, qellipsoid.shape, qellipsoid.observe, qellipsoid_doc.
```


## P06

Source: `docs/examples/P06.m`.

```text
P06 Conditional observation-noise bounds with analytic assumptions.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P06.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   Uses ordinary data; public qstab is not needed for this script. It defines its own model and
   does not need variables created by another manual example.

   Outputs and side effects
   Leaves X, K, D, S, noiseReport and noiseInfo. The uniform floor
   and global nominal radius are supplied analytic inputs, not inferred
   from the sampled shapes.
   Like other scripts, it can replace same-named caller variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P06.m'));
     [noiseReport.lower noiseReport.upper]
    noiseInfo.assumptionsVerified

   See also qellipsoid.noisebounds, qellipsoid.recover, qellipsoid_doc.
```


## P07

Source: `docs/examples/P07.m`.

```text
P07 Generic numerical radius and separate named certificate.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P07.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   Requires public qstab for stability analysis. It defines its own model and
   does not need variables created by another manual example.

   Outputs and side effects
   Leaves X, bounds, radiusInfo, analyticBounds and certificateInfo.
   The general radius result is numerical; the named canonical-template
   integer-enclosure certificate is retained separately.
   Like other scripts, it can replace same-named caller variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P07.m'));
     radiusInfo.status
    certificateInfo.rationalBounds

   See also qellipsoid.stabilityradius, qellipsoid.articlecertificate, qellipsoid_doc.
```


## P08

Source: `docs/examples/P08.m`.

```text
P08 Portable family data and validated reconstruction.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P08.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   Uses ordinary data; public qstab is not needed for this script. It defines its own model and
   does not need variables created by another manual example.

   Outputs and side effects
   Leaves F, familyData, P and Info. familyData retains the complete
   family definition; it is suitable for MATLAB SAVE/LOAD.
   Like other scripts, it can replace same-named caller variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.root,'examples','P08.m'));
     Info.cost
    assert(Info.admissible)

   See also qellipsoid.family, qellipsoid.member, qellipsoid_doc.
```


## E01

Source: `examples/paper/E01.m`.

```text
E01 Opposite polarizations from the qB04 TAC v4 article.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E01.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   This case uses the ordinary public geometry/reconstruction core.
   Calls RUN_QELLIPSOID_PAPER with Plots=false and Export=false; no report
   files are written. Use the launcher directly for plots or export.

   Outputs and side effects
   Leaves paperResult and paperCase in the caller workspace and prints the
   case interpretation. paperCase.data holds computed quantities;
   paperCase.checks holds the comparisons. A failed check raises an error
   after the complete case report is available. The script can replace
   same-named workspace variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E01.m'));
     paperCase.checks

   See also run_qellipsoid_paper, qellipsoid_doc.
```


## E02

Source: `examples/paper/E02.m`.

```text
E02 Isotropic quadratic unit ball from the qB04 TAC v4 article.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E02.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   Public qstab is required by this case.
   Calls RUN_QELLIPSOID_PAPER with Plots=false and Export=false; no report
   files are written. Use the launcher directly for plots or export.

   Outputs and side effects
   Leaves paperResult and paperCase in the caller workspace and prints the
   case interpretation. paperCase.data holds computed quantities;
   paperCase.checks holds the comparisons. A failed check raises an error
   after the complete case report is available. The script can replace
   same-named workspace variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E02.m'));
     paperCase.checks

   See also run_qellipsoid_paper, qellipsoid_doc.
```


## E03

Source: `examples/paper/E03.m`.

```text
E03 Invisible correlation from the qB04 TAC v4 article.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E03.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   This case uses the ordinary public geometry/reconstruction core.
   Calls RUN_QELLIPSOID_PAPER with Plots=false and Export=false; no report
   files are written. Use the launcher directly for plots or export.

   Outputs and side effects
   Leaves paperResult and paperCase in the caller workspace and prints the
   case interpretation. paperCase.data holds computed quantities;
   paperCase.checks holds the comparisons. A failed check raises an error
   after the complete case report is available. The script can replace
   same-named workspace variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E03.m'));
     paperCase.checks

   See also run_qellipsoid_paper, qellipsoid_doc.
```


## E04

Source: `examples/paper/E04.m`.

```text
E04 Tetrahedral observation design from the qB04 TAC v4 article.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E04.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   This case uses the ordinary public geometry/reconstruction core.
   Calls RUN_QELLIPSOID_PAPER with Plots=false and Export=false; no report
   files are written. Use the launcher directly for plots or export.

   Outputs and side effects
   Leaves paperResult and paperCase in the caller workspace and prints the
   case interpretation. paperCase.data holds computed quantities;
   paperCase.checks holds the comparisons. A failed check raises an error
   after the complete case report is available. The script can replace
   same-named workspace variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E04.m'));
     paperCase.checks

   See also run_qellipsoid_paper, qellipsoid_doc.
```


## E05

Source: `examples/paper/E05.m`.

```text
E05 Positive-floor noisy unit ball from the qB04 TAC v4 article.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E05.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   This case uses the ordinary public geometry/reconstruction core.
   Calls RUN_QELLIPSOID_PAPER with Plots=false and Export=false; no report
   files are written. Use the launcher directly for plots or export.

   Outputs and side effects
   Leaves paperResult and paperCase in the caller workspace and prints the
   case interpretation. paperCase.data holds computed quantities;
   paperCase.checks holds the comparisons. A failed check raises an error
   after the complete case report is available. The script can replace
   same-named workspace variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E05.m'));
     paperCase.checks

   See also run_qellipsoid_paper, qellipsoid_doc.
```


## E06

Source: `examples/paper/E06.m`.

```text
E06 Cubic discontinuity from the qB04 TAC v4 article.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E06.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   This case uses the ordinary public geometry/reconstruction core.
   Calls RUN_QELLIPSOID_PAPER with Plots=false and Export=false; no report
   files are written. Use the launcher directly for plots or export.

   Outputs and side effects
   Leaves paperResult and paperCase in the caller workspace and prints the
   case interpretation. paperCase.data holds computed quantities;
   paperCase.checks holds the comparisons. A failed check raises an error
   after the complete case report is available. The script can replace
   same-named workspace variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E06.m'));
     paperCase.checks

   See also run_qellipsoid_paper, qellipsoid_doc.
```


## E07

Source: `examples/paper/E07.m`.

```text
E07 Feedback observations from the qB04 TAC v4 article.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E07.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   This case uses the ordinary public geometry/reconstruction core.
   Calls RUN_QELLIPSOID_PAPER with Plots=false and Export=false; no report
   files are written. Use the launcher directly for plots or export.

   Outputs and side effects
   Leaves paperResult and paperCase in the caller workspace and prints the
   case interpretation. paperCase.data holds computed quantities;
   paperCase.checks holds the comparisons. A failed check raises an error
   after the complete case report is available. The script can replace
   same-named workspace variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E07.m'));
     paperCase.checks

   See also run_qellipsoid_paper, qellipsoid_doc.
```


## E08

Source: `examples/paper/E08.m`.

```text
E08 Critical gain and operating decision from the qB04 TAC v4 article.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E08.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   Public qstab is required by this case.
   Calls RUN_QELLIPSOID_PAPER with Plots=false and Export=false; no report
   files are written. Use the launcher directly for plots or export.

   Outputs and side effects
   Leaves paperResult and paperCase in the caller workspace and prints the
   case interpretation. paperCase.data holds computed quantities;
   paperCase.checks holds the comparisons. A failed check raises an error
   after the complete case report is available. The script can replace
   same-named workspace variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E08.m'));
     paperCase.checks

   See also run_qellipsoid_paper, qellipsoid_doc.
```


## E09

Source: `examples/paper/E09.m`.

```text
E09 Angular error factors from the qB04 TAC v4 article.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E09.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   This case uses the ordinary public geometry/reconstruction core.
   Calls RUN_QELLIPSOID_PAPER with Plots=false and Export=false; no report
   files are written. Use the launcher directly for plots or export.

   Outputs and side effects
   Leaves paperResult and paperCase in the caller workspace and prints the
   case interpretation. paperCase.data holds computed quantities;
   paperCase.checks holds the comparisons. A failed check raises an error
   after the complete case report is available. The script can replace
   same-named workspace variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E09.m'));
     paperCase.checks

   See also run_qellipsoid_paper, qellipsoid_doc.
```


## E10

Source: `examples/paper/E10.m`.

```text
E10 Endpoint interpolation amplification from the qB04 TAC v4 article.

   Syntax
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E10.m'))

   Inputs and options
   A script with no arguments. Run qellipsoid_setup first.
   This case uses the ordinary public geometry/reconstruction core.
   Calls RUN_QELLIPSOID_PAPER with Plots=false and Export=false; no report
   files are written. Use the launcher directly for plots or export.

   Outputs and side effects
   Leaves paperResult and paperCase in the caller workspace and prints the
   case interpretation. paperCase.data holds computed quantities;
   paperCase.checks holds the comparisons. A failed check raises an error
   after the complete case report is available. The script can replace
   same-named workspace variables.

   Example
     files = qellipsoid_doc;
     run(fullfile(files.packageRoot,'examples','paper','E10.m'));
     paperCase.checks

   See also run_qellipsoid_paper, qellipsoid_doc.
```
