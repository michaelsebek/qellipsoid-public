function [R,Objects] = run_qellipsoid_paper(selection,varargin)
%RUN_QELLIPSOID_PAPER Run the complete numerical examples of qB04 TAC v4.
%
%   Syntax
%     catalogue = run_qellipsoid_paper()
%     R = run_qellipsoid_paper(selection,Name,Value,...)
%     [R,Objects] = run_qellipsoid_paper(selection,Name,Value,...)
%
%   Inputs and options
%   selection is 'all', one E01--E10 identifier, or a cell vector of them.
%   Omit it (or use 'list'/'catalogue') for the catalogue; no catalogue
%   options are allowed. Name/value defaults for runs are listed below.
%
%   Outputs
%   R is the catalogue or ordinary case report. In this public launcher,
%   Objects is an empty struct array; it contains no native object views.
%
%   Description
%   CATALOGUE=RUN_QELLIPSOID_PAPER() lists E01--E10 without running a case
%   or writing a file. R=RUN_QELLIPSOID_PAPER('all') runs all ten cases.
%   R=RUN_QELLIPSOID_PAPER('E06') runs one case; a cell row of identifiers
%   selects several cases in the stated order. Identifiers are case-insensitive.
%
%   The source is Robust Hurwitz Stability of Quaternionic Polynomial
%   Families from Finitely Many Value Ellipsoids, qB04_TAC_v4.tex. R.source
%   records its SHA-256, section labels and case coverage. The macro covers
%   the three figures, the literal feedback table, the isotropic quadratic,
%   invisible correlations, the noisy-radius example and the discontinuity
%   example. Two appendix cases check the sharp error-amplification factors.
%
%   Name-value options (complete, nonduplicated pairs):
%     OutputDir  ''     Default: qellipsoid_paper_results beside this file.
%     Plots      true   Save the requested case figures as PNG and PDF.
%     Export     true   Save ordinary reports as MAT, tagged JSON and text,
%                      per-case numeric CSV files and a results ZIP.
%     MaxTime    12     Positive cooperative time budget in seconds for each
%                      generic radius search. It is not a certified cutoff.
%     Verbose    true   Print one result line per case and the final status.
%   Plots=true requires Export=true. Use both false for an in-memory run.
%   An explicitly supplied OutputDir must be empty or new. The default
%   gains a timestamp and counter on repeated runs, preserving earlier files.
%
%   R.cases contains ordinary real component data, checks, analytic
%   references, computed witnesses, tables and interpretation. R.ok covers
%   numerical checks and requested plots; R.export.ok is separate. A failed
%   case is recorded and the remaining selected cases continue. The MAT
%   checkpoint is authoritative; R.export is returned after that checkpoint.
%   R.sourceManifest identifies every shipped executable; selectedCoreManifest
%   and dependenciesBefore/After hash the active core and qstab sources.
%   R.nativeAcceptance is false in GNU Octave. No custom classes, Symbolic
%   Math Toolbox or private qstab APIs are used. Public qstab is needed for
%   the two generic stability searches. Objects is always an empty struct;
%   native qpol views are supplied by RUN_QELLIPSOID_TOOLBOX_PAPER instead.
%
%   Numerical contacts and sampled curves are not global certificates.
%   Analytic references are explicitly labelled, with separate exact
%   bounded-integer enclosures only for the two articlecertificate models.
%   No manuscript or previously saved experiment is modified.
%
%   Examples:
%     run_qellipsoid_paper()
%     R=run_qellipsoid_paper('all','OutputDir',fullfile(tempdir,'qell_paper_1'));
%     assert(R.ok && R.export.ok);
%     C=run_qellipsoid_paper('E01','Plots',false,'Export',false);
%     C.cases(1).data.positiveContact
%
%   See also export_qellipsoid_paper_results, run_qellipsoid_article,
%       run_qellipsoid_public,
%       qellipsoid.example, qellipsoid.articlecertificate.
if nargin==0,selection='list';end
[R,Objects]=qellipsoid_paper_impl('public',fileparts(mfilename('fullpath')),selection,varargin{:});
end
