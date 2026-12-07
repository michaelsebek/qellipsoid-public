# Original native PUBLIC results, 7 December 2026

Both result ZIPs are the author's original, byte-preserved MATLAB exports.
They identify the tested candidate as 0.1.1-rc.2, MATLAB R2024b Update 2,
PCWIN64 and public qstab 0.20.0-rc.2.

| Archive | Native result | SHA-256 |
|---|---|---|
| qellipsoid_test_results.zip | 44 passed, 0 failed, 0 skipped; focused article and export passed | 949e6bd9e81c8db9103045ae2005a1bf2228dbc4601d923b4165d11a82d6acbb |
| qellipsoid_paper_results.zip | E01-E10, 76 scalar checks, plots and export passed | 255f80b9e150d3a04afd6c1f912c9c88c3e7741dab14edc3ccdbff2ced6c402b |

The companion audits compare MAT/JSON, CSV, export receipts, source manifests
and saved figures. They read saved data and do not rerun numerical models.
Absolute Windows paths inside the original reports describe the actual run.
Use this directory's files when reviewing the preserved evidence.

The accepted installer was qellipsoid_public_0_1_1_rc2.zip, SHA-256
`cf34910fac33794ca6ae7ed03c1d3af900fe973a7c047c03b4f0d993c79995f5`.
Candidate copies of the three changed MATLAB metadata/index files are kept
as `.m.txt` records. The remaining 75 MATLAB files in final 0.1.1 are byte
identical. See ../RELEASE_COMPARISON.json for exact per-file hashes.
