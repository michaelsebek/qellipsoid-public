# Public API - 0.1.1

The complete reference is also available in the [HTML manual](index.html) and [PDF manual](qellipsoid_manual.pdf).

Final 0.1.1 retains the numerical implementation accepted as candidate
0.1.1-rc.2 on 7 December 2026. See the [current release status](../verification/RELEASE_STATUS.md)
for the separate 44-case regression and E01-E10 article validation records.

All names live in `qellipsoid` except the installation and reproducibility
runners. Complete name/value pairs are used; undocumented abbreviations are
not accepted. The function help is the authoritative callable reference.

## Family and value geometry

| Call | Purpose | Main options |
|---|---|---|
| `F=family(P0,{G1,...,Gd},...)` | Shared real physical parameters | `Weight`, `Radius`, `Grade`, `Variable`, `ParameterNames`, `Tolerance` |
| `F=family(P0,'Factor',B,...)` | Explicit real coefficient factor | `Radius`, `Grade`, `ParameterNames`, `Tolerance` |
| `F=family(P0,'Shape',Sigma,...)` | PSD coefficient shape, synthetic coordinates | `Radius`, `Grade`, `Tolerance`, `RepairPSD` |
| `E=valueellipsoid(F,omega,u,...)` | Complete four-dimensional value ellipsoid | `Normalized`, `NormalizationDegree` |
| `[rho,I]=contact(F,omega,u,...)` | Minimum norm plus explicit range check | `Normalized`, `NormalizationDegree`, `Tolerance` |
| `[P,I]=member(F,x,...)` | Build one polynomial and check budget | `Coordinates`, `AllowOutside`, `Tolerance` |
| `[P,I]=sample(F,count,...)` | Reproducible parameter-ball or sphere samples | `Seed`, `Boundary` |

Use the prefix `qellipsoid.` in actual calls. `u` is a real unit three-vector
or a pure unit four-vector. It is not automatically accepted with arbitrary
length. The order of scalar components is `[real;i;j;k]`; powers ascend.

`F.radius` is the operating budget. `contact` and `stabilityradius` return
absolute budgets for the unit shape, independent of that operating value.
`E.unitShape` and `E.shape` differ by `F.radius^2`. Every public family input
is revalidated against its retained definition; do not edit cached fields.
Construct a new family when the model changes.

`member` defaults to original supplied generator/factor coordinates where
known, and synthesized whitened coordinates for a Shape-only family.
`sample` returns a cell array of ordinary component structs and restores
the caller's RNG state.

See [CORE.md](CORE.md) for all field and coordinate meanings.

## Observation and reconstruction

| Call | Purpose | Main options |
|---|---|---|
| `D=design(m)` | Canonical zero-plus-tetrahedral design | Degree `m` from 0 to 64 |
| `[K,D]=observe(F,D)` | Full unit-budget observation matrices | `D` may be omitted |
| `[S,I]=recover(D,K,...)` | Reconstruct the boundary field | `Normalized`, `NoiseBound`, `Lift`, `Tolerance`, `CheckRank` |
| `K=shape(S,omega,u,...)` | Evaluate the reconstructed field | `Normalized` |
| `[R,I]=noisebounds(S,rhoBounds,kappa)` | Conditional propagation of observation error | Explicit externally justified radius bracket and global floor |

`K` is `4 x 4 x (4*m+1)` for `m>=1` and a single 4-by-4 shape for `m=0`.
It describes a unit-budget shape, not an already radius-scaled ellipsoid.
`recover` uses unnormalized input unless `Normalized=true` is supplied.
`NoiseBound` always bounds each *normalized* input Frobenius error.

`CheckRank=true` builds the explicit observation map only through degree 8.
Regular recovery does not require that expensive optional diagnostic.

`shape(...,'Normalized',true)` returns `K/(1+omega^2)^m` and accepts
`omega=Inf`. This uncertainty-degree normalization differs from the
default actual-polynomial-degree normalization of value geometry.

`S` identifies a boundary field. It does not identify a unique coefficient
shape or original physical parameters. See
[RECONSTRUCTION.md](RECONSTRUCTION.md) for linear consistency, physical
realizability, lifts, error constants, and conditional noisy bounds.

## Stability

| Call | Meaning |
|---|---|
| `[bounds,I]=stabilityradius(F,...)` | Absolute first-contact or degree-loss budget for a coefficient family |
| `[bounds,I]=stabilityradius(P0,S,...)` | Radius from an exact recovered field, conditional unless a coefficient lift was checked |
| `[tf,I]=robuststable(F,...)` | Decision at `F.radius`: `1`, `0`, or `NaN` |
| `[bounds,I]=articlecertificate(name)` | Explicit canonical analytic feedback or unit-ball proof and rational enclosure |
| `[bounds,I]=articlecertificate(name,F)` | Also check a supplied family's computed covariance against the canonical model |

General numerical solver options:

| Option | Default | Meaning |
|---|---:|---|
| `Method` | `'auto'` | `auto`, `search`, or `isotropic` |
| `AbsTol` | `1e-5` | Absolute bracket-width target |
| `RelTol` | `1e-4` | Relative bracket-width target |
| `Tolerance` | `1e-10` | Numerical rank/range/residual tolerance |
| `MaxTime` | `30` | Cooperative wall-time budget, seconds |
| `MaxEvaluations` | `6000` | Contact-evaluation budget |
| `NumFrequencies` | `25` | Initial compactified frequency grid |
| `NumDirections` | `26` | Deterministic initial sphere directions |
| `RefineStarts` | `8` | Local refinement starts |
| `UseBallBound` | `true` | Public qstab sufficient coefficient-ball lower bound |
| `BoundMaxCells` | `1024` | qstab ball-bound cell budget |

Read `I.status`, `I.assurance`, `I.termination`,
`I.conditionalOnPhysicalRealizability`, and `I.witness` alongside the bracket.
Generic results use double precision and have `I.isCertificate=false`.
`robuststable` accepts a coefficient family; it does not pretend a
shape-only field provides physical members.

See [STABILITY.md](STABILITY.md) for bound derivations and all assumptions.

## Fixtures, installation and reproduction

| Function | Role |
|---|---|
| `qellipsoid.example(name)` | `feedback`, `unitball`, `polarization`, `degreeloss`, `infinite`, `correlated` |
| `qellipsoid.about` | Package version, tested dependency, validation scope |
| `qellipsoid_setup` | Connect package, examples and documentation for the session |
| `qellipsoid_check_installation` | Read-only namespace/dependency/environment diagnostics |
| `test_qellipsoid` | Main regression suite; optional `RequireQstab` and `Verbose` |
| `qellipsoid_doc` | Open full offline HTML/PDF manual or return its paths |
| `run_qellipsoid_paper` | Catalogue or execute all ten E01-E10 article studies |
| `export_qellipsoid_paper_results` | Recover a saved whole-paper export without numerical reruns |
| `run_qellipsoid_article` | Literal table, off-node reconstruction, radii, witnesses, CSV and optional plots |
| `run_qellipsoid_public` | Public installation gate, main tests, article run, reports and portable ZIP |
| `export_qellipsoid_results` | Finish export of an existing MAT report without a numerical rerun |
| `test_qellipsoid_json` | Focused numeric JSON round-trip tests |
| `test_qellipsoid_export` | JSON checks plus saved-report and archive recovery tests |
| `tests/test_reconstruction_details` | Additional deterministic reconstruction and noise checks |

The public runner options are `OutputDir`, `Plots`, `Article`,
`RequireQstab`, `RequireCleanPublic`, `Verbose`, and `ArticleMaxTime`.
Requested plot export failures make the overall article/public run fail while
retaining numerical-check diagnostics. Setting `RequireQstab=false` removes
the dependency requirement; available stability tests still run when qstab
is on the path.

No public API is promised for helpers inside `+qellipsoid/+internal`.

## Saved-report export

`E=export_qellipsoid_results(matFile,'OutputDir',folder,'Verbose',true)` reads
only saved variable `R`. `matFile` defaults to this installation's
`qellipsoid_test_results/qellipsoid_report.mat`; `OutputDir` defaults to the MAT
file's directory. It preserves the MAT bytes, restores CSV from saved arrays,
and copies existing requested PNG/PDF assets. It does not compute new plots.

`E.ok` is export completeness; `E.numericalRunOK` is the saved `R.ok`.
Both must be read. The JSON root is the original numerical report transformed
by the documented codec; the export sidecar contains the current exporter
identity and outcome. The fresh runner's returned `R.export` is a convenience
field; the preserved checkpoint MAT does not acquire that new field.
