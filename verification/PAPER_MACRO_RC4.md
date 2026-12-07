# Article macro: rc.4 development verification

Checked 6 December 2026. This record reports auxiliary GNU Octave testing; it is not native MATLAB acceptance.

The new public and internal launchers implement all concrete examples, three figures and the literal five-row feedback table in the pinned qB04 TAC v4 manuscript. E09 and E10 also exercise the sharp angular and frequency error factors in its appendix. A catalogue lists all ten cases, with source labels; numerical checks do not replace the article's general theorem proofs.

## Observed results

- All ten examples passed 76 scalar numerical checks.
- Five figure pairs (PNG and PDF), ten CSV files, MAT, JSON, text and an export receipt were produced: 24 files in the result ZIP. ZIP CRC checks passed.
- The full run preserved selected dependency source identities. Its manifest recorded 103 package executables, 42 selected core files and 109 qstab dependency files at the time of this auxiliary run. Later documentation edits are separately identified by the final release manifest.
- Seventeen native family views, comprising seventeen nominal qpols and 110 generator qpols, await native MATLAB validation. They are explicitly skipped in Octave.
- Thirteen launcher contract checks passed: catalogue only, selection/option rejection, no unintended file creation, complete coverage, code identity, path/RNG/current-folder preservation, tagged JSON special values, explicit-directory overwrite rejection, repeated default names and preservation of the first checkpoint.
- Seven re-export checks passed with qstab absent from the path. Original and copied MAT files were byte-identical; source identity was retained independently of exporter identity; path/RNG/current folder were unchanged; a missing PDF was diagnosed and a partial diagnostic ZIP was still produced.
- After that full numerical run, nine targeted recovery checks passed for the final helper revisions: a directory at the intended ZIP path is rejected and preserved; default re-export chooses a fresh name; Windows-recorded plot paths are correctly recovered from colocated assets on Linux; original/copy MAT bytes and the environment are unchanged; no numerical dependency is required. The relocated 24-file ZIP passed CRC checks. These changes affect export guards and path parsing only. The JSON audit retains both the helper hashes used in the full numerical run and the final shipped helper hashes.

## Evidence semantics

The unit-ball and feedback analytic certificates are the existing narrow canonical templates. Generic radius bounds remain floating-point numerical evidence. The noisy-radius bound retains its externally justified global-floor and radius assumptions. The singular cubic example uses the article's cubic Hurwitz determinant and explicit contact witnesses; a limited search is not used to invent a lower bound. Stored source and exporter identities remain separate during re-export.

The ordinary article reports never contain native objects. A second launcher output supplies optional qellipsoidfamily/qpol views; in native MATLAB their nominal and every generator component matrix are checked with the declared grade.
