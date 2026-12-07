function [xi,I] = minnorm(A,b,tol)
% MINNORM Minimum norm solution with an explicit range test.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      [xi,Info] = qellipsoid.internal.minnorm(A,b)
%     [xi,Info] = qellipsoid.internal.minnorm(A,b,tol)
%
%    Inputs and options
%    A is finite real k-by-d data; b is a finite real k-vector.
%    tol defaults to 1e-10 and must lie strictly between zero and one.
%
%    Outputs
%    xi is the minimum-norm candidate accepted by explicit range and
%    residual checks, or [] when unreachable/unresolved. Info.cost is norm(xi)
%    or Inf. Info.reachable, rank, rankTolerance, rankUncertain and residuals
%    describe floating-point decisions. Positive discarded singular values
%    are reported; a finite pseudoinverse result alone is not reachability.
%
%    Developer example
%      [xi,Info] = qellipsoid.internal.minnorm([1;0],[2;0]);
%     assert(Info.reachable && abs(xi-2)<1e-12);
%
%    See also qellipsoid.contact.
if nargin<3,tol=1e-10;end
if ~isnumeric(tol)||~isreal(tol)||~isscalar(tol)||~isfinite(tol)||tol<=0||tol>=1
    error('qellipsoid:InvalidTolerance','Tolerance must lie strictly between zero and one.');
end
if ~isnumeric(A)||~isreal(A)||ndims(A)>2||~isnumeric(b)||~isreal(b)||~isvector(b)||numel(b)~=size(A,1)||any(~isfinite(A(:)))||any(~isfinite(b(:)))
    error('qellipsoid:InvalidLinearSystem','A and b must be finite real data with matching row counts.');
end
A=double(A);b=double(b(:));d=size(A,2);bn=norm(b);
if ~isfinite(bn)
    error('qellipsoid:LinearSystemOverflow','The right-side norm is outside floating-point range. Rescale or normalize the model.');
end
I=struct('reachable',false,'rank',0,'rankTolerance',0,'rankUncertain',false, ...
    'singularValues',[],'rangeResidual',bn,'residual',bn,'relativeResidual',double(bn>0), ...
    'cost',Inf,'squaredCost',Inf,'status','unreachable','isCertificate',false, ...
    'assurance','floating-point range and residual checks');
xi=[];
if isempty(A)||~any(A(:))
    if bn==0
        xi=zeros(d,1);I.reachable=true;I.cost=0;I.squaredCost=0;I.status='reachable';I.relativeResidual=0;
    end
    return
end
[U,S,V]=svd(A,'econ');s=diag(S);s=s(1:min(size(A)));I.singularValues=s;
if any(~isfinite(s))
    error('qellipsoid:LinearSystemOverflow','The linear-map singular values are outside floating-point range. Rescale or normalize the model.');
end
if isempty(s),return;end
cut=max(tol*s(1),max(size(A))*eps(s(1)));keep=s>cut;
r=sum(keep);I.rank=r;I.rankTolerance=cut;
% Positive discarded values may be roundoff or actual weak directions.
I.rankUncertain=any(s>0 & ~keep);
if r==0
    candidate=zeros(d,1);projection=zeros(size(b));
else
    Ur=U(:,1:r);Vr=V(:,1:r);
    candidate=Vr*((Ur.'*b)./s(1:r));projection=Ur*(Ur.'*b);
end
I.rangeResidual=norm(b-projection);
I.residual=norm(A*candidate-b);
scale=bn;if bn>0,I.relativeResidual=I.residual/bn;else,I.relativeResidual=0;end
feasible=(I.rangeResidual<=tol*scale)&&(I.residual<=10*tol*scale)&&all(isfinite(candidate));
if bn==0,feasible=true;candidate=zeros(d,1);end
if feasible
    xi=candidate;I.reachable=true;I.cost=norm(xi);I.squaredCost=I.cost^2;I.status='reachable';
elseif I.rankUncertain
    I.status='rankUncertain';
end
if I.rankUncertain && feasible,I.status='reachableWithRankTruncation';end
end
