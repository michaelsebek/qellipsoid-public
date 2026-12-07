# Historical record retained from rc.1

The text below records the 4 December 2026 auxiliary run as it was documented
then. Current native-test and corrected-export status is in [VALIDATION.md](VALIDATION.md).
On 5 December the JSON/TXT export was regenerated from the unchanged historical
MAT using the corrected exporter; no numerical values were recomputed. The old
JSON had lost imaginary components and some small residuals.

---

# Validation record — qstab Ellipsoids 0.1.0-rc.1

Candidate date: **4 December 2026**. This record distinguishes executed GNU
Octave checks from the native MATLAB acceptance that is still pending.

## Executed environment

- Runtime: **GNU Octave 10.3.0**, x86_64-conda-linux-gnu.
- Public dependency: **qstab 0.20.0**.
- Frozen qstab source commit: `7d2532fc7e11cceca300aaa7cd93d82c9a7cbd26`.
- Component data only in the main checks; no personal qpol or mquaternion classes.
- Native MATLAB: **not available and not executed**.
- Intended next acceptance environment: MATLAB R2024b with public qstab 0.20.0.

## Complete public acceptance run

`run_qellipsoid_public('Plots',true)` completed with:

**43 passed, 0 failed, 1 skipped.**

Status: `AUXILIARY_OCTAVE_OK_NATIVE_MATLAB_PENDING`.
The skipped case was the optional native MathWorks quaternion input adapter.
The main run, article calculation, plotting, and report export took
approximately 47.5 seconds on this auxiliary runtime. Time-dependent
lower bounds can differ between machines; the saved result is one actual run.

The runtime assertions also confirmed restoration of the caller's RNG state,
MATLAB/Octave path, and current working directory. Repeated-archive handling was
checked with an obsolete ZIP entry and an unrelated output-directory file:
neither appeared in the newly generated six-file results archive. The output
path deliberately ended in a directory separator, and the archive was correctly
created beside that directory.

All **47 tested .m source files** matched their recorded SHA-256 values
when packaging. Their paths and hashes are in the JSON/MAT report. The package
manifest also covers documentation and verification artifacts.

### Observed article results

| Quantity | Actual auxiliary run |
|---|---:|
| Literal five-matrix table error, Frobenius over entries | 3.6418023e-15 |
| Maximum off-node normalized relative shape error | 1.18469616e-15 |
| Maximum absolute error against both contact-curve formulas | 2.44249065e-15 |
| Numerical family radius lower bound | 0.635471577447567 |
| Numerical family radius upper contact | 0.663681927304609 |
| Shape-only field lower bound | 0 |
| Shape-only field upper contact | 0.663681927304609 |
| Numerical contact frequency | 0.259921056728576 |
| Explicit physical gain budget | 0.66368192730461 |
| Explicit physical witness residual | 2.22044605e-16 |
| Difference from minimum-norm gain witness | 0 |
| Plot export | created |

The analytic reference is `omega*=2^(1/3)-1` and
`r*^2=8-6*2^(1/3)`. The explicitly scoped canonical certificate encloses the
radius between the exact rationals `66367/100000` and `66369/100000`.
The generic numerical radius is **not** relabelled as that exact certificate.
The shape-only bracket is conditional on physical realizability and has no
invented physical-parameter witness.

The operating radius `0.68` admits the reconstructed boundary member.
The regression test confirms `robuststable=0` with an admissible witness.

## Separate reconstruction checks without qstab

`test_reconstruction_details` and `example_qellipsoid_reconstruction` also ran
with **no qstab on the path**. The separate report records:

- **230** direct/reconstructed shape comparisons.
- **150** normalized noisy-shape comparisons.
- Degrees 0 through 4, including off-node and normalized infinity values.
- Observation ranks: **10, 35, 69, 103, 137**.
- Independent linear checks: **0, 15, 21, 27, 33**.
- Coefficient-shape nullities: **0, 1, 9, 33, 73**.
- Largest relative forward/reconstruction discrepancy:
  **2.45466056e-15**.
- Literal manuscript table, modified-cache rejection, consistent and invalid
  supplied lifts, and the conditional noisy-radius fractions `375/1136` and
  `375/1114`.
- RNG, path, and current working directory unchanged after execution.

These are finite computational checks. They do not prove the observation-error
bound or physical realizability for arbitrary input; the mathematical
assumptions remain explicit in the API.

## Files recording the run

- [Main TXT report](octave/qellipsoid_report.txt)
- [Main JSON report with source hashes](octave/qellipsoid_report.json)
- [Main MAT report preserving nonfinite values](octave/qellipsoid_report.mat)
- [Reconstruction detail report](octave/reconstruction_details.json)
- [Contact-curve CSV](octave/article_contact_curves.csv)
- [Contact-curve PNG](octave/article_contact_curves.png)
- [Contact-curve PDF](octave/article_contact_curves.pdf)

The report paths identify the actual auxiliary build environment. They are
provenance metadata, not installation requirements or hard-coded source paths.

## Pending native acceptance

In the existing PUBLIC MATLAB session, add the package root and the public
qstab `src` directory, then run:

```matlab
R = run_qellipsoid_public('Plots',true);
R.status
assert(R.ok);
```

The default output is `qellipsoid_test_results.zip` in the package root.
A successful native run reports `NATIVE_MATLAB_PUBLIC_OK`; an unavailable
optional MathWorks quaternion class may still be a documented skip.
If plotting is unavailable, the requested plot failure is retained and makes
the overall run fail; run with `Plots=false` for an explicitly plot-free check.

This candidate remains **0.1.0-rc.1** until native results are reviewed.
No native MATLAB pass, public GitHub publication, or new Zenodo DOI is claimed.
