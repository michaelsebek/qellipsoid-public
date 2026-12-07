function F = family(P0,varargin)
% FAMILY Define a correlated ellipsoid of scalar quaternion polynomials.
%
%    Syntax
%      F = qellipsoid.family(P0,{G1,...,Gd},Name,Value,...)
%      F = qellipsoid.family(P0,'Factor',B,Name,Value,...)
%      F = qellipsoid.family(P0,'Shape',Sigma,Name,Value,...)
%
%    Inputs and options
%    P0 and Gj are scalar quaternion polynomial coefficient data in ascending
%    powers. B is a finite real 4*(grade+1)-by-d factor. Sigma is its
%    unit-budget symmetric PSD shape. Complete options and the distinction
%    between physical and synthetic coordinates are described below.
%
%    Description
%   F=qellipsoid.family(P0,{G1,...,Gd},'Weight',W,'Radius',r) means
%       P(theta)=P0+sum_j theta(j)*Gj,  theta'*W*theta <= r^2,
%   with REAL shared parameters theta and a real SPD metric W. Defaults:
%   W=eye(d), r=1. Rank-deficient and redundant generators are allowed.
%
%   F=qellipsoid.family(P0,'Factor',B,...) instead uses vec(delta q)=B*xi,
%   norm(xi)<=r. B has four rows per ascending coefficient. Its real
%   coordinates remain the supplied factor coordinates.
%   F=qellipsoid.family(P0,'Shape',Sigma,...) uses Sigma=B*B'. Sigma is a
%   real symmetric PSD coefficient shape, including singular shapes. A
%   synthesized factor does NOT identify original physical parameters.
%
%   P0,Gj are ascending real/complex coefficient vectors, explicit scalar
%   structs a,b,c,d, or coefficient cells. MathWorks quaternion inputs use
%   the public qstab.polycomponents adapter when available. Raw 4-by-N
%   component arrays are not guessed; put their rows in a,b,c,d fields.
%
%   Options: Radius=1, Grade=[] (pad only), Variable='s', Weight=[],
%   ParameterNames={}, Tolerance=1e-12, RepairPSD=false. Variable must be
%   's' in this public release. ParameterNames is a cell vector of nonempty
%   character rows, one per real coordinate. Weight is only
%   valid with generators. RepairPSD is only valid for a Shape: it permits
%   symmetrization and clipping negative eigenvalues whose size is at most
%   Tolerance times the shape norm; every correction is reported. Without
%   that explicit option even tiny negative eigenvalues are rejected.
%
%   F.center is 4-by-(grade+1), F.factor is the whitened real factor B,
%   F.generator is the original H (or supplied/synthesized factor), and
%   theta=F.parameterMap*xi when original coordinates are known. With
%   W=R'*R the factor is H/R; no explicit inverse of W is formed.
%   A separate actual nominal degree, uncertaintyDegree and declared grade
%   are retained. The constructor performs no stability test. Analysis of
%   the paper's fixed-degree radius requires a stable nonconstant nominal
%   polynomial and uncertaintyDegree<=degree.
%
%   Example: one shared real calibration error, not independent intervals:
%     F=qellipsoid.family([1 2 1],{[1i 1]},'Radius',0.5);
%     E=qellipsoid.valueellipsoid(F,1,[1;0;0]);
%
%    Outputs
%    F is an ordinary validated coefficient-family structure. Main fields are
%    center, generator, factor, weight, parameterMap, parameterMetricFactor,
%    radius, grade, degree, uncertaintyDegree, parameterNames and definition.
%    It contains no custom objects and no stability decision.
%
%    Examples
%      F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
%          'Weight',[2 .25;.25 1],'Radius',.25);
%      [P,Info] = qellipsoid.member(F,[.1;-.05]);
%
%    See also qellipsoid.member, qellipsoid.sample, qellipsoid.valueellipsoid.
C=qellipsoid.internal.polycomponents(P0);
source='';data=[];G={};
if ~isempty(varargin)&&iscell(varargin{1})
    G=varargin{1};varargin=varargin(2:end);source='generators';
    if ~isempty(G)&&~isvector(G),error('qellipsoid:InvalidGenerators','Use a cell vector of polynomial generators.');end
end
o=struct('weight',[],'radius',1,'grade',[],'variable','s', ...
    'parameternames',{{}},'tolerance',1e-12,'repairpsd',false);
if rem(numel(varargin),2),error('qellipsoid:InvalidOptions','Use complete name/value option pairs.');end
seen={};
for j=1:2:numel(varargin)
    key=localText(varargin{j});v=varargin{j+1};
    if any(strcmp(key,seen)),error('qellipsoid:DuplicateOption','Duplicate option: %s.',key);end
    seen{end+1}=key; %#ok<AGROW>
    if any(strcmp(key,{'factor','shape'}))
        if ~isempty(source),error('qellipsoid:ConflictingDefinition','Choose exactly one of generators, Factor or Shape.');end
        source=key;data=v;
    elseif isfield(o,key),o.(key)=v;
    else,error('qellipsoid:UnknownOption','Unknown option: %s.',key);end
end
if isempty(source),error('qellipsoid:MissingDefinition','Supply a generator cell vector, Factor or Shape.');end
if ~(islogical(o.repairpsd)||isnumeric(o.repairpsd))||~isscalar(o.repairpsd)||~isreal(o.repairpsd)||~any(o.repairpsd==[0 1])
    error('qellipsoid:InvalidRepair','RepairPSD must be true or false.');
end
if ~strcmp(source,'generators')&&any(strcmp('weight',seen))
    error('qellipsoid:InvalidWeight','Weight is only valid with the generator form.');
end
if ~strcmp(source,'shape')&&o.repairpsd
    error('qellipsoid:InvalidRepair','RepairPSD is only valid for Shape input.');
end
inputGrade=size(C,2)-1;
if strcmp(source,'generators')
    GC=cell(1,numel(G));
    for j=1:numel(G),GC{j}=qellipsoid.internal.polycomponents(G{j});inputGrade=max(inputGrade,size(GC{j},2)-1);end
else
    if ~isnumeric(data)||~isreal(data)||ndims(data)>2||size(data,1)<4||rem(size(data,1),4)||any(~isfinite(data(:)))
        error('qellipsoid:InvalidShapeData','Factor/Shape must be finite real matrices with a positive multiple of four rows.');
    end
    if strcmp(source,'shape')&&size(data,1)~=size(data,2),error('qellipsoid:InvalidShapeData','Shape must be square.');end
    inputGrade=max(inputGrade,size(data,1)/4-1);
end
if isempty(o.grade),o.grade=inputGrade;end
if ~isnumeric(o.grade)||~isreal(o.grade)||~isscalar(o.grade)||~isfinite(o.grade)||o.grade<0||o.grade~=fix(o.grade)||o.grade<inputGrade
    error('qellipsoid:InvalidGrade','Grade must be a nonnegative integer at least the supplied polynomial/factor grade.');
end
g=double(o.grade);C(:,end+1:g+1)=0;N=4*(g+1);
if strcmp(source,'generators')
    data=zeros(N,numel(G));
    for j=1:numel(G),c=GC{j};c(:,end+1:g+1)=0;data(:,j)=c(:);end
elseif strcmp(source,'factor')
    data=double(data);data(end+1:N,:)=0;
else
    data=double(data);data(end+1:N,:)=0;data(:,end+1:N)=0;
end
definition=struct('schema','qellipsoid.definition.1','sourceType',source, ...
    'center',C,'data',data,'weight',o.weight,'radius',o.radius,'grade',g, ...
    'variable',o.variable,'parameterNames',{o.parameternames}, ...
    'tolerance',o.tolerance,'repairPSD',o.repairpsd);
F=qellipsoid.internal.buildFamily(definition);
end

function name=localText(x)
if ischar(x)&&isrow(x),name=lower(x);
elseif isstring(x)&&isscalar(x),name=lower(char(x));
else,error('qellipsoid:InvalidOptions','Option names must be scalar text.');end
end
