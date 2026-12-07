function [c,A,u] = boundaryEvaluation(F,omega,u,normalized,normDegree)
% BOUNDARYEVALUATION Right value and linear perturbation map at omega*u.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      [c,A,u] = qellipsoid.internal.boundaryEvaluation(F,omega,u)
%     [c,A,u] = qellipsoid.internal.boundaryEvaluation(F,omega,u,normalized,n)
%
%    Inputs and options
%    F is an already validated complete family; omega is a finite
%    nonnegative scalar. u is a pure unit 3- or 4-component direction.
%    normalized defaults to false. n defaults to the maximum active nominal
%    and uncertainty degree, or zero. n must cover all active powers.
%
%    Outputs
%    c is the 4-by-1 right value of the nominal polynomial; A is
%    the 4-by-d map from whitened parameters to value perturbations. u is the
%    validated real 3-vector. Normalization multiplies both c and A by
%    (1+omega^2)^(-n/2), using bounded monomial factors to avoid large powers.
%
%    Developer example
%      F = qellipsoid.family([1 1],{1});
%     [c,A,u] = qellipsoid.internal.boundaryEvaluation(F,0,[1;0;0]);
%     assert(isequal(c,[1;0;0;0]) && isequal(A,[1;0;0;0]));
%
%    See also qellipsoid.valueellipsoid, qellipsoid.contact.
if nargin<4,normalized=false;end
if nargin<5||isempty(normDegree),normDegree=max([F.degree,F.uncertaintyDegree,0]);end
if ~isnumeric(omega)||~isreal(omega)||~isscalar(omega)||~isfinite(omega)||omega<0
    error('qellipsoid:InvalidFrequency','A finite nonnegative frequency is required.');
end
u=qellipsoid.internal.direction(u);
if ~(isnumeric(normalized)||islogical(normalized))||~isscalar(normalized)||~isreal(normalized)||~any(normalized==[0 1])
    error('qellipsoid:InvalidOptionValue','Normalized must be true or false.');
end
active=max([F.degree,F.uncertaintyDegree,0]);
if ~isnumeric(normDegree)||~isreal(normDegree)||~isscalar(normDegree)||~isfinite(normDegree)||normDegree<active||normDegree~=fix(normDegree)
    error('qellipsoid:InvalidNormalization','NormalizationDegree must be an integer covering all active nominal and uncertain powers.');
end
c=zeros(4,1);A=zeros(4,size(F.factor,2));
Ru=qellipsoid.internal.rightMatrix([0;u]);
if normalized,scale=hypot(1,omega);alpha=1/scale;beta=omega/scale;end
anyWeight=false;
for k=0:active
    switch mod(k,4)
        case 0,R=eye(4);
        case 1,R=Ru;
        case 2,R=-eye(4);
        case 3,R=-Ru;
    end
    if normalized,w=alpha^(normDegree-k)*beta^k;else,w=omega^k;end
    if ~isfinite(w),error('qellipsoid:ValueOverflow','Unnormalized powers overflow; use Normalized=true.');end
    anyWeight=anyWeight||(w~=0);
    rows=4*k+(1:4);c=c+w*(R*F.center(:,k+1));A=A+w*(R*F.factor(rows,:));
end
if normalized&&~anyWeight,error('qellipsoid:ValueUnderflow','All normalized monomials underflow. Reduce NormalizationDegree to the active degree.');end
if any(~isfinite(c(:)))||any(~isfinite(A(:)))
    error('qellipsoid:ValueOverflow','Boundary values overflow. Normalize or rescale the model.');
end
end
