# ROBOPROX funding and documentation correction

Software: qellipsoid public **0.1.1**. Correction: **ROBOPROX-20261207.1**.
Prepared: **7 December 2026**.

## Funding acknowledgement

This work was co-funded by the European Union under the project ROBOPROX (reg. no. CZ.02.01.01/00/22_008/0004590).

## Scope

This corrects an omitted funding acknowledgement in the published software
documentation. README, CFF abstract, Zenodo description, publication text and
the HTML/PDF manual now include the exact statement supplied by the author.
The author, MIT license, mathematical scope and software version are unchanged.

The working source is based on GitHub main commit
`6fc4f87082088638c0509e88a1c916148fd896b9` (published DOI metadata).
The original release tag v0.1.1 points to
`b552a5dd1812a571bf1da0ada429606184eb1cfb` and is retained.

Every MATLAB .m file and every pre-existing file in verification/ are
preserved byte for byte. Original native reports continue to identify the
tested candidate 0.1.1-rc.2. No new native numerical run is claimed.
The current correction audit is verification/ROBOPROX_CORRECTION.json.
MANIFEST.sha256 describes this corrected working distribution.

## Publication

The updated source files are intended for the current main branch.
The existing GitHub release body and Zenodo description need a separate
metadata edit; changing main does not update those published descriptions.

The corrected complete supplementary distribution is named
qellipsoid_public_0_1_1_ROBOPROX.zip. The updated standalone manual is
qellipsoid_manual_ROBOPROX.pdf. These distinct names preserve the original
release assets and the automatically archived GitHub source ZIP.

For Zenodo, use the existing record https://zenodo.org/records/24928124.
Its version DOI remains 10.5281/zenodo.24928124; the concept DOI is
10.5281/zenodo.24928123. Metadata correction does not require a new version.
The current minor-file-correction workflow can add the supplementary files
if Edit published files is available to the record owner. If unavailable,
publish the metadata correction first and resolve file supplementation
separately. Do not silently substitute different bytes for the old archive.

These are preparation and publication instructions. Remote completion must
be confirmed by reading the actual public pages and downloaded files.
