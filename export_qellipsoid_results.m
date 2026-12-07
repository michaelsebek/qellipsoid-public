function E = export_qellipsoid_results(matFile,varargin)
% EXPORT_QELLIPSOID_RESULTS Export a saved public report without recomputation.
%
%   Syntax
%     E = export_qellipsoid_results()
%     E = export_qellipsoid_results(matFile,Name,Value,...)
%
%   Inputs and options
%   matFile is an existing saved public-run MAT path. Defaults and
%   supported name/value options are listed below.
%
%   Outputs
%   E is the export receipt; it does not replace the original numerical R.
%
%   Description
%    E=EXPORT_QELLIPSOID_RESULTS() reads this package's
%    qellipsoid_test_results/qellipsoid_report.mat.
%    E=EXPORT_QELLIPSOID_RESULTS(MATFILE,Name,Value,...) uses the specified
%    saved scalar R with schema qellipsoid.public-run.1. The source may be an
%    older rc.1 checkpoint left by the former MATLAB complex-JSON error.
%
%    Name-value options and defaults:
%      OutputDir  directory containing MATFILE
%                 Existing or new result directory. Generated named JSON,
%                 text, CSV, export receipt and ZIP can be replaced. Unrelated
%                 files in that directory are excluded from the new archive.
%      Verbose    true  Print export status, paths and diagnostics.
%    A missing or malformed MAT report raises an input error; the function
%    never falls back to recalculating a model or rerunning a test suite.
%
%    The source MAT is preserved byte-for-byte, including when exporting in
%    place. Stored curve numbers regenerate CSV. Previously saved PNG/PDF
%    files are copied; they are not rerendered. JSON preserves complex and
%    nonfinite values through the package's tagged numerical representation.
%    The original package, runtime, status and sourceManifest remain those of
%    the saved experiment. Current exporter identity is kept separately in
%    qellipsoid_export.json. No stability, article, sampling or plot calculation
%    is performed and no user classes are initialized or cleared.
%
%    E.ok and E.status concern EXPORT completeness only. A complete export has
%    status EXPORTED_SAVED_RESULTS; a recoverable missing asset or JSON error
%    has EXPORTED_WITH_ERRORS and a diagnostic ZIP containing available files.
%    E.numericalRunOK and E.numericalStatus retain the original numerical
%    outcome. Export success cannot make a failed experiment pass.
%    E.files gives MAT, JSON, text, export-receipt and ZIP paths;
%    E.archiveEntries lists the actual intended archive contents. Inspect
%    E.jsonWritten, E.missingAssets and E.errors when E.ok is false.
%    E.sourceMatSHA256 identifies the input; E.exporter and exportRuntime
%    identify the exporting installation. recomputedNumerics is false.
%
%    A ZIP creation/move failure raises qellipsoid:export:Archive while leaving
%    the source MAT and individual report files available. The archive is built
%    fresh so obsolete entries from a previous ZIP do not survive. Ordinary
%    finite integer double vectors may follow JSON row/column conventions;
%    the unchanged MAT is authoritative for exact native layout.
%
%    Example (after RUN_QELLIPSOID_PUBLIC saved its default checkpoint):
%      root = fileparts(which('run_qellipsoid_public'));
%      matFile = fullfile(root,'qellipsoid_test_results','qellipsoid_report.mat');
%      assert(isfile(matFile),'First supply an existing numerical checkpoint.');
%      E = export_qellipsoid_results(matFile,'OutputDir',tempname);
%      assert(E.ok); disp(E.numericalStatus); disp(E.files.zip);
%
%    See also run_qellipsoid_public, test_qellipsoid_export,
%        test_qellipsoid_json, export_qellipsoid_paper_results.
root=fileparts(mfilename('fullpath'));
if nargin<1||isempty(matFile)
    matFile=fullfile(root,'qellipsoid_test_results','qellipsoid_report.mat');
end
if ~isText(matFile)||~isfile(char(matFile))
    error('qellipsoid:export:Source','Saved MAT report does not exist: %s. Supply the actual qellipsoid_report.mat path.',char(matFile));
end
matFile=char(matFile);[known,attr]=fileattrib(matFile);
if known&&isscalar(attr),matFile=attr.Name;end
sourceDir=fileparts(matFile);
o=qellipsoid.internal.options(struct('OutputDir',sourceDir,'Verbose',true),varargin{:});
if ~isText(o.OutputDir)||isempty(o.OutputDir)
    error('qellipsoid:export:OutputDir','OutputDir must be a nonempty directory path.');
end
if ~isscalar(o.Verbose)||~isreal(o.Verbose)||~any(o.Verbose==[0 1])
    error('qellipsoid:export:Options','Verbose must be scalar logical.');
end
try
    loaded=load(matFile,'R');
catch problem
    error('qellipsoid:export:Report','Cannot read saved variable R from the MAT report: %s',problem.message);
end
if ~isfield(loaded,'R')||~isstruct(loaded.R)||~isscalar(loaded.R)||...
        ~all(isfield(loaded.R,{'schema','package','tests','installation','ok','status'}))||...
        ~strcmp(loaded.R.schema,'qellipsoid.public-run.1')
    error('qellipsoid:export:Report','The MAT file must contain scalar R with schema qellipsoid.public-run.1.');
end
R=loaded.R;clear loaded
out=char(o.OutputDir);
if ~isfolder(out),[ok,message]=mkdir(out);if ~ok,error('qellipsoid:export:OutputDir','%s',message);end,end
[known,attr]=fileattrib(out);if known&&isscalar(attr),out=attr.Name;end
while numel(out)>1&&any(out(end)==['/' char(92)])
    if numel(out)==3&&out(2)==':',break;end
    out(end)=[];
end
[parent,name]=fileparts(out);if isempty(parent),parent=pwd;end
if isempty(name),name='qellipsoid_test_results';end
E=struct('schema','qellipsoid.export.1','exporter',qellipsoid.about(),...
    'createdAtLocal',datestr(now,30),'exportRuntime',version,...
    'exportIsOctave',exist('OCTAVE_VERSION','builtin')~=0,...
    'sourceMat',matFile,'sourceMatSHA256',fileHash(matFile),...
    'numericalPackageVersion',R.package.version,'numericalStatus',R.status,...
    'numericalRunOK',logical(R.ok),'recomputedNumerics',false,...
    'preservedNumericalProvenance',true,'jsonEncoding','qellipsoid.json.codec.1',...
    'jsonWritten',false,'missingAssets',{{}},'errors',{{}},...
    'ok',false,'status','preparing','files',struct(),...
    'archiveEntries',{{}});
E.files=struct('mat',fullfile(out,'qellipsoid_report.mat'),...
    'json',fullfile(out,'qellipsoid_report.json'),...
    'text',fullfile(out,'qellipsoid_report.txt'),...
    'export',fullfile(out,'qellipsoid_export.json'),...
    'zip',fullfile(parent,[name '.zip']));
if isfolder(E.files.zip)
    error('qellipsoid:export:Destination', ...
        'The intended ZIP path is an existing directory: %s. Choose another OutputDir.',E.files.zip);
end
% Never resave the source MAT during recovery: preserve exact source bytes.
if ~samePath(matFile,E.files.mat),copyAtomic(matFile,E.files.mat);end
files={'qellipsoid_report.mat'};

% The CSV comes directly from stored numbers, never from a model rerun.
if isfield(R,'article')&&~isempty(R.article)
    A=R.article;
    if isfield(A,'curves')&&isnumeric(A.curves)&&isreal(A.curves)&&size(A.curves,2)==5
        try
            writeCurves(fullfile(out,'article_contact_curves.csv'),A.curves);
            files{end+1}='article_contact_curves.csv';
        catch problem
            E.errors{end+1}=['CSV: ' problem.identifier ': ' problem.message];
        end
    elseif isfile(fullfile(sourceDir,'article_contact_curves.csv'))
        dest=fullfile(out,'article_contact_curves.csv');
        copyAtomic(fullfile(sourceDir,'article_contact_curves.csv'),dest);
        files{end+1}='article_contact_curves.csv';
    else
        E.missingAssets{end+1}='article_contact_curves.csv';
    end
    if isfield(A,'plotStatus')&&strcmp(A.plotStatus,'created')
        expected={'article_contact_curves.png','article_contact_curves.pdf'};
        for k=1:numel(expected)
            source=findAsset(sourceDir,expected{k},A);
            if isempty(source)
                E.missingAssets{end+1}=expected{k};
            else
                try
                    copyAtomic(source,fullfile(out,expected{k}));
                    files{end+1}=expected{k};
                catch problem
                    E.errors{end+1}=['Plot copy: ' problem.identifier ': ' problem.message];
                end
            end
        end
    end
end

try
    % The unchanged numerical report is the root object. Encoding metadata
    % and exporter/runtime identity belong in the separate export record.
    safe=qellipsoid.internal.jsonSafe(R);
    writeAtomic(E.files.json,jsonencode(safe));
    E.jsonWritten=true;files{end+1}='qellipsoid_report.json';
catch problem
    E.errors{end+1}=['JSON: ' problem.identifier ': ' problem.message];
    writeAtomic(fullfile(out,'qellipsoid_json_error.txt'),...
        ['JSON export failed. The original MAT report is preserved.' newline problem.identifier ': ' problem.message]);
    files{end+1}='qellipsoid_json_error.txt';
end
E.ok=E.jsonWritten&&isempty(E.missingAssets)&&isempty(E.errors);
if E.ok,E.status='EXPORTED_SAVED_RESULTS';else,E.status='EXPORTED_WITH_ERRORS';end
files=[files,{'qellipsoid_report.txt','qellipsoid_export.json'}];
E.archiveEntries=files;
writeAtomic(E.files.text,reportText(R,E));
% This sidecar has only real finite JSON numbers and text.
writeAtomic(E.files.export,jsonencode(E));

% zip() can update an existing archive in some runtimes. Always build fresh.
fresh=[tempname(parent) '.zip'];cleanup=onCleanup(@()removeTemporary(fresh));
try
    zip(fresh,files,out);
    [moved,message]=movefile(fresh,E.files.zip,'f');
    if ~moved,error('qellipsoid:export:ArchiveMove','%s',message);end
    if ~isfile(E.files.zip)
        error('qellipsoid:export:ArchiveMove','The destination ZIP was not created as a file: %s.',E.files.zip);
    end
catch problem
    E.ok=false;E.status='EXPORT_FAILED';
    E.errors{end+1}=['ZIP: ' problem.identifier ': ' problem.message];
    writeAtomic(E.files.export,jsonencode(E));
    writeAtomic(E.files.text,reportText(R,E));
    error('qellipsoid:export:Archive',...
        'ZIP creation failed; the saved MAT and individual reports remain available in %s. Cause: %s',out,problem.message);
end
clear cleanup
if o.Verbose
    fprintf('\n%s | source numerical status: %s\n',E.status,R.status);
    fprintf('Saved results reused; no numerical calculations or tests were repeated.\n');
    fprintf('Results ZIP: %s\n',E.files.zip);
    for k=1:numel(E.missingAssets),fprintf('Missing saved asset: %s\n',E.missingAssets{k});end
    for k=1:numel(E.errors),fprintf('Export diagnostic: %s\n',E.errors{k});end
    if ~E.numericalRunOK,fprintf('The saved numerical report is not OK; exporting does not change that result.\n');end
end
end

function tf=isText(x)
tf=(ischar(x)&&isrow(x))||(isstring(x)&&isscalar(x));
end
function tf=samePath(a,b)
if ispc,tf=strcmpi(a,b);else,tf=strcmp(a,b);end
end
function path=findAsset(folder,name,A)
path=fullfile(folder,name);if isfile(path),return;end
path='';
if ~isfield(A,'plotFiles')||~iscell(A.plotFiles),return;end
for k=1:numel(A.plotFiles)
    candidate=A.plotFiles{k};if ~isText(candidate),continue;end
    [~,stem,ext]=fileparts(char(candidate));
    if strcmp([stem ext],name)&&isfile(char(candidate)),path=char(candidate);return;end
end
end
function copyAtomic(source,dest)
if samePath(source,dest),return;end
temporary=tempname(fileparts(dest));cleanup=onCleanup(@()removeTemporary(temporary));
[ok,message]=copyfile(source,temporary);
if ~ok,error('qellipsoid:export:Copy','%s',message);end
[ok,message]=movefile(temporary,dest,'f');
if ~ok,error('qellipsoid:export:Copy','%s',message);end
clear cleanup
end
function writeAtomic(path,text)
if isfolder(path),error('qellipsoid:export:Write','A directory occupies the output file path: %s.',path);end
temporary=tempname(fileparts(path));cleanup=onCleanup(@()removeTemporary(temporary));
fid=fopen(temporary,'w','n','UTF-8');
if fid<0,error('qellipsoid:export:Write','Cannot write %s.',path);end
closer=onCleanup(@()fclose(fid));fprintf(fid,'%s\n',text);clear closer
[ok,message]=movefile(temporary,path,'f');
if ~ok,error('qellipsoid:export:Write','%s',message);end
clear cleanup
end
function writeCurves(path,C)
temporary=tempname(fileparts(path));cleanup=onCleanup(@()removeTemporary(temporary));
fid=fopen(temporary,'w','n','UTF-8');
if fid<0,error('qellipsoid:export:Write','Cannot write curve data.');end
closer=onCleanup(@()fclose(fid));
fprintf(fid,'omega,Ji_computed,Jj_computed,Ji_formula,Jj_formula\n');
fprintf(fid,'%.17g,%.17g,%.17g,%.17g,%.17g\n',C.');
clear closer
[ok,message]=movefile(temporary,path,'f');
if ~ok,error('qellipsoid:export:Write','%s',message);end
clear cleanup
end
function removeTemporary(path)
if isfile(path),delete(path);end
end
function digest=fileHash(path)
digest='';
try
    fid=fopen(path,'rb');if fid<0,return;end
    cleanup=onCleanup(@()fclose(fid));data=fread(fid,Inf,'*uint8');clear cleanup
    if exist('OCTAVE_VERSION','builtin'),digest=hash('sha256',char(data.'));
    else
        md=javaMethod('getInstance','java.security.MessageDigest','SHA-256');md.update(data);
        bytes=typecast(md.digest(),'uint8');digest=lower(reshape(dec2hex(bytes,2).',1,[]));
    end
catch
    digest='';
end
end
function text=reportText(R,E)
lines={['qstab Ellipsoids numerical source ' R.package.version];R.status;...
    ['Runtime: ' R.tests.runtime.name ' ' R.tests.runtime.version];...
    ['Native MATLAB: ' num2str(R.tests.runtime.isNativeMATLAB)];...
    ['Public qstab: ' R.installation.qstabVersion];...
    sprintf('Tests: %d passed, %d failed, %d skipped.',R.tests.passed,R.tests.failed,R.tests.skipped);...
    sprintf('Saved numerical elapsed: %.2f seconds.',R.elapsed);''};
for k=1:numel(R.tests.cases)
    c=R.tests.cases(k);lines{end+1}=sprintf('%-7s %s',upper(c.status),c.name); %#ok<AGROW>
    if ~isempty(c.message),lines{end+1}=['  ' c.message];end %#ok<AGROW>
end
if isfield(R,'article')&&~isempty(R.article)
    A=R.article;lines=[lines;{'';'ARTICLE FEEDBACK EXAMPLE';...
        sprintf('Checks passed: %d',A.ok);...
        sprintf('Literal table error: %.17g',A.tableError);...
        sprintf('Off-node normalized relative error: %.17g',A.maxOffNodeNormalizedRelativeError);...
        sprintf('Analytic-curve error: %.17g',A.curveMaxAbsoluteError);...
        sprintf('Numerical family radius: [%.17g, %.17g]',A.familyBounds);...
        sprintf('Numerical field radius: [%.17g, %.17g]',A.fieldBounds);...
        sprintf('Analytic rational enclosure: [%.17g, %.17g]',A.analyticBounds);...
        sprintf('Computed contact frequency: %.17g',A.familyRadius.frequency);...
        sprintf('Explicit physical witness residual: %.17g',A.explicitWitnessResidual);...
        ['Plot status: ' A.plotStatus]}];
    if ~isempty(A.plotMessage),lines{end+1}=['Plot message: ' A.plotMessage];end
end
if isfield(R,'articleError')&&~isempty(R.articleError),lines{end+1}=['ARTICLE ERROR: ' R.articleError.message];end
lines=[lines;{'';'EXPORT';E.status;['Exporter version: ' E.exporter.version];...
    ['Exporter runtime: ' E.exportRuntime];['Source MAT SHA-256: ' E.sourceMatSHA256];...
    'Numerical results were read from the saved MAT. No tests, stability searches, or model calculations were repeated by the exporter.';...
    'The source MAT and its package/runtime/sourceManifest provenance are preserved.';...
    'Complex values, nonfinite values, and typed numeric arrays use explicit tagged JSON. See docs/JSON_FORMAT.md.';...
    'Export success does not replace the saved numerical status.'}];
for k=1:numel(E.missingAssets),lines{end+1}=['Missing saved asset: ' E.missingAssets{k}];end
for k=1:numel(E.errors),lines{end+1}=['Export error: ' E.errors{k}];end
lines=[lines;{'';'ASSURANCE';...
    'General radius bounds and witnesses use floating-point arithmetic.';...
    'An observed search minimum is never reported as a global lower bound.';...
    'Exact certificates apply only to the explicitly named canonical analytic templates.';...
    'The MAT report is the authoritative original numerical record.'}];
if R.tests.runtime.isOctave,lines{end+1}='The saved numerical results are auxiliary GNU Octave results.';end
text=strjoin(lines,sprintf('\n'));
end
