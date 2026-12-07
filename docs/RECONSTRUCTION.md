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

The reconstruction implementation is covered by the accepted native
0.1.1-rc.2 candidate run on 7 December 2026 in MATLAB R2024b Update 2 on
Windows with public qstab 0.20.0-rc.2. All 44 main regression cases passed
without failures or skips, and the separate E01-E10 article run passed
76 scalar checks, plots and export. Final 0.1.1 changes release metadata
and public documentation while preserving that numerical implementation.

The separate detailed reconstruction suite in `tests/test_reconstruction_details.m` retains its explicitly auxiliary GNU Octave 10.3 evidence; it is not relabelled as a native run.
See the [current release status](../verification/RELEASE_STATUS.md) for the
source comparison and the scope of each record. All recovery and shape
diagnostics have `isCertificate=false`.
