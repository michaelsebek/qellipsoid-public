# Quick start - 0.1.1

qstab Ellipsoids represents correlated ellipsoidal uncertainty in scalar
quaternion polynomials. Its MATLAB namespace is `qellipsoid`. This tutorial
starts with ordinary real arrays and reaches a robustness decision without
requiring personal quaternion or polynomial classes.

For the complete current edition, use the [HTML manual](index.html) or [PDF manual](qellipsoid_manual.pdf). `run_qellipsoid_paper` reproduces the ten article studies. The accepted native candidate and final release packaging are identified separately below.

## 1. Put the public packages on the current MATLAB path

Extract `qellipsoid_public_0_1_1.zip` into a directory of your choice. Its single
top-level folder is `qellipsoid_public`; the setup function and `+qellipsoid`
directory are directly inside it. The public qstab distribution can be a
sibling folder named `qstab_public`.

Set `publicRoot` to that parent directory. For example, the following is
runnable after extracting both folders into `Documents/MATLAB/PublicQuaternionSite`
under a Windows user profile:

```matlab
publicRoot = fullfile(getenv('USERPROFILE'),'Documents','MATLAB', ...
    'PublicQuaternionSite');
qellRoot = fullfile(publicRoot,'qellipsoid_public');
qstabRoot = fullfile(publicRoot,'qstab_public');

assert(isfile(fullfile(qellRoot,'qellipsoid_setup.m')), ...
    'Set publicRoot to the parent of qellipsoid_public.');
addpath(qellRoot);
qellipsoid_setup;
qellipsoid.about
```

On Linux or macOS, assign `publicRoot` your extraction directory instead.
Do not add `+qellipsoid` directly or recursively add the whole distribution.
Setup connects the package root, intended example/paper folders and documentation for the current session. It does not edit startup files or persist the MATLAB path.

Geometry and reconstruction below work without qstab. For the stability
section and the complete acceptance runner, also enable the public dependency:

```matlab
assert(isfile(fullfile(qstabRoot,'src','+qstab','isstable.m')), ...
    'Install public qstab and set qstabRoot to its root.');
addpath(fullfile(qstabRoot,'src'));
installation = qellipsoid_check_installation;
```

On 7 December 2026, candidate **0.1.1-rc.2** passed native validation with
public qstab **0.20.0-rc.2** in MATLAB **R2024b Update 2** on Windows:
all 44 regression cases passed without failures or skips, and the separate
E01-E10 article run passed 76 scalar checks, with plots and complete export.
Final **0.1.1** changes release metadata and public documentation while
retaining that numerical implementation. See the
[current release status](../verification/RELEASE_STATUS.md) for source
comparison and the separately identified auxiliary documentation checks.

## 2. Define a family with shared real parameters

Consider

\[
P(\theta,s)=(1+s)^2+\theta_1(i+s)+\theta_2(1+js),
\qquad
\theta\in\mathbb R^2,\quad
\theta^T W\theta\le r^2,
\]

with `W=[2 .25;.25 1]` and `r=0.4`. Each parameter is shared by the
coefficients of its generator. The off-diagonal entries of `W` couple the
two parameters in a single joint budget.

```matlab
P0 = [1 2 1];                  % 1 + 2*s + s^2
G1 = [1i 1];                  % i + s
G2 = struct('a',[1 0], ...     % 1 + j*s
            'b',[0 0], ...
            'c',[0 1], ...
            'd',[0 0]);
W = [2 .25; .25 1];
F = qellipsoid.family(P0,{G1,G2}, ...
    'Weight',W,'Radius',0.4, ...
    'ParameterNames',{'calibration','crossChannel'});
```

**Coefficients are in ascending powers.** A component struct represents
`a + b*i + c*j + d*k` coefficient by coefficient; the arrays `a`, `b`,
`c`, `d` all ascend in the polynomial variable. A raw numeric 4-by-N matrix
is not interpreted as these components. Ordinary complex coefficients use
the quaternion plane spanned by `1` and `i`.

Polynomial coefficients are on the left. Right evaluation means

\[
P_r(\lambda)=q_0+q_1\lambda+\cdots+q_n\lambda^n.
\]

For example, the second generator evaluates to `1 + j*lambda`, with that
order of multiplication. The shared uncertainty parameters in this constructor
are real; arbitrary left or right quaternion parameters require their real
component generators to be supplied explicitly.

## 3. Inspect a value ellipsoid, a member and samples

`u` gives a pure unit quaternion by its three imaginary components.
At `lambda=0.7*i`, use:

```matlab
omega = 0.7;
u = [1;0;0];
[E,valueInfo] = qellipsoid.valueellipsoid(F,omega,u);
E.centerComponents            % Four real components, ordered 1,i,j,k
E.unitShape                   % Shape for parameter budget one
E.shape                       % Shape for the operating budget F.radius
valueInfo.rank

[P,memberInfo] = qellipsoid.member(F,[0.1;0.2]);
memberInfo.cost               % sqrt(theta'*W*theta)
memberInfo.admissible

[members,sampling] = qellipsoid.sample(F,6,'Seed',17);
sampling.originalParameters   % One original parameter column per member
```

The distinction between the two value shapes is
`E.shape = F.radius^2 * E.unitShape`, up to floating-point rounding.
Both can be singular. Sampling is uniform in the whitened parameter ball
and restores the caller's RNG state. Samples illustrate the family but do
not establish robust stability.

The minimum budget to make the value zero **at this one point** is:

```matlab
[rho,contactInfo] = qellipsoid.contact(F,omega,u);
rho
contactInfo.reachable
contactInfo.witnessResidual

[rho0,contact0] = qellipsoid.contact(F,0,u);
rho0
contact0.admissibleAtOperatingRadius
```

For this two-parameter example the nonzero-frequency target is outside the
uncertainty image. `rho=Inf` therefore describes an unreachable target at
that fixed frequency and direction. It does not assert an infinite global
stability radius. At zero frequency a contact can be reached by increasing
the budget, but it lies outside the specified operating radius.

`contact` always returns an **absolute parameter budget** for the unit shape,
independent of `F.radius`. The diagnostic admissibility flag uses its reported
floating tolerance. A robustness decision checks its own bound and witness
conditions; it is not obtained by reusing a single point's flag.

The complete geometry example is available as a function:

```matlab
addpath(fullfile(qellRoot,'examples'));
Q = example_qellipsoid_geometry;
Q.memberInfo
```

## 4. Reconstruct the article's boundary field

The feedback example includes five literal observation matrices from the
article. They are entered independently of the direct observation routine.

```matlab
X = qellipsoid.example('feedback');
[S,reconstruction] = qellipsoid.recover( ...
    X.design,X.observations,'CheckRank',true);
reconstruction.consistent
reconstruction.consistency.computedRank
S.physicality

Knew = qellipsoid.shape(S,0.37,[1;2;2]/3);
Ginf = qellipsoid.shape(S,Inf,[1;0;0],'Normalized',true);
```

Each observation is a complete symmetric 4-by-4 **unit-budget shape matrix**
in the common Hamilton basis. Its orientation and off-diagonal entries matter.
The article's table lists `4*K`; `X.observations` already contains `K`, so
do not divide it by four again. `shape` normally returns an unnormalized
unit-budget matrix; normalized evaluation uses the uncertainty degree and
permits the infinite-frequency endpoint.

`reconstruction.consistent=true` tests linear compatibility. Positive
semidefinite observations and linear consistency alone do not prove that a
common coefficient ellipsoid generated them. Thus `S.physicality` remains
`notChecked` when no coefficient lift was supplied.

If a compatible coefficient shape is independently known, it can be checked:

```matlab
m = X.design.degree;
B = X.family.factor(1:4*(m+1),:);
[SwithLift,liftInfo] = qellipsoid.recover( ...
    X.design,X.observations,'Lift',B*B.');
SwithLift.physicality
liftInfo.physicality
```

This verifies a selected positive-semidefinite coefficient realization in
floating point. It does not identify a unique original coefficient family
or recover the supplier's physical parameter labels. For measurements with
observation error, use the separate assumptions and bounds described in
[RECONSTRUCTION.md](RECONSTRUCTION.md); a noisy reconstructed field is not
accepted as exact input to the stability solver.

The reconstruction example collects these quantities in one result:

```matlab
addpath(fullfile(qellRoot,'examples'));
Qreconstruction = example_qellipsoid_reconstruction;
```

## 5. Compute a robustness bracket and interpret the decision

With public qstab on the path:

```matlab
X = qellipsoid.example('feedback');
[bounds,radiusInfo] = qellipsoid.stabilityradius(X.family,'MaxTime',12);
bounds
radiusInfo.status
radiusInfo.lowerSource
radiusInfo.upperSource
radiusInfo.witness

[tf,decision] = qellipsoid.robuststable(X.family,'MaxTime',12);
tf
decision.status
decision.message
```

The radius bracket `[lower upper]` uses the same absolute budget convention
as `contact`. `robuststable` compares the operating `X.family.radius` with
the established bound and any admissible witness:

| `tf` | Interpretation |
| --- | --- |
| `1` | A sufficient numerical stability conclusion for the whole operating family. |
| `0` | A nonstable nominal member or a numerically checked admissible boundary/degree-loss member. |
| `NaN` | The computation does not decide the question, or its prerequisites fail. |

Do not convert this three-way result directly into a Boolean success flag.
Inspect `decision.status`, `decision.message` and `decision.radiusReport`.
The general solver uses floating arithmetic; it does not return a
directed-rounding certificate. A wide bracket or an unresolved result is a
valid outcome. Increasing search time may improve a reachable upper bound
without providing a tighter global lower bound.

The solver assumes a strictly Hurwitz nominal polynomial of actual degree
at least one and uncertainty degree no greater than that degree. It considers
both `u` and `-u` and treats leading-coefficient cancellation as a separate
degree-loss event.

For a reconstructed field one can instead call
`qellipsoid.stabilityradius(X.nominal,S)`. With no checked lift, its result
is explicitly conditional on a compatible physical family existing; it does
not supply the original physical parameter witness.

The feedback example also has a separately named analytic certificate:

```matlab
[analyticBounds,certificate] = qellipsoid.articlecertificate('feedback');
analyticBounds
certificate.isCertificate

addpath(fullfile(qellRoot,'examples'));
Qfeedback = example_qellipsoid_feedback;
```

That certificate applies to the canonical template identified in the report.
It is not substituted into the general numerical search and is not a
certificate for an arbitrary similar family. See [STABILITY.md](STABILITY.md)
for the exact scope and meaning of each source of bounds.

## 6. Run and read a complete public report

The public runner checks the environment, runs the main regression suite
and its focused feedback study, creates plots, and exports a portable ZIP:

```matlab
R = run_qellipsoid_public('Plots',true);
R.status
R.export.status
assert(R.ok);
assert(R.export.ok);
assert(isfile(R.files.zip));
fprintf('Results: %s\n',R.files.zip);
```

`NATIVE_MATLAB_PUBLIC_OK` describes a successful native numerical run.
`EXPORTED_SAVED_RESULTS` is the normal export status even for a fresh run:
the runner saves its new MAT checkpoint and then exports that checkpoint.
These are separate checks. Keep both when reviewing results.

The full E01-E10 article catalogue has its own runner and report:
`A = run_qellipsoid_paper('all','Plots',true)`. Inspect `A.ok`, `A.summary`,
`A.export.ok` and `A.files.zip`; the focused feedback study above does not
replace this separate catalogue. See [ARTICLE_COVERAGE.md](ARTICLE_COVERAGE.md).

Read a saved report without rerunning numerical work:

```matlab
resultDir = fullfile(qellRoot,'qellipsoid_test_results');
saved = load(fullfile(resultDir,'qellipsoid_report.mat'),'R');
numerical = saved.R;
exportInfo = jsondecode(fileread( ...
    fullfile(resultDir,'qellipsoid_export.json')));

numerical.tests.runtime
[numerical.tests.passed numerical.tests.failed numerical.tests.skipped]
numerical.article.numericChecksPassed
numerical.article.requestedPlotsPassed
numerical.article.familyBounds
exportInfo.ok
exportInfo.missingAssets
exportInfo.errors
```

The MAT is the original numerical record. Its stored `R` precedes export and
therefore has no subsequently attached `R.export` field; export status is in
the separate JSON above. The main JSON retains complex and nonfinite values
using the documented tagged format in [JSON_FORMAT.md](JSON_FORMAT.md).
The text report is a readable summary; CSV and PNG/PDF are the article curves.

For a geometry/reconstruction run without a qstab dependency, set:

```matlab
Rgeometry = run_qellipsoid_public( ...
    'OutputDir',fullfile(qellRoot,'qellipsoid_geometry_results'), ...
    'RequireQstab',false,'Article',false,'Plots',false);
Rgeometry.status
```

Stability cases still execute if qstab is already available. If qstab is
absent, their skips are reported explicitly. This reduced run does not
replace a complete public acceptance run.

## Further reading

- [EXAMPLES.md](EXAMPLES.md): example functions, learning/article scripts and what to inspect.
- [CORE.md](CORE.md): input conventions, weighting, geometry and sampling.
- [RECONSTRUCTION.md](RECONSTRUCTION.md): designs, consistency, lifts and noise.
- [STABILITY.md](STABILITY.md): bound sources, assumptions and certificates.
- [API.md](API.md): callable function and option index.
- [ARTICLE_COVERAGE.md](ARTICLE_COVERAGE.md): implemented article scope.
