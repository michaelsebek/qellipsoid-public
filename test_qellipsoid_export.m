function T = test_qellipsoid_export(varargin)
% TEST_QELLIPSOID_EXPORT Check saved-report recovery, JSON and ZIP behavior.
%
%   Syntax
%     T = test_qellipsoid_export(Name,Value,...)
%
%   Inputs and options
%   No positional arguments. ReportFile and Verbose are listed below.
%
%   Outputs
%   T records completed export assertions. A failure raises an error.
%
%   Description
%    T=TEST_QELLIPSOID_EXPORT() validates the preserved historical report
%    shipped in verification/octave/qellipsoid_report.mat.
%    T=TEST_QELLIPSOID_EXPORT(Name,Value,...) selects its fixture and printing.
%
%    Name-value options and defaults:
%      ReportFile  <package>/verification/octave/qellipsoid_report.mat
%                  Saved public report fixture with the expected feedback
%                  curves, complex boundary diagnostics and plot assets.
%      Verbose     true  Print codec checks and the export summary.
%    The default fixture is historical auxiliary evidence. It is not relabelled
%    as a new native numerical run. Use the shipped fixture unless deliberately
%    testing another report with the same required diagnostic fields.
%
%    The test first runs TEST_QELLIPSOID_JSON. It then verifies byte-preserving
%    MAT recovery, complex values and original provenance; trailing-separator
%    output paths; fresh ZIP contents without stale or unrelated entries;
%    export of failed numerical records without promotion to a pass; JSON
%    write failures; missing plot diagnostics; in-place recovery; invalid MAT
%    rejection; and preservation of RNG, path and current directory.
%
%    T.codec contains the serialization report, T.checks lists completed
%    export checks, and T.ok is true only after all assertions pass. T.runtime,
%    T.isNativeMATLAB and T.elapsed describe this export-test execution.
%    A failing assertion raises an error rather than returning a partial T.
%    Temporary output directories are removed with onCleanup; the original
%    fixture MAT is never modified. No stability solver, article calculation,
%    general numerical regression suite or plot rendering is called.
%
%    Example:
%      T=test_qellipsoid_export('Verbose',true);
%      assert(T.ok && T.codec.ok);
%      disp(T.checks);
%
%    See also test_qellipsoid_json, export_qellipsoid_results,
%        run_qellipsoid_public, export_qellipsoid_paper_results.
root=fileparts(mfilename('fullpath'));
o=qellipsoid.internal.options(struct('ReportFile',fullfile(root,'verification','octave','qellipsoid_report.mat'),...
    'Verbose',true),varargin{:});
before=rng;oldPath=path;oldDir=pwd;timer=tic;
work=tempname;mkdir(work);cleanup=onCleanup(@()removeTree(work)); %#ok<NASGU>
T=struct('schema','qellipsoid.export-tests.1','runtime',version,...
    'isNativeMATLAB',exist('OCTAVE_VERSION','builtin')==0,'codec',[],...
    'checks',{{}},'ok',false,'elapsed',0);
T.codec=test_qellipsoid_json('ReportFile',o.ReportFile,'Verbose',o.Verbose);
must(T.codec.ok,'JSON codec regression failed.');
sourceBytes=readBytes(o.ReportFile);L=load(o.ReportFile,'R');original=L.R;

% Recovery into a new directory, with trailing separator.
out=fullfile(work,'recovered');
E=export_qellipsoid_results(o.ReportFile,'OutputDir',[out filesep],'Verbose',false);
must(E.ok&&E.numericalRunOK==original.ok&&~E.recomputedNumerics,'Saved-report recovery failed.');
must(isequal(sourceBytes,readBytes(o.ReportFile))&&isequal(sourceBytes,readBytes(E.files.mat)),...
    'Recovery changed the original MAT bytes.');
must(strcmp(E.files.zip,[out '.zip']),'Trailing separator produced a wrong archive name.');
J=qellipsoid.internal.jsonRestore(jsondecode(fileread(E.files.json)));
must(strcmp(J.package.version,original.package.version)&&strcmp(J.status,original.status),...
    'Recovery relabelled the original package or numerical status.');
must(isequal(J.article.familyRadius.boundReport.boundaryArgument,...
    original.article.familyRadius.boundReport.boundaryArgument),'Imaginary boundary argument was lost.');
currentPackage=qellipsoid.about();
must(strcmp(E.exporter.version,currentPackage.version),'Exporter version was not recorded separately.');
T.checks{end+1}='recovery preserves MAT bytes, complex values and numerical provenance';
T.checks{end+1}='output path with trailing separator creates the correct ZIP';

% Fresh archive excludes both an obsolete ZIP entry and unrelated disk files.
writeFile(fullfile(work,'obsolete.txt'),'obsolete archive entry');
zip(E.files.zip,{'obsolete.txt'},work);
writeFile(fullfile(out,'unrelated.txt'),'unrelated output directory file');
E=export_qellipsoid_results(o.ReportFile,'OutputDir',out,'Verbose',false);
unpack=fullfile(work,'unpacked');mkdir(unpack);unzip(E.files.zip,unpack);
must(~isfile(fullfile(unpack,'obsolete.txt'))&&~isfile(fullfile(unpack,'unrelated.txt')),...
    'Stale or unrelated files leaked into results ZIP.');
for k=1:numel(E.archiveEntries),must(isfile(fullfile(unpack,E.archiveEntries{k})),'Expected archive entry is missing.');end
T.checks{end+1}='fresh ZIP excludes stale and unrelated files';

% Export success must not change a failed numerical record.
failed=fullfile(work,'failed_source');mkdir(failed);R=original;
R.ok=false;R.status='REGRESSION_FIXTURE_FAILED';R.article=[];R.articleError=[];
saveReport(fullfile(failed,'qellipsoid_report.mat'),R);
F=export_qellipsoid_results(fullfile(failed,'qellipsoid_report.mat'),'Verbose',false);
must(F.ok&&~F.numericalRunOK&&strcmp(F.numericalStatus,R.status),...
    'Export incorrectly promoted a failed numerical result.');
T.checks{end+1}='export success does not turn a failed numerical run into a pass';

% A JSON write failure still leaves MAT/TXT/diagnostic JSON/ZIP available.
broken=fullfile(work,'json_blocked');mkdir(broken);mkdir(fullfile(broken,'qellipsoid_report.json'));
F=export_qellipsoid_results(o.ReportFile,'OutputDir',broken,'Verbose',false);
must(~F.ok&&~F.jsonWritten&&isfile(F.files.zip),'JSON failure did not produce the remaining diagnostic archive.');
must(isfile(fullfile(broken,'qellipsoid_json_error.txt')),'JSON error diagnostic is absent.');
must(isequal(sourceBytes,readBytes(F.files.mat)),'JSON failure damaged the MAT report.');
must(~any(strcmp(F.archiveEntries,'qellipsoid_report.json')),'Failed/stale JSON was included in ZIP.');
T.checks{end+1}='JSON failure preserves MAT and produces a diagnostic ZIP';

% Missing plot assets must be explicit, not silently counted as complete.
missing=fullfile(work,'missing_assets');mkdir(missing);R=original;R.article.plotFiles={};
saveReport(fullfile(missing,'qellipsoid_report.mat'),R);
F=export_qellipsoid_results(fullfile(missing,'qellipsoid_report.mat'),'Verbose',false);
must(~F.ok&&numel(F.missingAssets)==2&&isfile(F.files.zip),'Missing plots were not diagnosed.');
must(isfile(fullfile(missing,'article_contact_curves.csv')),'Stored curves did not regenerate CSV.');
T.checks{end+1}='missing saved plots are explicit and stored CSV is recovered';

% Recovery in place never rewrites the checkpoint MAT.
bytes=readBytes(fullfile(missing,'qellipsoid_report.mat'));
export_qellipsoid_results(fullfile(missing,'qellipsoid_report.mat'),'Verbose',false);
must(isequal(bytes,readBytes(fullfile(missing,'qellipsoid_report.mat'))),'In-place export rewrote the MAT.');
T.checks{end+1}='in-place recovery keeps original MAT bytes';

% Wrong MAT schema is rejected without a solver fallback.
Z=1;invalid=fullfile(work,'invalid.mat');save(invalid,'Z');
caught=false;try,export_qellipsoid_results(invalid,'Verbose',false);
catch problem,caught=strcmp(problem.identifier,'qellipsoid:export:Report');end
must(caught,'Invalid saved report schema was not rejected.');
T.checks{end+1}='invalid MAT schema is rejected';
must(isequal(before,rng)&&strcmp(oldPath,path)&&strcmp(oldDir,pwd),'Exporter changed RNG, path, or cwd.');
T.checks{end+1}='RNG, path and working directory remain unchanged';
T.ok=true;T.elapsed=toc(timer);
if o.Verbose,fprintf('Export checks: %d passed; no numerical recalculation (%.2fs).\n',numel(T.checks),T.elapsed);end
end
function saveReport(path,R)
if exist('OCTAVE_VERSION','builtin'),save('-mat7-binary',path,'R');
else,save(path,'R','-v7');end
end
function bytes=readBytes(path)
fid=fopen(path,'rb');if fid<0,error('qellipsoid:exportTest:Read','Cannot read test file.');end
cleanup=onCleanup(@()fclose(fid));bytes=fread(fid,Inf,'*uint8');clear cleanup
end
function writeFile(path,text)
fid=fopen(path,'w');if fid<0,error('qellipsoid:exportTest:Write','Cannot write test file.');end
cleanup=onCleanup(@()fclose(fid));fprintf(fid,'%s',text);clear cleanup
end
function removeTree(path)
if isfolder(path),rmdir(path,'s');end
end
function must(tf,message)
if ~all(tf(:)),error('qellipsoid:exportTest:Failure','%s',message);end
end
