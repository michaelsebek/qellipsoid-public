function F = buildFamily(D)
% BUILDFAMILY Validate the retained definition and derive canonical fields.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      F = qellipsoid.internal.buildFamily(D)
%
%    Inputs and options
%    D is a complete qellipsoid.definition.1 structure retained by
%    qellipsoid.family. The constructor validates source type, dimensions,
%    metric, radius, degree, parameter names and optional PSD repair.
%
%    Outputs
%    F is the canonical ordinary family with derived factors, ranks,
%    coordinate maps and retained definition. Rebuilding does not perform
%    stability analysis or infer physical coordinates from a supplied shape.
%
%    Developer example
%      F = qellipsoid.family([1 1],{1});
%     rebuilt = qellipsoid.internal.buildFamily(F.definition);
%     assert(isequal(rebuilt.center,F.center));
%
%    See also qellipsoid.family, qellipsoid.internal.validateFamily.
req={'schema','sourceType','center','data','weight','radius','grade','variable','parameterNames','tolerance','repairPSD'};
if ~isstruct(D)||~isscalar(D)||~all(isfield(D,req))||~strcmp(D.schema,'qellipsoid.definition.1')
    error('qellipsoid:InvalidDefinition','A complete qellipsoid definition is required.');
end
g=D.grade;tol=D.tolerance;
if ~isnumeric(g)||~isreal(g)||~isscalar(g)||~isfinite(g)||g<0||g~=fix(g)
    error('qellipsoid:InvalidGrade','Declared grade must be a nonnegative integer.');
end
if ~isnumeric(tol)||~isreal(tol)||~isscalar(tol)||~isfinite(tol)||tol<=0||tol>=1
    error('qellipsoid:InvalidTolerance','Tolerance must lie strictly between zero and one.');
end
if ~((ischar(D.variable)&&isrow(D.variable))||(isstring(D.variable)&&isscalar(D.variable)))||~strcmpi(char(D.variable),'s')
    error('qellipsoid:UnsupportedVariable','This release supports the continuous-time variable s only.');
end
if ~isnumeric(D.radius)||~isreal(D.radius)||~isscalar(D.radius)||~isfinite(D.radius)||D.radius<0
    error('qellipsoid:InvalidRadius','Radius must be a finite nonnegative real number.');
end
if ~(islogical(D.repairPSD)||isnumeric(D.repairPSD))||~isscalar(D.repairPSD)||~isreal(D.repairPSD)||~any(D.repairPSD==[0 1])
    error('qellipsoid:InvalidRepair','RepairPSD must be true or false.');
end
N=4*(g+1);C=D.center;H=D.data;
if ~isnumeric(C)||~isreal(C)||~isequal(size(C),[4,g+1])||any(~isfinite(C(:)))|| ...
        ~isnumeric(H)||~isreal(H)||ndims(H)>2||size(H,1)~=N||any(~isfinite(H(:)))
    error('qellipsoid:InvalidDefinition','Finite real center and uncertainty data must match the declared grade.');
end
C=double(C);H=double(H);source=D.sourceType;
if ~ischar(source)||~isrow(source)||~any(strcmp(source,{'generators','factor','shape'}))
    error('qellipsoid:InvalidDefinition','Unknown uncertainty source type.');
end
repair=struct('requested',logical(D.repairPSD),'applied',false,'norm',0,'symmetryError',0,'mostNegativeEigenvalue',0);
switch source
    case 'generators'
        d=size(H,2);W=D.weight;if isempty(W),W=eye(d);end
        if ~isnumeric(W)||~isreal(W)||~isequal(size(W),[d d])||any(~isfinite(W(:)))||~isequal(W,W.')
            error('qellipsoid:InvalidWeight','Weight must be a finite real symmetric d-by-d matrix.');
        end
        W=double(W);
        if d==0,R=zeros(0);else,[R,flag]=chol(W);if flag,error('qellipsoid:InvalidWeight','Weight must be positive definite; express singular coefficient shapes with dependent generators.');end,end
        B=H/R;parameterMap=R\eye(d);hasOriginal=true;meaning='original-real-parameters';
    case 'factor'
        if ~isempty(D.weight)||D.repairPSD,error('qellipsoid:InvalidDefinition','Factor input has no separate Weight or PSD repair.');end
        B=H;d=size(B,2);W=eye(d);R=eye(d);parameterMap=eye(d);hasOriginal=true;meaning='supplied-factor-coordinates';
    case 'shape'
        if ~isempty(D.weight)||~isequal(size(H),[N N]),error('qellipsoid:InvalidShapeData','Shape must be square and have no separate Weight.');end
        Sigma=H;scale=max(norm(Sigma,'fro'),realmin);skew=norm(Sigma-Sigma.','fro');
        if ~isfinite(scale)
            error('qellipsoid:ShapeOverflow','The shape norm is outside floating-point range. Rescale the shape and its budget.');
        end
        repair.symmetryError=skew;
        if skew>0 && (~D.repairPSD||skew>tol*scale)
            error('qellipsoid:InvalidShape','Shape must be symmetric; explicit RepairPSD allows only roundoff-sized corrections.');
        end
        Sigma=Sigma+(Sigma.'-Sigma)/2;[U,T]=eig(Sigma);e=real(diag(T));minE=min(e);repair.mostNegativeEigenvalue=minE;
        if minE<0 && (~D.repairPSD||-minE>tol*scale)
            error('qellipsoid:NotPositiveSemidefinite','Shape has a negative eigenvalue. Use RepairPSD=true only for a documented roundoff-sized correction.');
        end
        e=max(e,0);positive=e>0;B=U(:,positive)*diag(sqrt(e(positive)));d=size(B,2);
        repair.applied=(skew>0||minE<0);repair.norm=norm(B*B.'-H,'fro');
        H=B;W=eye(d);R=eye(d);parameterMap=[];hasOriginal=false;meaning='synthetic-shape-factor-coordinates';
    otherwise,error('qellipsoid:InvalidDefinition','Unknown uncertainty source type.');
end
if any(~isfinite(B(:)))||any(~isfinite(parameterMap(:)))
    error('qellipsoid:IllConditionedMetric','The metric produces nonfinite whitened factors. Rescale the parameters.');
end
names=D.parameterNames;
if isempty(names)
    names=cell(1,d);for j=1:d,names{j}=sprintf('parameter%d',j);end
elseif ~iscell(names)||numel(names)~=d||~all(cellfun(@(x)ischar(x)&&isrow(x)&&~isempty(x),names))
    error('qellipsoid:InvalidParameterNames','ParameterNames must contain one nonempty character name per real coordinate.');
end
names=reshape(names,1,[]);
nz=find(any(C~=0,1),1,'last');if isempty(nz),n=-Inf;else,n=nz-1;end
active=reshape(any(B~=0,2),4,g+1);nz=find(any(active,1),1,'last');
if isempty(nz),m=0;zero=true;else,m=nz-1;zero=false;end
sv=svd(B);if isempty(sv)||sv(1)==0,rk=0;else,rk=sum(sv>max(tol*sv(1),max(size(B))*eps(sv(1))));end
D.center=C;D.data=double(D.data);D.grade=double(g);D.radius=double(D.radius);D.variable='s';D.tolerance=double(tol);D.repairPSD=logical(D.repairPSD);D.parameterNames=names;
F=struct('schema','qellipsoid.family.1','kind','ellipsoid','variable','s', ...
    'center',C,'factor',B,'generator',H,'weight',W,'parameterMap',parameterMap, ...
    'parameterMetricFactor',R,'radius',D.radius,'degree',n,'grade',double(g), ...
    'uncertaintyDegree',m,'parameterDimension',d,'rank',rk, ...
    'isZeroUncertainty',zero,'hasPhysicalParameters',hasOriginal,'parameterMeaning',meaning, ...
    'parameterNames',{names},'sourceType',source,'shapeRepair',repair,'definition',D, ...
    'coefficientOrder','ascending','componentOrder','real,i,j,k','assurance','floating-point representation');
end
