# qstab Ellipsoids: public MATLAB package

**Version 0.1.1 · namespace `qellipsoid` · MIT license.**

Correlated ellipsoidal uncertainty for scalar continuous-time quaternion
polynomials, four-dimensional value geometry, finite boundary reconstruction
and Hurwitz stability bounds. Geometry uses ordinary real/complex coefficient
vectors or component structures. Stability uses the separately installed
[public qstab package](https://github.com/michaelsebek/qstab-public).
No private polynomial or quaternion classes are required.

## Funding acknowledgement

This work was co-funded by the European Union under the project ROBOPROX (reg. no. CZ.02.01.01/00/22_008/0004590).

## Install and run

Extract `qellipsoid_public` and install `qstab_public` beside it. In MATLAB,
select `qellipsoid_public` as the Current Folder and run:

```matlab
qellRoot = pwd;
assert(isfile(fullfile(qellRoot,'qellipsoid_setup.m')));
qstabRoot = fullfile(fileparts(qellRoot),'qstab_public');
assert(isfile(fullfile(qstabRoot,'src','+qstab','isstable.m')));
addpath(fullfile(qstabRoot,'src'));
addpath(qellRoot);
installInfo = qellipsoid_setup;
assert(installInfo.geometryReady && installInfo.stabilityReady);
catalogue = run_qellipsoid_paper(); % catalogue only
qellipsoid_doc;                   % complete offline manual
```

If the packages are stored elsewhere, set their two root paths explicitly.
Setup applies to the current session. Add the connection commands to your
startup configuration if required. The [Czech installation note](CTI_ME.txt)
also gives the author's existing Windows layout.

## First calculation

```matlab
F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
    'Weight',[2 .25;.25 1],'Radius',.25);
[P,memberInfo] = qellipsoid.member(F,[.10;-.05]);
memberInfo.cost        % sqrt(.02)
memberInfo.admissible  % true
[bounds,radiusInfo] = qellipsoid.stabilityradius(F);
radiusInfo.status
```

Polynomial components use ascending powers and the order `1,i,j,k`.
`P` is ordinary component data. A local contact, a numerical radius interval
and an operating-family stability decision have separate report meanings.

## Documentation and examples

- [Complete offline HTML manual](docs/index.html).
- [Complete PDF manual](docs/qellipsoid_manual.pdf).
- Standard MATLAB help, including `help qellipsoid.family` and
  `help qellipsoid.stabilityradius`.
- `qellipsoid_doc` opens HTML; `qellipsoid_doc('pdf')` opens PDF.
- Eight learning scripts P01-P08 and ten article scripts E01-E10.
- [Article coverage](docs/ARTICLE_COVERAGE.md), [API](docs/API.md),
  [quick start](docs/QUICKSTART.md) and [JSON interchange](docs/JSON_FORMAT.md).

The manual reference is generated from the shipped MATLAB help. Python and
LaTeX are needed only to rebuild documentation, not to use the package.

## Tests and recorded native validation

```matlab
R = run_qellipsoid_public('Plots',true);
A = run_qellipsoid_paper('all','Plots',true);
assert(R.ok && R.export.ok);
assert(A.ok && A.export.ok);
R.files.zip
A.files.zip
```

The `0.1.1-rc.2` candidate was accepted on 7 December 2026 in native
MATLAB R2024b Update 2 on Windows, with public qstab `0.20.0-rc.2`:

- **44 regression cases passed, 0 failed, 0 skipped**, with the focused
  feedback example, plots and export.
- **All ten article cases passed**, with **76 scalar checks**, ten CSV
  tables, five PNG/PDF figure pairs and complete export.

These are separate runs. Final `0.1.1` packaging changes metadata and public
documentation; all numerical algorithms, test bodies and exporters retain
the accepted source implementation. Original native reports remain unchanged
in [verification/native_20261207](verification/native_20261207/README.md).
See [release status](verification/RELEASE_STATUS.md) for exact evidence and
[source comparison](verification/RELEASE_COMPARISON.json) for final changes.

## Model and interpretation

A family may be given by shared real generators and an SPD metric, a real
coefficient factor, or a possibly singular PSD coefficient shape. Right
evaluation keeps opposite quaternion directions distinct. Contact respects
range constraints; infinity is handled separately as fixed-degree loss.
The operating radius is distinct from the unit-budget shape and absolute
contact budgets. A recovered boundary field does not identify a unique
coefficient family or original physical parameters.

General radius results are floating-point bounds and diagnostics. Inspect
the status and assumptions; no general outward-rounded anisotropic proof
or automatic semidefinite coefficient lift is claimed. Narrow analytic
certificates for canonical examples are explicitly identified. The supported
setting is scalar continuous-time polynomial families; matrix polynomials
and discrete-time uncertainty remain outside this package.

## Citation and license

[CITATION.cff](CITATION.cff) describes this software. Cite the qellipsoid
version actually used, the qstab version used for stability and the relevant
mathematical manuscript separately. The qstab DOI identifies the dependency.
Version 0.1.1 is archived on Zenodo:
[10.5281/zenodo.24928124](https://doi.org/10.5281/zenodo.24928124).
Use this version DOI when citing calculations performed with version 0.1.1.
The [concept DOI 10.5281/zenodo.24928123](https://doi.org/10.5281/zenodo.24928123)
identifies all versions of this software.

Copyright 2026 Michael Šebek. Released under the [MIT license](LICENSE).

Funding and documentation correction: **ROBOPROX-20261207.1**. See
[the correction record](release/FUNDING_CORRECTION.md). The software version
remains 0.1.1; the original published tag and native reports are preserved.
