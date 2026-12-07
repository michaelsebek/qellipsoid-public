function [bounds,Info] = articlecertificate(name,varargin)
% ARTICLECERTIFICATE Replay analytic certificates for two explicit templates.
%
%    Syntax
%      [bounds,Info] = qellipsoid.articlecertificate('feedback')
%      [bounds,Info] = qellipsoid.articlecertificate('unitball')
%      [bounds,Info] = qellipsoid.articlecertificate(name,F)
%
%    Inputs and options
%    name is 'feedback' or 'unitball'. F is an optional complete family to
%    compare with the exact canonical template's stored center and computed
%    covariance. There are no name/value options or generic symbolic solver.
%
%    Description
%   [BOUNDS,I]=qellipsoid.articlecertificate('feedback') returns a rational
%   enclosure for the four-channel feedback example of qB04 TAC v4.
%   [BOUNDS,I]=qellipsoid.articlecertificate('unitball') handles the full
%   coefficient unit ball about s^2+s+1. These are explicit analytic models,
%   NOT a general ellipsoid optimizer or a symbolic quantifier-eliminator.
%
%   [BOUNDS,I]=qellipsoid.articlecertificate(NAME,F) additionally verifies
%   that a supplied qellipsoid.family has EXACTLY the template centre and
%   coefficient shape as stored real binary data. No tolerance-based model
%   matching is promoted to a certificate. A different factor is acceptable
%   only if its computed covariance is bit-for-bit the template covariance;
%   coefficient shape equality is checked numerically and is identified as
%   such in I.modelMatchAssurance. For a strict standalone exact statement,
%   use the returned canonical I.family rather than an alternative factor.
%
%   I.isCertificate concerns the canonical template theorem and INTEGER
%   rational enclosure checks. I.numericWitness is a separate floating-point
%   evaluation, NOT an exact algebraic witness. No Symbolic Math Toolbox or
%   qstab dependency is needed for these pre-specified analytic templates.
%
%   feedback: omega*=2^(1/3)-1, r*^2=8-6*2^(1/3).
%   unitball: r*^2=1/3. Bounds are returned as doubles for convenience;
%   I.rationalBounds retains their exact integer numerators/denominators.
%
%    Outputs
%    bounds is a double display of exact rational enclosure endpoints;
%    Info.rationalBounds retains integer numerators/denominators. Info.family
%    is the canonical model. Info.isCertificate applies to that analytic
%    template and exact integer checks. Info.numericWitness and optional
%    alternative-factor matching remain floating-point.
%
%    Examples
%      [bounds,Info] = qellipsoid.articlecertificate('feedback');
%      Info.rationalBounds
%      % Exact formula: r^2 = 8 - 6*2^(1/3).
%
%    See also qellipsoid.example, qellipsoid.stabilityradius.
if nargin==0,name='feedback';end
if ~(ischar(name)||(isstring(name)&&isscalar(name)))
    error('qellipsoid:articlecertificate:Name','Supply feedback or unitball.');end
name=lower(char(name));
if numel(varargin)>1,error('qellipsoid:articlecertificate:Arguments','Supply a template name and at most one optional family.');end
switch name
    case 'feedback'
        Ri=qellipsoid.internal.rightMatrix([0;1;0;0]);
        H=[Ri eye(4);eye(4) zeros(4);zeros(4,8)];
        G=cell(1,8);
        for j=1:8,G{j}=parts(reshape(H(:,j),4,3));end
        F=qellipsoid.family([1 2 1],G,'Weight',diag([1 1 4 4 1 1 4 4]),'Radius',17/25);
        % All uint64 products below are <2^64; no saturating arithmetic.
        den=uint64(1000000);cl=uint64(1259921);cu=uint64(1259922);
        target=uint64(2)*den*den*den;
        cubeOK=(cl*cl*cl<target)&&(target<cu*cu*cu);
        rd=uint64(100000);rl=uint64(66367);ru=uint64(66369);
        lowerOK=rl*rl*den < (uint64(8)*den-uint64(6)*cu)*rd*rd;
        upperOK=ru*ru*den > (uint64(8)*den-uint64(6)*cl)*rd*rd;
        exactChecks=struct('cubeRootBracket',cubeOK,'radiusLower',lowerOK,'radiusUpper',upperOK);
        bounds=double([rl ru])/double(rd);
        c=2^(1/3);omega=c-1;radiusSquared=8-6*c;
        proof={...
            'S=diag(1,1,1/4,1/4) is positive definite and S<=I.',...
            'K=R_(omega*u+i)*S*R_(omega*u+i)^T+S <= [1+(1+omega)^2]*I.',...
            'The nominal squared residual is |(1+omega*u)^2|^2=(1+omega^2)^2 for every pure unit u.',...
            'u=i attains the lower cost J(omega)=(1+omega^2)^2/[1+(1+omega)^2] at every omega>=0.',...
            'J''(omega)=2*(1+omega^2)*[(1+omega)^3-2]/[1+(1+omega)^2]^2.',...
            'The derivative changes sign once at omega=2^(1/3)-1; the leading coefficient is fixed.',...
            'Substitution gives r^2=8-6*2^(1/3); all rational enclosure comparisons use nonsaturating uint64 arithmetic.'};
        formula='sqrt(8-6*2^(1/3))';wf='2^(1/3)-1';
        u=[1;0;0];
        rational=struct('lowerNumerator',double(rl),'upperNumerator',double(ru),'denominator',double(rd),...
            'cubeRootLowerNumerator',double(cl),'cubeRootUpperNumerator',double(cu),'cubeRootDenominator',double(den));
    case 'unitball'
        F=qellipsoid.family([1 1 1],'Factor',eye(12),'Radius',0.5);
        rd=uint64(100000);rl=uint64(57735);ru=uint64(57736);
        lowerOK=uint64(3)*rl*rl<rd*rd;upperOK=uint64(3)*ru*ru>rd*rd;
        exactChecks=struct('radiusLower',lowerOK,'radiusUpper',upperOK);
        bounds=double([rl ru])/double(rd);omega=1;radiusSquared=1/3;u=[1;0;0];
        proof={...
            'Sigma=I12, hence K(omega,u)=(1+omega^2+omega^4)*I4.',...
            'For p=s^2+s+1, the minimum squared residual is 1-omega^2+omega^4 in every direction.',...
            'With x=omega^2, (1-x+x^2)/(1+x+x^2)-1/3=2*(x-1)^2/[3*(1+x+x^2)]>=0.',...
            'Equality occurs at omega=1; leading cancellation has cost1, so r^2=1/3.',...
            'The rational square-root enclosure is checked by exact uint64 integer comparisons.'};
        formula='1/sqrt(3)';wf='1';
        rational=struct('lowerNumerator',double(rl),'upperNumerator',double(ru),'denominator',double(rd));
    otherwise
        error('qellipsoid:articlecertificate:Name','Use feedback or unitball.');
end
names=fieldnames(exactChecks);passed=true;
for j=1:numel(names),passed=passed&&exactChecks.(names{j});end
if ~passed,error('qellipsoid:articlecertificate:IntegerCheck','An exact integer enclosure check failed.');end
match='canonical rational coefficient/generator data';matched=[];
if ~isempty(varargin)
    supplied=qellipsoid.internal.validateFamily(varargin{1});
    C=supplied.center;B=supplied.factor;
    if size(C,2)<3||~isequal(C(:,1:3),F.center)||any(any(C(:,4:end)~=0))||...
            size(B,1)<12||any(any(B(13:end,:)~=0))||...
            ~isequal(B(1:12,:)*B(1:12,:).',F.factor*F.factor.')
        error('qellipsoid:articlecertificate:ModelMismatch','The supplied centre and coefficient shape do not exactly match the named template data.');
    end
    matched=true;match='bit-for-bit floating-point covariance match; theorem certificate refers to canonical returned family';
end
[rho,W]=qellipsoid.contact(F,omega,u);
Info=struct('schema','qellipsoid.article-certificate.1','name',name,'status','verified',...
    'isCertificate',true,'certificateScope','canonical analytic template and exact rational enclosure',...
    'assurance','analytic proof plus exact bounded-integer rational comparisons',...
    'family',F,'bounds',bounds,'rationalBounds',rational,'exactChecks',exactChecks,...
    'radiusFormula',formula,'radiusSquaredApproximation',radiusSquared,'frequencyFormula',wf,...
    'frequencyApproximation',omega,'radiusApproximation',sqrt(radiusSquared),...
    'proof',{proof},'numericWitness',W,'numericWitnessCost',rho,...
    'numericWitnessIsCertificate',false,'suppliedModelMatched',matched,'modelMatchAssurance',match,...
    'source','qB04 TAC v4: contact/isotropic criteria and four-channel feedback example');
end
function P=parts(C)
P=struct('a',C(1,:),'b',C(2,:),'c',C(3,:),'d',C(4,:));
end
