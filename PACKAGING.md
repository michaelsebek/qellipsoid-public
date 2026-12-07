# Distribution integrity

The installable archive has one top-level directory, `qellipsoid_public`.
Its contents belong at the root of a source repository. The public package
contains no private native adapters or internal object classes.

`MANIFEST.sha256` uses paths relative to this package/repository root and
covers every distributed file except the manifest itself. Verify from that
root, for example with `sha256sum -c MANIFEST.sha256`. The final-release
manifest format is independent of the name of the extraction parent.

Current native evidence is in `verification/RELEASE_STATUS.md` and the
original archives under `verification/native_20261207`. The accepted source
candidate is 0.1.1-rc.2; the exact comparison with final 0.1.1 is recorded in
`verification/RELEASE_COMPARISON.json`. Earlier verification records retain
their historical versions and are not rewritten as new native results.

`docs/GUIDE.md` and the MATLAB help blocks generate `docs/MANUAL.md`, the
offline HTML/PDF manuals and `docs/HELP_INDEX.json`. See
`docs/BUILD_DOCUMENTATION.md` to rebuild documentation.
