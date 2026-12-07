function [bounds,Info] = stabilityradius(first,varargin)
% STABILITYRADIUS First fixed-degree Hurwitz loss of an ellipsoidal family.
%
%    Syntax
%      [bounds,Info] = qellipsoid.stabilityradius(F,Name,Value,...)
%      [bounds,Info] = qellipsoid.stabilityradius(P0,S,Name,Value,...)
%
%    Inputs and options
%    F is a complete coefficient family; alternatively P0 is a nominal
%    polynomial and S a recovered boundary field. Require a strictly Hurwitz
%    nominal of actual degree n>=1 and uncertain degree m<=n. The complete
%    search options/defaults are listed below. Public qstab.isstable is
%    required; qstab.ballradius is used when requested and available.
%
%    Description
%   [BOUNDS,I] = qellipsoid.stabilityradius(F) uses a qellipsoid.family.
%   [BOUNDS,I] = qellipsoid.stabilityradius(P0,S) uses a nominal polynomial
%   and a qellipsoid.recover boundary-shape description. S without a checked
%   lift has conditional physical meaning; it does not identify a coefficient
%   family or original physical parameters.
%   A nonzero observation NoiseBound or failed linear consistency is rejected;
%   use the separate recovery/noise diagnostics for observation uncertainty.
%
%   BOUNDS=[lower upper] is the ABSOLUTE unit-shape budget r*, not a multiple
%   of F.radius. The output must be read with I.status and I.assurance.
%   General anisotropic upper values are feasible contacts checked in double
%   precision. Lower values use sufficient GLOBAL bounds, never a grid
%   minimum. These are numerical bounds, NOT outward-rounded proof intervals.
%   I.isCertificate=false. qellipsoid.articlecertificate supplies separately
%   identified analytic template certificates.
%
%   Options (complete, case-insensitive names):
%     Method          'auto' ('search' suppresses closed-form shortcuts;
%                     'isotropic' requires an isotropic coefficient shape)
%     AbsTol          1e-5       target numerical bracket width contribution
%     RelTol          1e-4       target relative bracket width contribution
%     Tolerance       1e-10      rank/range/residual decision tolerance
%     MaxTime         30         seconds, cooperatively checked between calls
%     MaxEvaluations  6000       contact evaluations (qstab bound has own cap)
%     NumFrequencies  25         initial compactified frequency grid
%     NumDirections   26         deterministic sphere directions, including axes
%     RefineStarts    8          local refinements, not a global certificate
%     UseBallBound    true       use public qstab.ballradius global lower bound
%     BoundMaxCells   1024       qstab bound cell budget
%
%   Only continuous-time scalar polynomials with stable nominal actual degree
%   n>=1 and uncertain degree m<=n are covered. Leading cancellation is
%   handled explicitly and reported as degreeLoss. Failure to find a contact
%   does NOT imply an infinite radius. The routines require public qstab for
%   nominal stability and, when selected, the coefficient-ball bound.
%
%
%    Outputs
%    bounds=[lower upper] are absolute numerical first-loss budgets. Info
%    contains status, assurance, isCertificate=false, witness/scope,
%    frequency, direction, limitingEvent, lowerSource, upperSource,
%    termination, evaluations, nominal and options. A finite grid minimum
%    never supplies a lower bound. Read conditionalOnPhysicalRealizability for
%    field input.
%
%    Examples
%      X = qellipsoid.example('unitball');
%      [bounds,Info] = qellipsoid.stabilityradius(X.family);
%      Info.status
%      % The separate analytic reference is 1/sqrt(3).
%
%    See also qellipsoid.contact, qellipsoid.robuststable, qellipsoid.articlecertificate.
timer=tic;
[M,op]=localModel(first,varargin);
o=localOptions(op);
Info=localReport(M,o);
bounds=[0 Inf];
if isempty(which('qstab.isstable'))
    error('qellipsoid:MissingDependency','stabilityradius requires public qstab.isstable on the path (tested with qstab 0.20.0).');
end
if M.n<1 || M.m>M.n || ~strcmp(M.variable,'s')
    Info.status='assumptionFailed';
    Info.message='Require a continuous-time, positive actual nominal degree and uncertainty degree no greater than that degree.';
    Info.elapsed=toc(timer);
    return
end
if ~isempty(M.S) && (M.S.noiseBound>0 || ~M.S.linearConsistency.pass)
    Info.status='assumptionFailed';
    Info.message=['This radius routine requires zero observation NoiseBound and satisfied linear consistency. ' ...
        'It does not propagate an observation-error neighborhood; use the separate recovery/noise diagnostics.'];
    Info.elapsed=toc(timer);return
end
[tf,nominal]=qstab.isstable(localParts(M.C),'Variable','s','Tolerance',o.Tolerance);
Info.nominal=nominal;Info.dependency=struct('isstable',which('qstab.isstable'));
if tf~=1
    Info.status='assumptionFailed';Info.nominalDecision=tf;
    Info.message='The nominal polynomial was not established strictly Hurwitz by qstab.';
    Info.elapsed=toc(timer);return
end
if ~isempty(M.B) && ~any(M.B(:))
    Info=localUnbounded(Info,'The coefficient generator is exactly zero; the family is the checked stable singleton.');
    Info.elapsed=toc(timer);bounds=[Inf Inf];return
end
if M.hasFactor && size(M.B,2)==0
    Info=localUnbounded(Info,'There are no uncertainty directions; the family is the checked stable singleton.');
    Info.elapsed=toc(timer);bounds=[Inf Inf];return
end
if M.hasFactor && strcmp(o.Method,'auto')
    [done,closed]=localFirstOrder(M,o);
    if done
        Info=localMerge(Info,closed);Info.elapsed=toc(timer);
        bounds=[Info.lower Info.upper];return
    end
end

% Exact zero rows may be omitted, but no nonzero direction is truncated here.
iso=localIsotropy(M,o);
Info.isotropic=iso.detected;Info.isotropyResidual=iso.error;
if strcmp(o.Method,'isotropic') && ~iso.detected
    error('qellipsoid:NotIsotropic','Method isotropic requires a verified coefficient-factor isotropic shape.');
end
lower=0;best=localEmptyPoint();count=0;invalidField=false;shapeRoundoffCorrection=0;
candidateGrid=zeros(0,5);boundReport=[];termination='completed';

% Both endpoints precede any finite-frequency search. In particular infinity
% is a leading-coefficient test and has no fabricated finite frequency.
evalPoint(0,[1;0;0]);evalPoint(pi,[1;0;0]);

if M.hasFactor && o.UseBallBound && ~isempty(which('qstab.ballradius')) && toc(timer)<o.MaxTime
    gamma=zeros(1,M.n+1);
    for k=0:M.n,gamma(k+1)=norm(M.B(4*k+(1:4),:),2);end
    exponent=Inf;
    if iso.detected && iso.diagonal
        gamma=sqrt(max(0,diag(iso.V))).';exponent=2;
    end
    remaining=max(0,o.MaxTime-toc(timer));
    if isinf(remaining),boundTime=10;else,boundTime=min(10,remaining/3);end
    if boundTime>0
        try
            [bb,br]=qstab.ballradius(localParts(M.C),gamma,'Exponent',exponent,...
                'Variable','s','AbsTol',o.AbsTol,'RelTol',o.RelTol,...
                'Tolerance',o.Tolerance,'MaxCells',o.BoundMaxCells,'MaxTime',boundTime);
            boundReport=br;
            if isnumeric(bb)&&numel(bb)==2&&isreal(bb)&&all(~isnan(bb))&&bb(1)>=0&&bb(1)<=bb(2)
                lower=bb(1);
                Info.lowerSource=sprintf('public qstab.ballradius, Exponent=%g, coefficient-family containment',exponent);
            else
                Info.boundFailure=struct('identifier','qellipsoid:InvalidEnclosingBracket',...
                    'message','The optional qstab enclosure returned a malformed or inverted bracket; its lower bound was discarded.');
            end
            % Its upper witness belongs to the enclosing family. It is not
            % transferred, even in a numerically detected isotropic case.
        catch problem
            Info.boundFailure=struct('identifier',problem.identifier,'message',problem.message);
            Info.lowerSource='zero; optional qstab bound did not complete';
        end
    end
end

phis=linspace(0,pi,o.NumFrequencies);
if iso.detected
    for j=2:numel(phis)-1
        if exhausted(),break;end
        [~,u]=localModulus(M.C,phis(j));P=evalPoint(phis(j),u);
        candidateGrid(end+1,:)=[P.score phis(j) 0 0 P.cost]; %#ok<AGROW>
    end
    % Scalar local refinement creates upper contacts only.
    [~,order]=sort(candidateGrid(:,1));
    for t=1:min(o.RefineStarts,numel(order))
        if exhausted(),break;end
        p=candidateGrid(order(t),2);step=pi/(o.NumFrequencies-1);
        a=max(0,p-step);b=min(pi,p+step);
        try
            fminbnd(@scalarObjective,a,b,optimset('Display','off','TolX',max(1e-12,o.AbsTol*1e-3),...
                'MaxFunEvals',min(200,max(1,o.MaxEvaluations-count))));
        catch problem
            if ~strcmp(problem.identifier,'qellipsoid:SearchBudget'),rethrow(problem);end
        end
    end
    % Lipschitz subdivision gives a global NUMERICAL lower bound over phi.
    % The class-minimum modulus is uniformly Lipschitz with constant Lp;
    % the perturbation gain has constant LA. No sample minimum is a lower.
    if ~exhausted() && (~isfinite(best.cost)||best.cost-lower>o.AbsTol+o.RelTol*best.cost)
        [isoLower,isoCells]=isoSubdivision();
        if isfinite(isoLower)&&isoLower>=lower
            lower=isoLower;Info.lowerSource='global normalized isotropic Lipschitz subdivision';
        end
        Info.isotropicCells=isoCells;
    end
else
    dirs=localDirections(o.NumDirections);
    for j=2:numel(phis)-1
        if exhausted(),break;end
        for k=1:size(dirs,2)
            if exhausted(),break;end
            u=dirs(:,k);P=evalPoint(phis(j),u);
            az=atan2(u(2),u(1));el=asin(max(-1,min(1,u(3))));
            candidateGrid(end+1,:)=[P.score phis(j) az el P.cost]; %#ok<AGROW>
        end
    end
    [~,order]=sort(candidateGrid(:,1));chosen=zeros(0,3);
    for j=1:numel(order)
        if size(chosen,1)>=o.RefineStarts||exhausted(),break;end
        v=candidateGrid(order(j),2:4);
        if ~isempty(chosen)&&min(sqrt(sum(bsxfun(@minus,chosen,v).^2,2)))<0.25,continue;end
        chosen(end+1,:)=v; %#ok<AGROW>
        try
            fminsearch(@sphereObjective,v,optimset('Display','off','TolX',1e-10,'TolFun',1e-13,...
                'MaxIter',400,'MaxFunEvals',min(800,max(1,o.MaxEvaluations-count))));
        catch problem
            if ~strcmp(problem.identifier,'qellipsoid:SearchBudget'),rethrow(problem);end
        end
    end
end

if invalidField
    Info.status='invalidBoundaryField';Info.message='A reconstructed shape has a materially negative eigenvalue at a searched point; a physical coefficient ellipsoid is not established.';
    Info.lower=NaN;Info.upper=NaN;Info.estimate=NaN;
    Info.isCertificate=false;bounds=[NaN NaN];
elseif isfinite(best.cost)
    Info=localCopyPoint(Info,best,M,o.Tolerance);
    best.cost=Info.witness.cost;
    Info.lower=lower;Info.upper=best.cost;Info.estimate=best.cost;
    if ~Info.witness.valid
        Info.status='witnessReconstructionFailed';Info.lower=0;Info.upper=Inf;Info.estimate=NaN;
        Info.message='The selected contact could not be reproduced reliably in the supplied parameter coordinates; its upper bound is discarded.';
        Info.discardedLower=lower;Info.discardedUpper=best.cost;
    elseif lower>best.cost+max(o.AbsTol,100*o.Tolerance*max(1,best.cost))
        Info.status='inconsistentNumericalBounds';Info.lower=0;
        Info.message='The computed sufficient lower bound exceeds the contact; lower bound discarded and discrepancy retained.';
        Info.discardedLower=lower;
    elseif best.cost-lower<=o.AbsTol+o.RelTol*best.cost
        Info.status='converged';Info.message='The numerical lower/upper gap meets the requested tolerance; this is not an interval-arithmetic certificate.';
        if lower>best.cost
            Info.discardedLower=lower;Info.lower=best.cost;
            Info.lowerAdjustment='Tiny inverted numerical bracket lowered to the reachable upper contact.';
        end
    else
        Info.status='bounded';Info.message='A numerical feasible contact and a sufficient global lower bound are available; the global minimum is not resolved to the requested tolerance.';
    end
    bounds=[Info.lower Info.upper];
else
    Info.lower=lower;Info.upper=Inf;Info.estimate=NaN;Info.status='undetermined';
    Info.message='No finite admissible contact was resolved within the search budget; this does not prove an infinite radius.';
    if isinf(lower)
        Info=localUnbounded(Info,'The sufficient coefficient-ball enclosure has infinite numerical radius.');
        Info.lowerSource='public qstab.ballradius; infinite radius of the containing coefficient family';
    end
    bounds=[Info.lower Info.upper];
end
if count>=o.MaxEvaluations,termination='MaxEvaluations';elseif toc(timer)>=o.MaxTime,termination='MaxTime';end
Info.evaluations=count;Info.elapsed=toc(timer);Info.termination=termination;
Info.boundReport=boundReport;
Info.shapeFactorRoundoffCorrection=shapeRoundoffCorrection;
Info.method=ternary(iso.detected,'isotropic frequency search and global bounds','full-sphere numerical contact search and global sufficient bound');
Info.searchIsExhaustive=false;

    function tf=exhausted()
        tf=count>=o.MaxEvaluations||toc(timer)>=o.MaxTime;
    end
    function P=evalPoint(phi,u)
        if exhausted(),P=localEmptyPoint();return;end
        count=count+1;
        P=localPoint(M,phi,u,o.Tolerance);
        if P.invalidField,invalidField=true;end
        shapeRoundoffCorrection=max(shapeRoundoffCorrection,P.shapeRoundoffCorrection);
        if P.valid && P.cost<best.cost,best=P;end
    end
    function y=scalarObjective(phi)
        if exhausted(),error('qellipsoid:SearchBudget','Numerical search budget reached.');end
        [~,u]=localModulus(M.C,phi);P=evalPoint(phi,u);y=P.score;
    end
    function y=sphereObjective(v)
        if exhausted(),error('qellipsoid:SearchBudget','Numerical search budget reached.');end
        phi=mod(v(1),2*pi);if phi>pi,phi=2*pi-phi;end
        u=[cos(v(2))*cos(v(3));sin(v(2))*cos(v(3));sin(v(3))];
        P=evalPoint(phi,u);y=P.score;
    end
    function [L,cells]=isoSubdivision()
        Lp=0;LA=0;amplitude=0;sensitivity=0;
        for kk=0:M.n
            amplitude=amplitude+norm(M.C(:,kk+1));
            sensitivity=sensitivity+norm(M.B(4*kk+(1:4),:),2);
        end
        Lp=M.n*amplitude/2;LA=M.n*sensitivity/2;
        guardP=512*eps*(M.n+1)*max(amplitude,realmin);
        guardA=512*eps*(M.n+1)*max(sensitivity,realmin);
        cells=zeros(0,3);initial=linspace(0,pi,9);
        for jj=1:8
            if exhausted(),L=0;return;end
            cells(end+1,:)=[initial(jj) initial(jj+1) cellLower(initial(jj),initial(jj+1))]; %#ok<AGROW>
        end
        while ~exhausted()
            [L,jj]=min(cells(:,3));
            if isfinite(best.cost)&&best.cost-L<=o.AbsTol+o.RelTol*best.cost,return;end
            aa=cells(jj,1);bb=cells(jj,2);mm=(aa+bb)/2;
            if mm==aa||mm==bb,return;end
            if o.MaxEvaluations-count<2,return;end
            l1=cellLower(aa,mm);l2=cellLower(mm,bb);
            cells(jj,:)=[aa mm l1];cells(end+1,:)=[mm bb l2]; %#ok<AGROW>
        end
        L=min(cells(:,3));
        function lb=cellLower(aa,bb)
            mid=(aa+bb)/2;half=(bb-aa)/2;
            [m0,u]=localModulus(M.C,mid);evalPoint(mid,u);
            % ||E_normalized||^2<=1. Thus the isotropy residual is also
            % a valid uniform shape-error allowance at this midpoint.
            a0=cos(mid/2);b0=sin(mid/2);z=zeros(M.n+1,1);
            for kk=0:M.n,z(kk+1)=a0^(M.n-kk)*b0^kk*(1i^kk);end
            w=real(z'*iso.V*z);
            supGain=sqrt(max(0,w)+iso.error)+guardA+LA*half;
            num=max(0,m0-guardP-Lp*half);
            if supGain==0,if num>0,lb=Inf;else,lb=0;end
            else,lb=num/supGain;end
        end
    end
end

function [M,op]=localModel(first,args)
M=struct('hasFactor',false,'F',[],'S',[],'C',[],'B',[],'n',0,'m',0,...
    'variable','s','scope','coefficient-family','conditional',false,'operatingRadius',NaN,...
    'liftFactorizationResidual',0);
if isstruct(first)&&isfield(first,'schema')&&strcmp(first.schema,'qellipsoid.family.1')
    F=qellipsoid.internal.validateFamily(first);M.F=F;M.hasFactor=true;
    M.C=F.center;M.B=F.factor;M.n=F.degree;M.m=F.uncertaintyDegree;
    M.variable=F.variable;M.operatingRadius=F.radius;op=args;
else
    if isempty(args),error('qellipsoid:stabilityradius:Arguments','Supply a family or P0 and a reconstructed boundary shape.');end
    S=qellipsoid.internal.validateShape(args{1});M.S=S;M.scope='reconstructed-boundary-field';
    M.C=qellipsoid.internal.polycomponents(first);nz=find(any(M.C~=0,1),1,'last');
    if isempty(nz),M.n=-1;else,M.n=nz-1;end
    M.m=S.degree;M.conditional=isempty(S.lift);op=args(2:end);
    if ~isempty(S.lift)
        D=(S.lift+S.lift.')/2;[U,L]=eig(D);l=diag(L);l=max(0,l);
        B=U(:,l>0)*diag(sqrt(l(l>0)));
        M.liftFactorizationResidual=norm(B*B.'-D,2);
        if M.n>=M.m
            M.B=[B;zeros(4*(M.n-M.m),size(B,2))];M.hasFactor=true;
        end
        M.scope='chosen-PSD-lift';
    end
end
if M.n>=0
    M.C=M.C(:,1:M.n+1);
    if M.hasFactor && M.m<=M.n,M.B=M.B(1:4*(M.n+1),:);end
end
end

function o=localOptions(args)
o=struct('Method','auto','AbsTol',1e-5,'RelTol',1e-4,'Tolerance',1e-10,...
    'MaxTime',30,'MaxEvaluations',6000,'NumFrequencies',25,'NumDirections',26,...
    'RefineStarts',8,'UseBallBound',true,'BoundMaxCells',1024);
if rem(numel(args),2),error('qellipsoid:stabilityradius:Options','Use complete name/value option pairs.');end
names=fieldnames(o);seen={};
for j=1:2:numel(args)
    key=args{j};if ~(ischar(key)||(isstring(key)&&isscalar(key))),error('qellipsoid:stabilityradius:Options','Option names must be text.');end
    k=find(strcmpi(char(key),names),1);
    if isempty(k),error('qellipsoid:stabilityradius:Options','Unknown option: %s.',char(key));end
    if any(strcmp(names{k},seen)),error('qellipsoid:stabilityradius:Options','Duplicate option: %s.',names{k});end
    seen{end+1}=names{k};o.(names{k})=args{j+1}; %#ok<AGROW>
end
if ~(ischar(o.Method)||(isstring(o.Method)&&isscalar(o.Method))),error('qellipsoid:stabilityradius:Method','Method must be text.');end
o.Method=lower(char(o.Method));
if ~any(strcmp(o.Method,{'auto','search','isotropic'})),error('qellipsoid:stabilityradius:Method','Use Method auto, search or isotropic.');end
for name={'AbsTol','RelTol','Tolerance'}
    x=o.(name{1});if ~(isnumeric(x)&&isreal(x)&&isscalar(x)&&isfinite(x)&&x>0&&x<1)
        error('qellipsoid:stabilityradius:Options','%s must lie strictly between zero and one.',name{1});end
end
x=o.MaxTime;if ~(isnumeric(x)&&isreal(x)&&isscalar(x)&&~isnan(x)&&x>0),error('qellipsoid:stabilityradius:Options','MaxTime must be positive.');end
for name={'MaxEvaluations','NumFrequencies','NumDirections','RefineStarts','BoundMaxCells'}
    x=o.(name{1});if ~(isnumeric(x)&&isreal(x)&&isscalar(x)&&isfinite(x)&&x>=0&&x==fix(x))
        error('qellipsoid:stabilityradius:Options','%s must be a nonnegative integer.',name{1});end
end
if o.MaxEvaluations<2||o.NumFrequencies<3||o.NumDirections<6||o.BoundMaxCells<1
    error('qellipsoid:stabilityradius:Options','Require MaxEvaluations>=2, NumFrequencies>=3, NumDirections>=6 and BoundMaxCells>=1.');end
if ~(islogical(o.UseBallBound)&&isscalar(o.UseBallBound))
    if isnumeric(o.UseBallBound)&&isscalar(o.UseBallBound)&&any(o.UseBallBound==[0 1]),o.UseBallBound=logical(o.UseBallBound);
    else,error('qellipsoid:stabilityradius:Options','UseBallBound must be a scalar logical.');end
end
end

function I=localReport(M,o)
I=struct('schema','qellipsoid.radius.1','lower',0,'upper',Inf,'estimate',NaN,...
    'status','undetermined','message','','assurance','floating-point numerical bounds and residual checks; not validated interval arithmetic',...
    'isCertificate',false,'method','','limitingEvent','unresolved','frequency',NaN,'direction',[],...
    'residual',NaN,'witness',[],'lowerSource','zero','upperSource','none',...
    'conditionalOnPhysicalRealizability',M.conditional,'witnessScope',M.scope,...
    'liftFactorizationResidual',M.liftFactorizationResidual,...
    'operatingRadius',M.operatingRadius,'nominalDegree',M.n,'uncertaintyDegree',M.m,...
    'options',o,'evaluations',0,'elapsed',0,'termination','notStarted','searchIsExhaustive',false);
end

function P=localEmptyPoint()
P=struct('valid',false,'cost',Inf,'score',realmax/1024,'phi',NaN,'direction',[],...
    'xi',[],'residual',Inf,'rangeResidual',Inf,'rank',0,'rankUncertain',false,...
    'invalidField',false,'shapeRoundoffCorrection',0,'event','unresolved','normalizedCenter',[],'normalizedFactor',[]);
end

function P=localPoint(M,phi,u,tol)
P=localEmptyPoint();P.phi=phi;P.direction=u(:);
[b,A,invalid,correction]=localNormalized(M,phi,u,tol);P.invalidField=invalid;
P.shapeRoundoffCorrection=correction;
if invalid||any(~isfinite([b(:);A(:)])),return;end
[xi,N]=qellipsoid.internal.minnorm(A,b,tol);
P.residual=N.residual;P.rangeResidual=N.rangeResidual;P.rank=N.rank;P.rankUncertain=N.rankUncertain;
P.normalizedCenter=-b;P.normalizedFactor=A;
P.event=ternary(phi==pi,'degreeLoss','finiteContact');
if N.reachable&&isfinite(N.cost)
    P.valid=true;P.xi=xi;P.cost=N.cost;P.score=min(realmax/1024,N.cost^2);
else
    % A finite merit is used ONLY to steer local searches toward a reachable
    % point. It is never accepted as a contact or used as a radius bound.
    if isempty(A)||norm(A,'fro')==0,z=zeros(size(A,2),1);
    else,z=pinv(A,tol*norm(A,2))*b;end
    e=norm(A*z-b)/max(norm(b),realmin);v=norm(z)^2;
    P.score=min(realmax/1024,v+1e10*e^2*(1+min(v,1e8)));
end
end

function [b,A,invalid,correction]=localNormalized(M,phi,u,tol)
n=M.n;invalid=false;correction=0;
if phi==0,alpha=1;beta=0;elseif phi==pi,alpha=0;beta=1;
else,alpha=cos(phi/2);beta=sin(phi/2);end
q=[1;0;0;0];U=[0;u(:)];b=zeros(4,1);
if M.hasFactor,A=zeros(4,size(M.B,2));else,A=[];end
for k=0:n
    w=alpha^(n-k)*beta^k;
    b=b-w*qellipsoid.internal.qmul(M.C(:,k+1),q);
    if M.hasFactor,A=A+w*qellipsoid.internal.rightMatrix(q)*M.B(4*k+(1:4),:);end
    q=qellipsoid.internal.qmul(q,U);
end
if ~M.hasFactor
    K=qellipsoid.internal.shapeAtPhi(M.S,phi,u);
    K=alpha^(2*(n-M.m))*K;K=(K+K.')/2;
    [V,D]=eig(K);d=real(diag(D));scale=max(norm(K,2),realmin);
    if min(d)<-10*tol*scale,invalid=true;A=zeros(4,0);return;end
    correction=max(0,-min(d));
    d=max(0,d);keep=d>0;A=V(:,keep)*diag(sqrt(d(keep)));
end
end

function [modulus,u]=localModulus(C,phi)
n=size(C,2)-1;
if phi==0,a=1;b=0;elseif phi==pi,a=0;b=1;else,a=cos(phi/2);b=sin(phi/2);end
v=zeros(4,1);
for k=0:n,v=v+C(:,k+1)*(a^(n-k)*b^k)*(1i^k);end
Z=[v(1)+1i*v(2),v(3)+1i*v(4);-v(3)+1i*v(4),v(1)-1i*v(2)];
s=svd(Z);modulus=s(end);even=real(v);odd=imag(v);
c=qellipsoid.internal.qmul([even(1);-even(2:4)],odd);d=c(2:4);
if norm(d)==0,u=[1;0;0];else,u=d/norm(d);end
end

function S=localIsotropy(M,o)
S=struct('detected',false,'diagonal',false,'V',[],'error',Inf);
if ~M.hasFactor||M.m>M.n,return;end
T=M.B*M.B.';N=M.n+1;V=zeros(N);
% Squaring extreme factor scales can underflow to an artificial zero shape
% or overflow. In that case retain the factor-based generic path instead of
% treating a vanished numerical covariance as an exact isotropic model.
if any(~isfinite(T(:)))||any((diag(T)==0)&any(M.B~=0,2)),return;end
for j=1:N,for k=1:N,V(j,k)=trace(T(4*(j-1)+(1:4),4*(k-1)+(1:4)))/4;end,end
R=T-kron(V,eye(4));err=norm(R,2);scale=max(norm(T,2),realmin);
if ~isfinite(err)||~isfinite(scale)||any(~isfinite(V(:))),return;end
S.detected=err<=min(o.Tolerance,1e-10)*scale;S.error=err;S.V=V;
% The diagonal shortcut is taken only for an exactly diagonal covariance.
S.diagonal=S.detected&&err==0&&all(all(V==diag(diag(V))));
end

function [done,I]=localFirstOrder(M,o)
done=false;I=struct();if M.n~=1,return;end
C0=M.C(:,1);C1=M.C(:,2);B0=M.B(1:4,:);B1=M.B(5:8,:);
if ~any(B1(:)),a=C1.'*B0;terms=bsxfun(@times,C1,B0);caseName='fixed leading coefficient';
elseif ~any(B0(:)),a=C0.'*B1;terms=bsxfun(@times,C0,B1);caseName='fixed constant coefficient';
else,return;end
h=C1.'*C0;if ~(isfinite(h)&&h>0),return;end
if norm(a)==0
    if all(terms(:)==0)
        done=true;I=struct('lower',Inf,'upper',Inf,'estimate',Inf,'status','unbounded',...
            'message','First-order coefficient inner product stays strictly positive by structurally zero uncertainty contributions.',...
            'limitingEvent','none','method',['first-order closed form, ' caseName],...
            'lowerSource','structurally invariant positive coefficient inner product','upperSource','not applicable',...
            'termination','closedForm','searchIsExhaustive',true);
    end
    return
end
xi=-(h/(a*a.'))*a.';
if any(~isfinite(xi)),return;end
C=M.C+reshape(M.B*xi,4,2);rho=norm(xi);
if norm(C(:,2))<=o.Tolerance*max(norm(C1),realmin)
    phi=pi;u=[1;0;0];
else
    q1=C(:,2);qinv=[q1(1);-q1(2:4)]/(q1.'*q1);
    lambda=-qellipsoid.internal.qmul(qinv,C(:,1));w=norm(lambda(2:4));
    if w==0,u=[1;0;0];else,u=lambda(2:4)/w;end
    phi=2*atan(w);
end
P=localPoint(M,phi,u,o.Tolerance);
if ~P.valid,return;end
% The supporting halfspace has exact minimum norm in the first-order model;
% the displayed floating numbers retain the normal numerical assurance.
I=localCopyPoint(struct(),P,M,o.Tolerance);
if ~I.witness.valid,return;end
done=true;I.lower=rho;I.upper=max(rho,I.witness.cost);I.estimate=rho;I.status='closedForm';
I.method=['first-order closed form, ' caseName];
I.message='The first-order Hurwitz condition is a positive affine coefficient inner product; its first zero (including leading cancellation) gives this closed-form numerical radius.';
I.lowerSource='minimum distance to the first-order Hurwitz halfspace boundary';
I.termination='closedForm';I.searchIsExhaustive=true;I.evaluations=1;
end

function I=localCopyPoint(I,P,M,tol)
I.limitingEvent=P.event;I.direction=P.direction;I.residual=P.residual;
if P.phi==pi,I.frequency=Inf;else,I.frequency=tan(P.phi/2);end
I.rangeResidual=P.rangeResidual;I.rank=P.rank;I.rankUncertain=P.rankUncertain;
I.upperSource='reachable minimum-norm contact with floating-point residual checks';
W=struct('scope',M.scope,'whitenedParameters',[],'originalParameters',[],...
    'coefficientComponents',[],'polynomial',[],'frequency',I.frequency,'direction',P.direction,...
    'normalizedEvaluationResidual',P.residual,'rangeResidual',P.rangeResidual,...
    'cost',P.cost,'whitenedCost',P.cost,'originalBudgetCost',NaN,...
    'parameterConsistencyResidual',NaN,'coefficientResidual',NaN,...
    'isCertificate',false,'valid',P.valid,'event',P.event);
if M.hasFactor
    W.whitenedParameters=P.xi;delta=M.B*P.xi;
    if ~isempty(M.F)&&isfield(M.F,'parameterMap')&&~isempty(M.F.parameterMap)
        W.originalParameters=M.F.parameterMap*P.xi;
        originalDelta=M.F.generator*W.originalParameters;
        originalDelta=originalDelta(1:4*(M.n+1));
        W.parameterConsistencyResidual=norm(originalDelta-delta);
        W.originalBudgetCost=norm(M.F.parameterMetricFactor*W.originalParameters);
        consistencyScale=max([norm(originalDelta),norm(delta),realmin]);
        W.valid=W.valid&&all(isfinite(originalDelta))&&all(isfinite(W.originalParameters))&&...
            isfinite(W.originalBudgetCost)&&W.parameterConsistencyResidual<=100*tol*consistencyScale;
        W.cost=max(P.cost,W.originalBudgetCost);delta=originalDelta;
        if isfield(M.F,'parameterMeaning'),W.parameterMeaning=M.F.parameterMeaning;end
    else,W.parameterMeaning='synthetic coefficients of a chosen shape factor';end
    C=M.C+reshape(delta,4,M.n+1);W.coefficientComponents=C;W.polynomial=localParts(C);
    yc=localEvaluation(C,P.phi,P.direction);W.coefficientResidual=norm(yc);
    residualScale=max(norm(P.normalizedCenter),realmin);
    W.relativeCoefficientResidual=W.coefficientResidual/residualScale;
    W.valid=W.valid&&all(isfinite(C(:)))&&isfinite(W.coefficientResidual)&&...
        W.coefficientResidual<=20*tol*residualScale;
    W.normalizedEvaluationResidual=W.coefficientResidual;I.residual=W.coefficientResidual;
else
    W.parameterMeaning='no coefficient lift or original parameter witness available';
    W.boundaryDisplacement=-P.normalizedCenter;
end
if isfinite(I.frequency),W.boundaryComponents=[0;I.frequency*P.direction];else,W.boundaryComponents=[];end
I.witness=W;
end

function y=localEvaluation(C,phi,u)
n=size(C,2)-1;
if phi==0,a=1;b=0;elseif phi==pi,a=0;b=1;else,a=cos(phi/2);b=sin(phi/2);end
y=zeros(4,1);q=[1;0;0;0];U=[0;u(:)];
for k=0:n
    y=y+a^(n-k)*b^k*qellipsoid.internal.qmul(C(:,k+1),q);
    q=qellipsoid.internal.qmul(q,U);
end
end

function I=localUnbounded(I,message)
I.lower=Inf;I.upper=Inf;I.estimate=Inf;I.status='unbounded';I.message=message;
I.limitingEvent='none';I.method='structural or sufficient unboundedness';I.termination='closedForm';
I.lowerSource='stable singleton / structural sufficient argument';I.upperSource='not applicable';I.searchIsExhaustive=true;
end
function I=localMerge(I,J)
f=fieldnames(J);for k=1:numel(f),I.(f{k})=J.(f{k});end
end
function U=localDirections(count)
U=[eye(3) -eye(3)];
if count>6
    m=count-6;k=(0:m-1);z=1-2*(k+.5)/m;az=pi*(3-sqrt(5))*k;
    U=[U [sqrt(1-z.^2).*cos(az);sqrt(1-z.^2).*sin(az);z]];
end
end
function P=localParts(C)
P=struct('a',C(1,:),'b',C(2,:),'c',C(3,:),'d',C(4,:));
end
function x=ternary(test,a,b)
if test,x=a;else,x=b;end
end
