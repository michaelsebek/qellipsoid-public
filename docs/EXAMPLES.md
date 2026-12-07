# Runnable examples - 0.1.1

The package has three example functions, eight learning scripts P01-P08
and ten article scripts E01-E10. This page first describes the three
functions. The package root belongs on the
MATLAB path; add the examples directory only when calling these functions:

```matlab
qellRoot = fileparts(which('qellipsoid_setup'));
assert(~isempty(qellRoot),'Add qellipsoid_public to the MATLAB path first.');
addpath(fullfile(qellRoot,'examples'));
```

For complete installation commands, see [QUICKSTART.md](QUICKSTART.md).
All three examples return ordinary structs so their data can be inspected
without personal quaternion or polynomial classes.

| Function | What it demonstrates | Dependency |
| --- | --- | --- |
| `example_qellipsoid_geometry` | Two shared real parameters, a coupled positive-definite metric, singular value geometry, reachable/unreachable contacts, members and samples. | Base MATLAB |
| `example_qellipsoid_reconstruction` | Reconstruction of five literal article observations, an off-node value shape, the normalized endpoint and a supplied coefficient lift. | Base MATLAB |
| `example_qellipsoid_feedback` | A numerical stability-radius bracket, a three-way operating-family decision and the separate canonical analytic certificate. | Public qstab |

## 1. Geometry and shared parameters

```matlab
G = example_qellipsoid_geometry;
G.family.parameterNames
G.family.weight
G.value.centerComponents
G.valueInfo.rank
G.shapeScalingResidual

G.fixedPointCost
G.fixedPointContact.reachable
G.zeroFrequencyCost
G.zeroFrequencyContact.originalParameters
G.zeroFrequencyContact.admissibleAtOperatingRadius

G.member
G.memberInfo
G.sampleBudgets
```

The model is

```text
P(theta,s) = (1+s)^2 + theta(1)*(i+s) + theta(2)*(1+j*s),
theta'*[2 .25;.25 1]*theta <= 0.4^2.
```

The second generator uses explicit `a,b,c,d` component arrays to represent
`j`. Coefficient arrays are in ascending powers, and right evaluation keeps
coefficients on the left. Each real parameter retains the same value wherever
its generator has a nonzero coefficient; uncertainty is correlated across
coefficients.

At `lambda=0.7*i`, the two-dimensional value image cannot reach zero; its
contact cost is infinite at that point. At `lambda=0`, zero is reachable at
a larger budget than 0.4. These facts illustrate range checking and operating
budget separation, not a global robustness conclusion.

`G.value.unitShape` uses budget one; `G.value.shape` uses budget 0.4 and is
therefore scaled by `0.4^2`. `G.memberInfo.cost` is measured in the original
weighted parameters. The six samples use a temporary seeded RNG sequence;
the caller's RNG state is restored. Sampling supplies examples, not a
stability certificate.

## 2. Reconstruction and the meaning of a lift

```matlab
H = example_qellipsoid_reconstruction;
H.diagnostics.consistent
H.diagnostics.consistency.computedRank
H.offNodeShape
H.normalizedInfinity
H.shape.physicality
H.selectedLiftShape.physicality
```

The five input matrices are the literal article table divided by four,
already stored in `qellipsoid.example('feedback').observations`.
They are complete 4-by-4 unit-budget shape matrices, not just semiaxis lengths.

The example first reconstructs the boundary field with no coefficient lift.
It then checks a coefficient shape supplied from the known example family.
The first result leaves physical realizability unchecked; the second verifies
that one selected coefficient realization matches in floating point.
Neither reconstruction identifies the original physical parameter labels
from observations alone.

The infinite-frequency output is a normalized shape endpoint. Its
normalization uses the uncertain degree. It is not a finite-frequency value
ellipsoid or an automatic leading-coefficient cancellation witness.

## 3. Feedback robustness and the analytic reference

Enable public qstab as described in the quick start, then run:

```matlab
B = example_qellipsoid_feedback;
B.bounds
B.radius.status
B.radius.lowerSource
B.radius.upperSource
B.radius.witness
B.decision
B.robust.message
B.analyticBounds
B.certificate.isCertificate
```

`B.bounds` comes from the general numerical solver. `B.decision` is `1`, `0`
or `NaN`: respectively a sufficient numerical stability conclusion, a
nonstable/admissible boundary or degree-loss member, or an unresolved decision.
Read `B.robust` for the reason; do not treat `NaN` as a Boolean verdict.

`B.analyticBounds` is produced separately by the named analytic template.
For this canonical feedback family, the analytic reference is

```text
omega_star = 2^(1/3)-1,
r_star^2 = 8-6*2^(1/3),
66367/100000 < r_star < 66369/100000.
```

The general solver's lower and upper values need not coincide. Local search
can locate a feasible upper contact while the available sufficient global
lower bound remains conservative. Neither increasing a search budget nor
successfully evaluating the analytic template changes that distinction for
an arbitrary user family.

## Article plots and saved data

The focused feedback study has its own output directory:

```matlab
outDir = fullfile(pwd,'qellipsoid_article_results');
A = run_qellipsoid_article('OutputDir',outDir,'Plots',true);
A.ok
A.tableError
A.maxOffNodeNormalizedRelativeError
A.curveMaxAbsoluteError
A.plotStatus
```

For the main tests, the focused feedback study, provenance and portable ZIP
in one operation, use `run_qellipsoid_public('Plots',true)` as shown in the
quick start. The complete E01-E10 article catalogue is a separate run:
`A = run_qellipsoid_paper('all','Plots',true)`. Its cases, counts and archive
are in `A.cases`, `A.summary` and `A.files.zip`; inspect both `A.ok` and
`A.export.ok`. See [ARTICLE_COVERAGE.md](ARTICLE_COVERAGE.md) for selection
and full-path script examples. The three example functions themselves do
not create a full acceptance ZIP.

## Validation scope

Candidate 0.1.1-rc.2 passed native MATLAB R2024b Update 2 validation on Windows
with public qstab 0.20.0-rc.2 on 7 December 2026: all 44 regression cases
passed without failures or skips, and the separate E01-E10 run passed
76 scalar checks, plots and export. Final 0.1.1 changes metadata and public
documentation while retaining the accepted numerical implementation.

Those records do not claim that every standalone example function, learning
script or documentation command was separately executed in native MATLAB.
The documented-example and geometry-example auxiliary checks retain their
own identities. See the [current release status](../verification/RELEASE_STATUS.md)
for the source comparison and scope of each recorded check.
