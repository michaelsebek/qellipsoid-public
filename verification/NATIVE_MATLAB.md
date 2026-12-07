# Completed native MATLAB acceptance — 5 December 2026

The author supplied the completed `qellipsoid_test_results.zip` from a fresh
run of **qellipsoid 0.1.0-rc.2**. The original archive is retained without
changes at [native/qellipsoid_test_results.zip](native/qellipsoid_test_results.zip).

| Item | Recorded result |
| --- | --- |
| Runtime | MATLAB 24.2.0.2773142 (R2024b) Update 2 |
| Platform | PCWIN64 |
| Public dependency | qstab 0.20.0-rc.2 |
| Personal classes visible | false |
| Main cases | 44 passed, 0 failed, 0 skipped |
| Native MathWorks quaternion input | passed |
| Saved numerical status | NATIVE_MATLAB_PUBLIC_OK; R.ok = true |
| Article checks / requested plots | passed / created |
| Export status | EXPORTED_SAVED_RESULTS; ok = true |
| Export errors / missing assets | none / none |

Every individual case status was checked. The supplied archive has seven
members and passes ZIP CRC checks. Its SHA-256 is:

```text
9b28937c8ff5ee9cdb432869cceb5b4e52f92c48e167510ba193d32e427c0a62
```

The original MAT SHA-256 matches the export sidecar:

```text
ce0ec967ec024db226756d6e92bcb5f341f7f813dc32092266bb7b31c2afd922
```

The native source manifest has 52 unique MATLAB files, all with recorded
SHA-256 values matching the supplied rc.2 distribution. The 0.1.0 source
delta is described separately in [RELEASE_COMPARISON.json](RELEASE_COMPARISON.json).

## Numeric and export checks

The actual native JSON was decoded and compared with the native MAT using
auxiliary GNU Octave 10.3.0: all **583 numeric/logical leaves** agreed exactly,
including **3 complex leaves** and **15 leaves containing nonfinite values**.
Numeric classes and tagged dimensions, struct/cell layouts and text also
agreed. This comparison checks the saved files; it does not repeat the
MATLAB regression suite or relabel an auxiliary computation as native.

The CSV has 121 rows and five columns and exactly matches the saved curves.
PNG and single-page PDF are valid, and the plotted curves/labels were inspected.

| Article quantity | Native saved value |
| --- | ---: |
| Literal observation-table error | 6.8375678852929151e-15 |
| Off-node normalized relative error | 1.1846961634309375e-15 |
| Computed/analytic curve maximum absolute error | 2.2204460492503131e-15 |
| Explicit physical-witness residual | 2.2204460492503131e-16 |
| General numerical family bracket | [0.63547157744756733, 0.66368192730460929] |
| Reconstructed-field bracket | [0, 0.66368192730460895] |
| Canonical rational enclosure | [66367/100000, 66369/100000] |

General numerical bounds retain their floating-point assurance. The exact
rational enclosure is a separately scoped canonical-template certificate.
The shape-only result keeps its physical-realizability condition.

## Interpretation and preserved provenance

`EXPORTED_SAVED_RESULTS` is the normal fresh-run export state: the runner
computes new results, saves its MAT, and asks the exporter to package that
new checkpoint. The exporter's `recomputedNumerics=false` means the export
step did not repeat the calculations.

The original MAT predates the returned convenience field `R.export`; the
separate export JSON supplies the export outcome. Both saved numerical and
export records are successful. The old static `about.nativeMATLABValidation`
text within this immutable native report describes the package at build time
and is superseded by this completed run.

The original rc.1 transcript and auxiliary fixtures remain historical evidence.
The independent focused JSON/export suites and detailed reconstruction suite
are not newly claimed as native runs. No CPU or further hardware information
was supplied.
