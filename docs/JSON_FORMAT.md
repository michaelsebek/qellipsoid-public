# JSON report format - 0.1.1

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

On 7 December 2026, candidate 0.1.1-rc.2 completed both native public runners
in MATLAB R2024b Update 2 on Windows with public qstab 0.20.0-rc.2: 44
regression cases passed without failures or skips, and the separate E01-E10
article run passed 76 scalar checks. Both exports completed, including the
seven-file regression archive and 24-file complete-article archive.

The new source MAT hashes match their export receipts. Independent file
checks found the tagged JSON and CSV consistent with the saved MAT arrays.
These comparisons read saved data and are not additional numerical solver
runs. Final 0.1.1 retains the accepted exporters and preserves the original
candidate reports unchanged. See the
[current release status](../verification/RELEASE_STATUS.md).

### Earlier native record: 5 December 2026

The 5 December 2026 native 0.1.0-rc.2 run in MATLAB R2024b Update 2 completed
the full public runner and produced the seven-file results archive. The
exported JSON was compared with its original MAT: all 583 numeric/logical
leaves agreed exactly, including three complex and 15 nonfinite-containing
leaves. Decoding/comparison was an auxiliary file check, not a new native
solver run. That earlier acceptance remains tied to its archived source version; current help changes do not relabel it.
See [VALIDATION.md](../verification/VALIDATION.md).
