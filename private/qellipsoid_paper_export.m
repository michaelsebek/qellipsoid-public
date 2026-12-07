function [E,R]=qellipsoid_paper_export(mode,root,matPath,fresh,varargin)
%QELLIPSOID_PAPER_EXPORT Export saved values; FRESH is private runner plumbing.
% Fresh mode writes beside the newly saved numerical checkpoint. Public
% re-export entrypoints always request a different, empty output directory.
%
% Syntax (private)
%   [E,R] = qellipsoid_paper_export(mode,root,matPath,fresh,Name,Value,...)
%
% Inputs and options
% mode and root identify the calling package. matPath contains the saved
% ordinary R. fresh=true is reserved for a just-saved runner checkpoint;
% re-export uses false. OutputDir is the only name/value option and is not
% allowed in fresh mode. No numerical model or solver options are accepted.
%
% Outputs
% E is the new export receipt; R retains the original saved result. MAT
% bytes and stored plots are preserved; generated CSV/JSON/text derive from
% saved values. Export completeness is separate from the numerical outcome.
%
% Example through the supported public entrypoint
%   R = run_qellipsoid_paper('E01','Plots',false,'OutputDir',tempname);
%   E = export_qellipsoid_paper_results(R.files.mat,'OutputDir',tempname);
%   assert(E.ok);
%
% See also export_qellipsoid_paper_results, run_qellipsoid_paper.
if ~(textScalar(matPath)&&isfile(char(matPath)))
    error('qellipsoid:paperExport:Source','Supply the existing paper-run MAT checkpoint.');
end
matPath=char(matPath);[ok,a]=fileattrib(matPath);if ok,matPath=a.Name;end
sourceDir=fileparts(matPath);loaded=load(matPath,'R');
if ~isfield(loaded,'R')||~isstruct(loaded.R)||~isscalar(loaded.R)|| ...
        ~isfield(loaded.R,'schema')||~strcmp(loaded.R.schema,'qellipsoid.paper-run.1')|| ...
        ~all(isfield(loaded.R,{'cases','package','status','summary','source','runtime','files'}))
    error('qellipsoid:paperExport:Schema','MAT must contain one ordinary qellipsoid.paper-run.1 report R.');
end
R=loaded.R;destination='';
if ~isempty(varargin)
    if numel(varargin)~=2||~textScalar(varargin{1})||~strcmpi(char(varargin{1}),'OutputDir')|| ...
            ~(textScalar(varargin{2})||isempty(varargin{2}))
        error('qellipsoid:paperExport:Options','The only option is OutputDir, a text scalar.');
    end
    destination=char(varargin{2});
end
if fresh
    if ~isempty(destination),error('qellipsoid:paperExport:Fresh','Fresh-run export uses its checkpoint directory.');end
    destination=sourceDir;
elseif isempty(destination)
    destination=[sourceDir '_reexport'];
    if isfolder(destination)||isfile([destination '.zip'])||isfolder([destination '.zip'])
        base=[destination '_' datestr(now,'yyyymmdd_HHMMSS')];destination=base;k=1;
        while isfolder(destination)||isfile([destination '.zip'])||isfolder([destination '.zip'])
            destination=sprintf('%s_%02d',base,k);k=k+1;
        end
    end
end
if ~fresh&&isfolder(destination)
    [ok,a]=fileattrib(destination);if ok,destination=a.Name;end
    entries=dir(destination);names={entries.name};
    if samePath(destination,sourceDir)||any(~ismember(names,{'.','..'}))
        error('qellipsoid:paperExport:Destination','Re-export requires a different, empty or new output directory.');
    end
end
if isfile([destination '.zip'])||isfolder([destination '.zip'])
    error('qellipsoid:paperExport:Destination','Results ZIP already exists; choose a fresh OutputDir.');
end
if ~isfolder(destination)
    [ok,msg]=mkdir(destination);if ~ok,error('qellipsoid:paperExport:Destination','%s',msg);end
end
[ok,a]=fileattrib(destination);if ok,destination=a.Name;end
E=struct('schema','qellipsoid.paper-export.1','ok',false,'status','EXPORT_FAILED', ...
    'createdAt',datestr(now,30),'sourceMat',matPath,'sourceMatSha256',fileHash(matPath), ...
    'sourceMatPreserved',false,'copiedMatByteIdentical',false,'sourcePackage',R.package, ...
    'sourceStatus',R.status,'sourceNumericalOK',R.ok, ...
    'exporter',struct('mode',mode,'root',root,'package',qellipsoid.about()), ...
    'numericsRerun',false,'errors',{{}},'message','', ...
    'files',struct('mat',fullfile(destination,'qellipsoid_paper_report.mat'), ...
        'json',fullfile(destination,'qellipsoid_paper_report.json'), ...
        'text',fullfile(destination,'qellipsoid_paper_report.txt'), ...
        'receipt',fullfile(destination,'qellipsoid_paper_export.json'), ...
        'zip',[destination '.zip'],'csv',{{}},'plots',{{}}));
if strcmp(mode,'internal'),E.exporter.internalPackage=qellipsoidtbx.about();end
original=readBytes(matPath);available={};
try
    if ~samePath(E.files.mat,matPath)
        [ok,msg]=copyfile(matPath,E.files.mat);if ~ok,error('qellipsoid:paperExport:Copy','%s',msg);end
    end
    E.copiedMatByteIdentical=isequal(original,readBytes(E.files.mat));
    if ~E.copiedMatByteIdentical,error('qellipsoid:paperExport:Copy','The copied MAT differs from its source.');end
    available{end+1}=E.files.mat;
    for k=1:numel(R.cases)
        C=R.cases(k);
        if isempty(regexp(C.id,'^E[0-9][0-9]$','once')),error('qellipsoid:paperExport:Case','Invalid stored case identifier.');end
        if ~isempty(C.table)
            p=fullfile(destination,[C.id '.csv']);writeCSV(p,C.columns,C.table);
            E.files.csv{end+1}=p;available{end+1}=p;
        end
        if strcmp(C.plotStatus,'failed')
            E.errors{end+1}=[C.id ': requested plot failed in the saved run: ' C.plotMessage];
        end
        for j=1:numel(C.plotFiles)
            recorded=C.plotFiles{j};[~,stem,ext]=fileparts(strrep(char(recorded),'\','/'));
            if ~strcmp(stem,C.id)||~any(strcmpi(ext,{'.png','.pdf'}))
                error('qellipsoid:paperExport:Asset','A stored plot name does not match its case identifier.');
            end
            name=[stem ext];local=fullfile(sourceDir,name);
            if isfile(local),source=local;elseif isfile(recorded),source=recorded;else
                E.errors{end+1}=['Missing stored plot: ' name];continue;
            end
            target=fullfile(destination,name);
            if ~samePath(source,target)
                [ok,msg]=copyfile(source,target);if ~ok,E.errors{end+1}=[name ': ' msg];continue;end
            end
            E.files.plots{end+1}=target;available{end+1}=target;
        end
    end
    writeText(E.files.json,jsonencode(qellipsoid.internal.jsonSafe(R)));available{end+1}=E.files.json;
    lines={R.status,sprintf('%d passed, %d failed.',R.summary.passed,R.summary.failed), ...
        ['Source SHA-256: ' R.source.sha256],['Runtime: ' R.runtime.name], ...
        'Saved numerical values only. No computation was repeated by this exporter.', ...
        'Analytic references, floating-point measurements and generic numerical bounds remain separate.'};
    for k=1:numel(R.cases)
        C=R.cases(k);lines{end+1}=sprintf('%s %s: %s',upper(C.status),C.id,C.title); %#ok<AGROW>
        lines{end+1}=C.interpretation; %#ok<AGROW>
        if ~isempty(C.error.message),lines{end+1}=[C.error.identifier ': ' C.error.message];end %#ok<AGROW>
    end
    if ~isempty(E.errors),lines=[lines,{'Export errors:'},E.errors];end
    writeText(E.files.text,strjoin(lines,sprintf('\n')));available{end+1}=E.files.text;
    E.sourceMatPreserved=isequal(original,readBytes(matPath));
    if ~E.sourceMatPreserved,error('qellipsoid:paperExport:SourceChanged','The original numerical checkpoint changed during export.');end
    E.ok=isempty(E.errors);
    if E.ok,E.status='EXPORTED_SAVED_PAPER_RESULTS';else,E.status='EXPORTED_PARTIAL_PAPER_RESULTS';end
    E.message=strjoin(E.errors,' | ');
    writeText(E.files.receipt,jsonencode(qellipsoid.internal.jsonSafe(E)));available{end+1}=E.files.receipt;
    names=cell(size(available));for k=1:numel(available),[~,s,e]=fileparts(available{k});names{k}=[s e];end
    temporary=[tempname(fileparts(destination)) '.zip'];guard=onCleanup(@()deleteIfFile(temporary)); %#ok<NASGU>
    zip(temporary,names,destination);
    [ok,msg]=movefile(temporary,E.files.zip);if ~ok,error('qellipsoid:paperExport:ZIP','%s',msg);end
    if ~isfile(E.files.zip),error('qellipsoid:paperExport:ZIP','The archive destination is not a file.');end
catch ex
    E.ok=false;E.status='EXPORT_FAILED';E.errors{end+1}=[ex.identifier ': ' ex.message];E.message=strjoin(E.errors,' | ');
    E.sourceMatPreserved=isequal(original,readBytes(matPath));
    try,writeText(E.files.receipt,jsonencode(qellipsoid.internal.jsonSafe(E)));catch,end
end
end

function writeCSV(p,columns,values)
if ~isnumeric(values)||~isreal(values)||numel(columns)~=size(values,2)
    error('qellipsoid:paperExport:CSV','Stored CSV data have incompatible columns.');
end
fid=fopen(p,'w');if fid<0,error('qellipsoid:paperExport:Write','Cannot write %s.',p);end
c=onCleanup(@()fclose(fid));fprintf(fid,'%s\n',strjoin(columns,',')); %#ok<NASGU>
format=[repmat('%.17g,',1,size(values,2)-1) '%.17g\n'];fprintf(fid,format,values.');
end
function writeText(p,s)
fid=fopen(p,'w','n','UTF-8');if fid<0,error('qellipsoid:paperExport:Write','Cannot write %s.',p);end
c=onCleanup(@()fclose(fid));fprintf(fid,'%s\n',s); %#ok<NASGU>
end
function data=readBytes(p)
fid=fopen(p,'rb');if fid<0,error('qellipsoid:paperExport:Read','Cannot read %s.',p);end
c=onCleanup(@()fclose(fid));data=fread(fid,Inf,'*uint8'); %#ok<NASGU>
end
function result=fileHash(p)
data=readBytes(p);result='';
try
    if exist('OCTAVE_VERSION','builtin'),result=hash('sha256',char(data.'));
    else,md=javaMethod('getInstance','java.security.MessageDigest','SHA-256');md.update(data);raw=typecast(md.digest(),'uint8');result=lower(reshape(dec2hex(raw,2).',1,[]));end
catch
end
end
function tf=textScalar(x),tf=(ischar(x)&&isrow(x))||(isstring(x)&&isscalar(x));end
function tf=samePath(a,b)
a=strrep(a,'\','/');b=strrep(b,'\','/');if ispc,tf=strcmpi(a,b);else,tf=strcmp(a,b);end
end
function deleteIfFile(p),if isfile(p),delete(p);end,end
