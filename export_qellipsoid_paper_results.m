function [E,R]=export_qellipsoid_paper_results(matPath,varargin)
%EXPORT_QELLIPSOID_PAPER_RESULTS Re-export a saved article run without solving.
%
%   Syntax
%     E = export_qellipsoid_paper_results(matPath)
%     [E,R] = export_qellipsoid_paper_results(matPath,Name,Value,...)
%
%   Inputs and options
%   matPath is an existing paper-run MAT path; OutputDir is the only
%   name/value option. No solver or model inputs are accepted.
%
%   Outputs
%   E is the new export receipt and R is the unchanged saved report.
%
%   Description
%   E=EXPORT_QELLIPSOID_PAPER_RESULTS(MATPATH) reads the numerical checkpoint
%   written by RUN_QELLIPSOID_PAPER or RUN_QELLIPSOID_TOOLBOX_PAPER and creates
%   a fresh result directory and ZIP. [E,R]=... also returns the original
%   saved ordinary report, without changing its package, status or manifest.
%
%   Name-value option:
%     OutputDir  ''  Default is MATPATH's directory followed by _reexport;
%                    an existing name gains a timestamp and counter. An
%                    explicit directory must be empty or not yet exist.
%
%   The source MAT is copied byte-for-byte; it is never resaved. CSV, tagged
%   JSON and text are regenerated solely from its stored values. PNG/PDF
%   files are copied from beside MATPATH, falling back to their recorded
%   locations. No solver, contact calculation, plot rendering, class import
%   or random sampling is performed. Keep stored images beside the MAT when
%   moving a run. Missing requested plot files give E.ok=false and a partial
%   diagnostic ZIP when the remaining files can be written.
%
%   E.status='EXPORTED_SAVED_PAPER_RESULTS' indicates a complete export.
%   E.files gives the new MAT, JSON, text, CSV, plot and ZIP paths.
%   E.sourcePackage and E.sourceStatus describe the saved experiment;
%   E.exporter separately identifies this export utility's installation.
%   E.sourceMatSha256 identifies the original checkpoint. The original R
%   may contain historical output paths; E.files identifies the new copies.
%   A successful export says nothing new about the numerical result R.ok.
%
%   Example (create a small saved run, then re-export its stored values):
%     R = run_qellipsoid_paper('E01','Plots',false,'OutputDir',tempname);
%     assert(R.ok && R.export.ok);
%     E = export_qellipsoid_paper_results(R.files.mat,'OutputDir',tempname);
%     assert(E.ok); disp(E.files.zip);
%
%   See also run_qellipsoid_paper, export_qellipsoid_results,
%       export_qellipsoid_toolbox_paper_results.
[E,R]=qellipsoid_paper_export('public',fileparts(mfilename('fullpath')),matPath,false,varargin{:});
end
