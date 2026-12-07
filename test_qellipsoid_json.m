function report = test_qellipsoid_json(varargin)
% TEST_QELLIPSOID_JSON Check tagged report serialization without solving models.
%
%   Syntax
%     T = test_qellipsoid_json(Name,Value,...)
%
%   Inputs and options
%   No positional arguments. ReportFile and Verbose are listed below.
%
%   Outputs
%   T records completed serialization assertions. A failure raises an error.
%
%   Description
%    T=TEST_QELLIPSOID_JSON() executes 13 focused serialization checks.
%    T=TEST_QELLIPSOID_JSON(Name,Value,...) controls the archived fixture and
%    printed progress. The package root must already be on the path.
%
%    Name-value options and defaults:
%      ReportFile  <package>/verification/octave/qellipsoid_report.mat
%                  Historical report containing known complex/nonfinite
%                  feedback diagnostics. Use '' to omit that fixture only.
%      Verbose     true  Print each completed check and final counts.
%
%    Checks cover nested complex and nonfinite numbers, matrices and N-D
%    dimensions, all supported integer classes including uint64 beyond 2^53,
%    single precision, empty arrays, cells, struct arrays, sparse numeric and
%    logical arrays, unsupported types with a field-path diagnostic, malformed
%    tags, tiny nonzero floating values and logical orientation. The archived
%    fixture must exercise the known nonreal boundaryArgument and at least
%    three complex leaves. Its original MAT contents remain unchanged.
%
%    T.ok, T.passed, T.failed and T.checks describe completed assertions.
%    T.archivedComplexLeaves and T.archivedNonfiniteArrays report fixture
%    coverage; they remain zero when ReportFile=''. That choice omits the
%    fixture body, although the named check remains in the 13-entry list.
%    T.runtime, T.nativeMATLAB, T.elapsedSeconds and T.environmentRestored
%    describe this codec check, not a new numerical acceptance experiment.
%    An assertion failure raises an error. No files are generated and no
%    solver, plotting, object import or random sampling is performed.
%
%    Tagged values retain numeric class, shape and exceptional components.
%    Ordinary finite integer-valued double vectors use the JSON convention,
%    which can change row/column orientation; the MAT remains authoritative
%    for those untagged dimensions. RNG, path and working directory are checked.
%
%    Examples:
%      T=test_qellipsoid_json('Verbose',false); assert(T.ok);
%      C=test_qellipsoid_json('ReportFile','','Verbose',false);
%      disp(C.archivedComplexLeaves);  % zero: archived fixture was omitted
%
%    See also test_qellipsoid_export, export_qellipsoid_results,
%        run_qellipsoid_public, qellipsoid.internal.jsonSafe,
%        qellipsoid.internal.jsonRestore.
root=fileparts(mfilename('fullpath'));
o=qellipsoid.internal.options(struct('ReportFile',fullfile(root,'verification','octave','qellipsoid_report.mat'),...
    'Verbose',true),varargin{:});
started=tic;before=rng;oldPath=path;oldDir=pwd;
names={'complex scalars','complex matrix and N-D shape','complex nonfinite components',...
    'real NaN and signed infinities','exact integer classes including uint64',...
    'single precision class','empty numeric arrays','nested cells and struct arrays',...
    'sparse numeric and logical arrays','unsupported type with field path',...
    'malformed tag rejection','archived complex report fixture',...
    'tiny nonzero floating values and logical orientation'};
checks=repmat(struct('name','','passed',false),numel(names),1);
fixtureComplex=0;fixtureNonfinite=0;
for k=1:numel(names)
    switch k
        case 1
            for z=[complex(0,.3178363161),complex(2,-3),complex(-4,7)]
                must(isequaln(roundtrip(z),z),'Complex scalar changed.');
            end
        case 2
            x=complex(reshape(1:6,2,3),reshape(-6:-1,2,3));
            must(isequaln(roundtrip(x),x),'Complex matrix shape or value changed.');
            x=complex(reshape(1:8,2,2,2),reshape(8:-1:1,2,2,2));
            must(isequaln(roundtrip(x),x),'Complex N-D array shape or value changed.');
        case 3
            x=complex([NaN Inf;-Inf 3],[4 NaN;Inf -Inf]);
            must(isequaln(roundtrip(x),x),'Complex nonfinite components changed.');
        case 4
            values={[NaN Inf -Inf 2],[NaN;Inf;-Inf],NaN,Inf,-Inf};
            for j=1:numel(values),must(isequaln(roundtrip(values{j}),values{j}),'Real nonfinite values changed.');end
        case 5
            values={int8([-128 -1 0 127]),uint8([0 1 255]),int16([-32768 32767]),...
                uint16([0 65535]),int32([-2147483648 2147483647]),uint32([0 4294967295]),...
                [intmin('int64'),int64(-1),intmax('int64')],...
                [uint64(0),bitshift(uint64(1),53)+uint64(1),bitshift(uint64(1),63)+uint64(17),intmax('uint64')]};
            for j=1:numel(values),must(isequaln(roundtrip(values{j}),values{j}),'Integer precision, shape or class changed.');end
        case 6
            x=single(reshape(1:6,2,3))/single(7);must(isequaln(roundtrip(x),x),'Single class or values changed.');
            x=complex(single([1 2]),single([3 -4]));must(isequaln(roundtrip(x),x),'Complex single values changed.');
        case 7
            values={zeros(3,0),zeros(0,3,'single'),zeros(0,2,'uint64'),false(2,0),zeros(0,0,2)};
            for j=1:numel(values),must(isequaln(roundtrip(values{j}),values{j}),'Empty numeric shape or class changed.');end
        case 8
            c=cell(2,2);c{1}=complex(1,2);c{2}=NaN;c{3}=uint64(17);c{4}=struct('z',complex(3,-2),'list',{{Inf,-Inf}});
            must(isequaln(roundtrip(c),c),'Nested cell shape or values changed.');
            s=repmat(struct('z',0,'items',{{}}),2,2);
            for j=1:4,s(j).z=complex(j,-j);s(j).items={j,NaN};end
            must(isequaln(roundtrip(s),s),'Struct array dimensions or values changed.');
            e=repmat(struct('a',[],'b',[]),0,3);must(isequaln(roundtrip(e),e),'Empty struct array fields or shape changed.');
            e=cell(3,0);must(isequaln(roundtrip(e),e),'Empty cell shape changed.');
        case 9
            values={sparse(complex([1 0;0 2],[0 3;0 0])),sparse([Inf 0;0 -Inf]),sparse(logical(eye(2)))};
            for j=1:numel(values)
                y=roundtrip(values{j});
                must(issparse(y)&&isequaln(y,values{j}),'Sparse storage or values changed.');
            end
        case 10
            value=struct('outer',{{struct('callback',@sin)}});
            caught=false;
            try,qellipsoid.internal.jsonSafe(value);
            catch problem
                caught=strcmp(problem.identifier,'qellipsoid:jsonSafe:UnsupportedType')&&...
                    ~isempty(strfind(problem.message,'R.outer{1}.callback')); %#ok<STREMP>
            end
            must(caught,'Unsupported type did not identify its field path.');
        case 11
            value=qellipsoid.internal.jsonSafe(complex([1 2],[3 4]));
            value.size=[1 3];expectInvalid(@()qellipsoid.internal.jsonRestore(value));
            value=qellipsoid.internal.jsonSafe(uint64(1));value.hex={'zzzzzzzzzzzzzzzz'};
            expectInvalid(@()qellipsoid.internal.jsonRestore(value));
        case 12
            if ~isempty(o.ReportFile)
                must(isfile(o.ReportFile),'Archived MAT fixture is missing.');
                data=load(o.ReportFile,'R');must(isfield(data,'R'),'Archived fixture has no R report.');
                original=data.R;encoded=qellipsoid.internal.jsonSafe(original);
                assertFiniteRealTree(encoded);
                restored=qellipsoid.internal.jsonRestore(jsondecode(jsonencode(encoded)));
                [fixtureComplex,fixtureNonfinite]=compareValues(original,restored,'R');
                must(fixtureComplex>=3,'Archived fixture did not exercise the known complex diagnostics.');
                must(fixtureNonfinite>0,'Archived fixture did not exercise nonfinite diagnostics.');
                must(isequaln(original,data.R),'Encoder modified the original MAT report.');
                q=restored.article.familyRadius.boundReport;
                must(imag(q.boundaryArgument)~=0,'The recorded boundary argument lost its imaginary part.');
            end
        case 13
            x=[7.3725747729014302e-18,5.5511151231257827e-17,realmin,realmin*eps,1e-100];
            must(isequaln(roundtrip(x),x),'Tiny nonzero floating values were rounded to zero.');
            x=logical([1 0 1]);must(isequaln(roundtrip(x),x),'Logical row-vector orientation changed.');
    end
    checks(k).name=names{k};checks(k).passed=true;
    if o.Verbose,fprintf('PASSED JSON %2d/%d %s\n',k,numel(names),names{k});end
end
must(isequal(before,rng)&&strcmp(oldPath,path)&&strcmp(oldDir,pwd),'JSON regression changed caller environment.');
report=struct('ok',true,'passed',numel(names),'failed',0,'checks',checks,...
    'archivedComplexLeaves',fixtureComplex,'archivedNonfiniteArrays',fixtureNonfinite,...
    'elapsedSeconds',toc(started),'runtime',version,'nativeMATLAB',exist('OCTAVE_VERSION','builtin')==0,...
    'environmentRestored',true,'reportFile',o.ReportFile);
if o.Verbose,fprintf('JSON export regression passed: %d checks; %d archived complex leaves preserved.\n',report.passed,fixtureComplex);end
end

function y=roundtrip(x)
before=x;safe=qellipsoid.internal.jsonSafe(x);assertFiniteRealTree(safe);
y=qellipsoid.internal.jsonRestore(jsondecode(jsonencode(safe)));
must(isequaln(x,before),'Encoder modified its input.');
end
function assertFiniteRealTree(x)
if isnumeric(x)
    must(isreal(x)&&all(isfinite(x(:))),'JSON tree contains a complex or nonfinite numeric leaf.');
elseif isstruct(x)
    names=fieldnames(x);
    for j=1:numel(x),for k=1:numel(names),assertFiniteRealTree(x(j).(names{k}));end,end
elseif iscell(x)
    for j=1:numel(x),assertFiniteRealTree(x{j});end
else
    must(ischar(x)||isstring(x)||islogical(x),'JSON tree contains an unsupported type.');
end
end
function [complexCount,nonfiniteCount]=compareValues(a,b,path)
complexCount=0;nonfiniteCount=0;
if isnumeric(a)||islogical(a)
    must(strcmp(class(a),class(b)),['Numeric class changed at ' path]);
    must(isequaln(a(:),b(:)),['Numeric values changed at ' path]);
    if ~isreal(a)||any(~isfinite(a(:)))||~isa(a,'double')||isempty(a)||ndims(a)>2||issparse(a)||...
            any(a(:)~=fix(a(:)))||any(abs(a(:))>flintmax)
        must(isequal(size(a),size(b)),['Tagged numeric dimensions changed at ' path]);
    end
    complexCount=double(~isreal(a));nonfiniteCount=double(any(~isfinite(a(:))));
elseif isstruct(a)
    must(isstruct(b)&&isequal(size(a),size(b))&&isequal(fieldnames(a),fieldnames(b)),['Struct layout changed at ' path]);
    names=fieldnames(a);
    for j=1:numel(a)
        for k=1:numel(names)
            [c,n]=compareValues(a(j).(names{k}),b(j).(names{k}),[path '.' names{k}]);
            complexCount=complexCount+c;nonfiniteCount=nonfiniteCount+n;
        end
    end
elseif iscell(a)
    must(iscell(b)&&isequal(size(a),size(b)),['Cell layout changed at ' path]);
    for j=1:numel(a)
        [c,n]=compareValues(a{j},b{j},sprintf('%s{%d}',path,j));
        complexCount=complexCount+c;nonfiniteCount=nonfiniteCount+n;
    end
else
    must(isequal(a,b),['Text changed at ' path]);
end
end
function expectInvalid(f)
caught=false;try,f();catch problem,caught=strcmp(problem.identifier,'qellipsoid:jsonRestore:InvalidTag');end
must(caught,'Malformed numeric tag was not rejected.');
end
function must(tf,message)
if ~all(tf(:)),error('qellipsoid:test:JSON','%s',message);end
end
