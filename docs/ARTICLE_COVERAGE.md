# Manuscript coverage - 0.1.1

Source: the supplied qB04 TAC v4 manuscript, **Robust Hurwitz Stability of
Quaternionic Polynomial Families from Finitely Many Value Ellipsoids**,
Michael Šebek. Version 0.1.1 retains the accepted scalar continuous-time
implementation and includes the complete E01-E10 article macro.
The manuscript source is not modified or redistributed in this package.

## What this release implements

| Mathematical object or result | Implementation | Verification or qualification |
|---|---|---|
| Correlated coefficient ellipsoid `vec(delta q)=B*xi` | `family` | Generator/SPD-weight, factor, and singular PSD shape inputs |
| Original shared real parameters `theta` | `family`, `member`, `sample` | Whitening, inverse parameter map, original-budget checks |
| Right-evaluated quaternion value ellipsoid | `valueellipsoid` | Independent quaternion multiplication oracle; full 4-by-4 shape |
| Range-sensitive contact cost | `contact` | Singular reachable and unreachable tests; no bare pseudoinverse assignment |
| Polarization dependence | Value geometry and full-sphere radius search | `u=i` and `u=-i` can have different ranks and contact costs |
| Zero frequency and leading cancellation | `stabilityradius` | Infinity is a separate fixed-degree loss event |
| Finite determining observations | `design`, `observe`, `recover` | `4*m+1` sites for `m>=1`; degree-zero exception |
| Observable dimension and consistency | `recover` diagnostics | `34*m+1` coordinates, `6*m+9` checks |
| Coefficient-shape nonuniqueness | Shape-only schema and tests | Kernel dimension `8*(m-1)^2+1` for `m>=1` |
| Normalized field and compactification | `shape` and normalized value geometry | Off-grid and infinity tests; separate degree conventions |
| Noise amplification bound | `recover` and `noisebounds` | `delta=2*B_m*e`, externally justified global assumptions |
| Coefficient realization of observations | Optional supplied `Lift` | Floating-point PSD/consistency check; no automatic SDP solver |
| Isotropic correlated uncertainty | `stabilityradius` isotropic path | Scalar search and global numerical Lipschitz subdivision |
| General anisotropic uncertainty | Full-sphere numerical search plus sufficient lower bounds | Useful possibly wide numerical bracket, no universal exact optimizer |
| Four-channel feedback example | `example('feedback')`, article runner | Literal five-matrix table and independent gain/curve formulas |
| Canonical unit-ball and feedback formulas | `articlecertificate` | Narrow analytic proofs and bounded-integer rational brackets |

All formulas above use ordinary component inputs. No private qstab or personal
polynomial-class interface is needed.

## Exact feedback reference versus computed result

The supplied example uses `P0=(1+s)^2` and two quaternionic gains. In components,

```
delta q0 = eta1*i + eta2
delta q1 = eta1
delta q2 = 0
```

Both gains have metric `diag(1,1,4,4)`. The operating radius is `17/25`.
The covariance is genuinely correlated across coefficients, and its uncertainty
degree is one even though the nominal degree is two.

The exact canonical results are

```
omega* = 2^(1/3)-1
r*^2   = 8-6*2^(1/3)
u*     = i
```

The article runner independently checks:

1. The five stored matrices against the literal `4K` table.
2. Reconstructed shapes at unused frequencies, both signs of coordinate axes,
   an oblique direction, and the normalized infinite endpoint.
3. Full-family and shape-only numerical contact searches against the reference.
4. The physical gain witness against its explicit quaternion formula.
5. The `u=i` and `u=j` contact-cost curves against their analytic rational formulas.

The exact rational certificate encloses `r*` between `0.66367` and `0.66369`.
The generic solver may return a lower bound around `0.635` and an upper contact
near `0.6636819273`. That wider numerical interval is an honest result of the
general method; it is not replaced by the reference formula.

## Noise and physical realizability

The recovered representation describes the imaginary-boundary field, not a
unique matrix `Sigma`. The observation kernel is nontrivial. Moreover, a field
can meet every linear condition and have PSD observed matrices while becoming
indefinite between observations. A regression test constructs precisely that
case; it must not be reported as a verified physical family.

For noisy observations, `noisebounds` implements the relative-error theorem only
after the caller supplies a globally valid positive floor `kappa>delta` and
global bounds for the reconstructed field's radius. The function lists these
unverified assumptions in its output. It does not estimate a global floor from
a grid. Floating-point roundoff is outside the observation-error theorem.

The main exact-field radius solver therefore rejects nonzero `NoiseBound`.
It also rejects failed linear consistency. The independent noise propagation
function remains available for analytically or otherwise globally justified
inputs.

## Work outside the current public scope

- Automatic semidefinite feasibility/optimization for a common coefficient lift.
- General outward-rounded interval arithmetic and globally certified
  anisotropic minimization.
- Discrete-time stability, matrix polynomial families, and uncertainty of degree
  above the actual nominal degree.
- Personal native classes in the public package. The separate internal `qellipsoid_toolbox` now supplies the `qellipsoidfamily` class and native adapters.
- Public repository/Zenodo publication and insertion of identifiers that do not
  exist yet.

Candidate 0.1.1-rc.2 was accepted on 7 December 2026 in native MATLAB R2024b
Update 2 on Windows with public qstab 0.20.0-rc.2: 44 regression cases passed
without failures or skips, and the separate E01-E10 run passed all ten cases
and 76 scalar checks, including plots and export. Final 0.1.1 changes release
metadata and public documentation while preserving the numerical implementation;
see the [current release status](../verification/RELEASE_STATUS.md).
The limits above are part of the API contract, not conclusions inferred from
a failed numerical search.

## Complete article macro: E01-E10

The article source for this release is Michael Sebek, *Robust Hurwitz Stability of Quaternionic Polynomial Families from Finitely Many Value Ellipsoids*, **qB04 TAC version 4**, supplied as `qB04_TAC_v4.tex`. Its 60,289 source bytes have SHA-256

```text
2161a69813fece16d9fe35f32c352fcab1bcd606401d76723735c02f6e162450
```

The macro uses this particular source version. It covers the article's concrete examples, observation table, numerical illustrations and appendix sharp-constant examples. It does not claim that running the examples verifies all mathematical proofs, establishes priority, or implements a general symbolic elimination algorithm.

## Use the public entrypoint

The public launcher is `run_qellipsoid_paper`. With no arguments it prints
the catalogue and runs no study.

```matlab
catalogue = run_qellipsoid_paper();
A = run_qellipsoid_paper('all','Plots',true);
A.ok
A.export.ok
A.files.zip
assert(A.ok && A.export.ok);
```

`A` is ordinary portable data and is the saved result. The public launcher
does not construct private family or polynomial objects. The separate
internal toolbox provides its own launcher and native object views.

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

This exporter preserves the original MAT bytes and numerical source identity,
rebuilds text/JSON/CSV from saved data, and copies already recorded PNG/PDF
assets. It does not execute the ten cases or recompute figures. A separate
`OutputDir` can select a recovery destination. The export result records
current exporter identity separately from the original report. Missing
requested plot assets are reported rather than silently replaced.

## Run one article example as an ordinary script

The distribution supplies `examples/paper/E01.m` through `E10.m`. These execute in memory and leave variables available for inspection:

```matlab
root = fileparts(which('qellipsoid_setup'));
run(fullfile(root,'examples','paper','E07.m'))
paperCase
```

Editing a script is useful for exploration; its results then represent the
changed experiment, not necessarily the article's original parameter values.
