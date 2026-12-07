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
