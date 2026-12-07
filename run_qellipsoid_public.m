function R = run_qellipsoid_public(varargin)
% RUN_QELLIPSOID_PUBLIC Run and export the public regression acceptance study.
%
%   Syntax
%     R = run_qellipsoid_public(Name,Value,...)
%
%   Inputs and options
%   No positional arguments. Name/value defaults are listed below.
%
%   Outputs
%   R is the numerical report with a separate returned export receipt.
%
%   Description
%    R=RUN_QELLIPSOID_PUBLIC() runs the 44-case regression suite, the focused
%    feedback article study and the requested plots, saves a MAT checkpoint,
%    then exports tagged JSON, text, CSV, plots and a results ZIP.
%    R=RUN_QELLIPSOID_PUBLIC(Name,Value,...) selects the checks and output.
%
%    Name-value options and defaults:
%      OutputDir           <package>/qellipsoid_test_results
%                          Result directory, created if absent. Named results
%                          from a previous run can be replaced; choose a fresh
%                          directory to retain separate numerical experiments.
%      Plots               true   Request the feedback study's PNG/PDF pair.
%      Article             true   Run the focused RUN_QELLIPSOID_ARTICLE study.
%      RequireQstab        true   Require public isstable and ballradius.
%      RequireCleanPublic  true   Reject visible personal qpol/mquaternion.
%      Verbose             true   Print test progress, statuses and paths.
%      ArticleMaxTime      12     Cooperative seconds per article radius search.
%    Plots applies only when Article=true. Article=true always requires qstab.
%    RequireQstab=false permits missing stability dependencies; if they are
%    available, stability tests still run. RequireCleanPublic=false permits a
%    diagnostic mixed environment and marks visible personal classes in status.
%
%    R.tests holds individual regression cases, pass/fail/skip totals and its
%    own status. R.article holds the focused feedback report; articleError
%    records an exception. R.installation, R.package, R.options and
%    R.sourceManifest identify the selected environment and executable sources.
%    R.files provides MAT, JSON, text and ZIP paths. R.export describes file
%    completeness separately from the numerical checkpoint. The returned R.ok
%    includes requested numerical/article checks and export success; an export
%    failure sets returned R.status='EXPORT_INCOMPLETE'. The saved checkpoint
%    retains its numerical status and does not contain the later R.export.
%
%    Native success is labelled NATIVE_MATLAB_PUBLIC_OK; geometry-only and
%    auxiliary Octave runs have distinct statuses. Always inspect R.tests.skipped:
%    optional MathWorks quaternion support can be absent, and a geometry-only
%    pass does not validate stability. This is floating-point regression
%    evidence, not a proof of every general robustness theorem.
%
%    No path reset, startup, class clearing or directory change is performed.
%    Recover an existing numerical run with EXPORT_QELLIPSOID_RESULTS instead
%    of repeating the solver. The complete E01--E10 article macro is separate.
%
%    Examples:
%      R=run_qellipsoid_public('Plots',true);
%      assert(R.ok && R.export.ok); disp(R.files.zip);
%      G=run_qellipsoid_public('RequireQstab',false,'Article',false, ...
%          'Plots',false,'OutputDir',fullfile(tempdir,'qell_geometry_run'));
%
%    See also qellipsoid_setup, qellipsoid_check_installation,
%        test_qellipsoid, run_qellipsoid_article, run_qellipsoid_paper,
%        export_qellipsoid_results.
root=fileparts(mfilename('fullpath'));
o=qellipsoid.internal.options(struct('OutputDir',fullfile(root,'qellipsoid_test_results'),...
    'Plots',true,'Article',true,'RequireQstab',true,'RequireCleanPublic',true,...
    'Verbose',true,'ArticleMaxTime',12),varargin{:});
for name={'Plots','Article','RequireQstab','RequireCleanPublic','Verbose'}
    value=o.(name{1});
    if ~isscalar(value)||~isreal(value)||~any(value==[0 1])
        error('qellipsoid:public:Option','%s must be scalar logical.',name{1});
    end
end
if ~(ischar(o.OutputDir)||(isstring(o.OutputDir)&&isscalar(o.OutputDir)))||isempty(o.OutputDir)
    error('qellipsoid:public:OutputDir','OutputDir must be a nonempty path.');
end
o.OutputDir=char(o.OutputDir);
I=qellipsoid_check_installation();
if ~I.geometryReady,error('qellipsoid:public:Installation','The qellipsoid namespace is not completely available. Run qellipsoid_setup first.');end
if o.RequireCleanPublic&&I.personalClassesVisible
    error('qellipsoid:public:PersonalClasses','Personal qpol or mquaternion classes are visible. Use the existing PUBLIC MATLAB startup for acceptance, or explicitly set RequireCleanPublic=false for a non-isolated diagnostic run.');
end
if o.RequireQstab&&~I.stabilityReady
    error('qellipsoid:public:Qstab','Public qstab.isstable and qstab.ballradius are missing from the current path.');
end
if o.Article&&~I.stabilityReady,error('qellipsoid:public:ArticleDependency','Article checks require public qstab; otherwise set Article=false.');end
if ~isfolder(o.OutputDir),[ok,message]=mkdir(o.OutputDir);if ~ok,error('qellipsoid:public:OutputDir','%s',message);end,end
[known,attributes]=fileattrib(o.OutputDir);
if known&&isscalar(attributes),o.OutputDir=attributes.Name;end
while numel(o.OutputDir)>1&&any(o.OutputDir(end)==['/' char(92)])
    if numel(o.OutputDir)==3&&o.OutputDir(2)==':',break;end
    o.OutputDir(end)=[];
end
started=tic;
R=struct('schema','qellipsoid.public-run.1','package',qellipsoid.about(),...
    'installation',I,'options',o,'tests',[],'article',[],'articleError',[],...
    'sourceManifest',[],'ok',false,'status','running','elapsed',0,'files',[]);
if o.Verbose,fprintf('Running regression tests; their status does not include article checks or export.\n');end
R.tests=test_qellipsoid('RequireQstab',o.RequireQstab,'Verbose',o.Verbose);
articleOK=true;
if o.Article
    try
        R.article=run_qellipsoid_article('OutputDir',o.OutputDir,'Plots',o.Plots,'MaxTime',o.ArticleMaxTime);
        articleOK=R.article.ok;
    catch problem
        articleOK=false;R.articleError=struct('identifier',problem.identifier,'message',problem.message);
    end
end
R.sourceManifest=manifest(root);
R.ok=R.tests.ok&&articleOK;R.status=R.tests.status;
if ~R.ok
    if I.isOctave,R.status='AUXILIARY_OCTAVE_FAILED';else,R.status='NATIVE_MATLAB_FAILED';end
elseif ~o.RequireCleanPublic&&I.personalClassesVisible
    R.status=[R.status '_PERSONAL_CLASSES_VISIBLE'];
end
R.elapsed=toc(started);
[parent,name]=fileparts(o.OutputDir);
if isempty(parent),parent=pwd;end
if isempty(name),name='qellipsoid_test_results';end
zipPath=fullfile(parent,[name '.zip']);
R.files=struct('mat',fullfile(o.OutputDir,'qellipsoid_report.mat'),...
    'json',fullfile(o.OutputDir,'qellipsoid_report.json'),...
    'text',fullfile(o.OutputDir,'qellipsoid_report.txt'),'zip',zipPath);
if I.isOctave
    save('-mat7-binary',R.files.mat,'R');
else
    save(R.files.mat,'R','-v7');
end
% Use the same exporter for a fresh run and for recovery of an existing MAT.
% The checkpoint above remains usable even if a later output step fails.
E=export_qellipsoid_results(R.files.mat,'Verbose',false);
R.export=E;
if ~E.ok,R.ok=false;R.status='EXPORT_INCOMPLETE';end
if o.Verbose
    fprintf('\n%s\n%d passed, %d failed, %d skipped. Article checks: %d\n',R.status,R.tests.passed,R.tests.failed,R.tests.skipped,articleOK);
    fprintf('Report: %s\nResults ZIP: %s\n',R.files.text,zipPath);
    if I.isOctave,fprintf('This is an auxiliary GNU Octave run; native MATLAB acceptance remains pending.\n');end
end
end

function out=manifest(root)
files=sourceFiles(root);out=repmat(struct('path','','bytes',0,'sha256','','hashStatus',''),numel(files),1);
for k=1:numel(files)
    path=files{k};rel=path(numel(root)+2:end);out(k).path=strrep(rel,'\','/');
    fid=fopen(path,'rb');
    if fid<0,out(k).hashStatus='unreadable';continue;end
    cleanup=onCleanup(@()fclose(fid));data=fread(fid,Inf,'*uint8');clear cleanup
    out(k).bytes=numel(data);
    try
        if exist('OCTAVE_VERSION','builtin')
            digest=hash('sha256',char(data.'));
        else
            md=javaMethod('getInstance','java.security.MessageDigest','SHA-256');
            md.update(data);bytes=typecast(md.digest(),'uint8');
            digest=lower(reshape(dec2hex(bytes,2).',1,[]));
        end
        out(k).sha256=digest;out(k).hashStatus='computed';
    catch
        out(k).hashStatus='SHA-256 unavailable in this runtime';
    end
end
end
function files=sourceFiles(folder)
listing=dir(folder);files={};
for k=1:numel(listing)
    name=listing(k).name;path=fullfile(folder,name);
    if listing(k).isdir
        if startsWith(name,'+')||any(strcmp(name,{'tests','examples','private','paper'}))
            files=[files,sourceFiles(path)]; %#ok<AGROW>
        end
    else
        [~,~,ext]=fileparts(name);
        if strcmpi(ext,'.m'),files{end+1}=path;end %#ok<AGROW>
    end
end
files=sort(files);
end
