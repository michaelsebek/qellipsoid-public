function C = shapeConsistency(D,X,P,tol)
% SHAPECONSISTENCY Six angular conditions per shell and nine at infinity.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      C = qellipsoid.internal.shapeConsistency(D,X,P,tol)
%
%    Inputs and options
%    D is the canonical design of degree m. X is 10-by-D.siteCount
%    normalized shape coordinates; P is 34-by-m fitted shell coefficients.
%    The caller validates these arrays and a positive tolerance tol.
%
%    Outputs
%    C retains six angular residuals per positive-frequency shell
%    and nine leading-endpoint conditions for m>=1, their norms, threshold
%    and pass flag. Expected rank is 34*m+1. For m=0, rank is 10 and there
%    are no independent conditions. These linear checks do not prove a
%    physical PSD coefficient lift.
%
%    Developer example
%      D = qellipsoid.design(0);
%     C = qellipsoid.internal.shapeConsistency(D,zeros(10,1),zeros(34,0),1e-10);
%     assert(C.pass && C.expectedRank==10);
%
%    See also qellipsoid.recover, qellipsoid.internal.angularRecover.
m=D.degree;
if m==0
    C=struct('angularResidual',zeros(6,0),'leadingResidual',zeros(0,1), ...
        'angularNorm',0,'leadingNorm',0,'expectedRank',10, ...
        'independentChecks',0,'coefficientNullity',0,'pass',true, ...
        'threshold',tol*max(1,2*norm(X(:))));return
end
U=D.tetrahedron;
% Orthonormal coordinates in the four tangent planes.
O=zeros(12,8);A=zeros(12,6);
for j=1:4
    u=U(:,j);[~,ix]=min(abs(u));a=zeros(3,1);a(ix)=1;
    v=cross(u,a);v=v/norm(v);w=cross(u,v);
    rows=3*(j-1)+(1:3);O(rows,2*(j-1)+(1:2))=[v w];
    Cx=[0 -u(3) u(2);u(3) 0 -u(1);-u(2) u(1) 0];
    A(rows,:)=[eye(3)-u*u.' Cx];
end
% Full U has exactly two columns orthogonal to the six tangent fit columns.
[L,~,~]=svd(O.'*A);N=L(:,7:8).';
res=zeros(6,m);
for j=1:m
    shell=X(:,2+4*(j-1):1+4*j);
    for a=1:3
        v=shell(2+3*(a-1):4+3*(a-1),:);
        res(2*(a-1)+(1:2),j)=2*N*(O.'*v(:));
    end
end
weights=qellipsoid.internal.dirichletWeights(m,pi);
lead=zeros(3,3);
for a=1:3
    v0=X(2+3*(a-1):4+3*(a-1),1);
    p=weights(m+1)*v0;h=p;
    for j=1:m
        ix=5+10*(a-1):14+10*(a-1);z=P(ix,j);
        w=weights(m+1-j)+weights(m+1+j);
        p=p+w*z(1:3);h=h+w*z(8:10);
    end
    if mod(m,2)==0,lead(:,a)=h-p;else,lead(:,a)=h+p;end
end
% lead already includes the factor 2 of the Hamilton Frobenius coordinates.
scale=max(1,2*norm(X(:)));
Bm=1+2*sum(1./(2*(1:m)-1));threshold=tol*scale*Bm;
C=struct('angularResidual',res,'leadingResidual',lead(:), ...
    'angularNorm',norm(res(:)),'leadingNorm',norm(lead(:)), ...
    'expectedRank',34*m+1,'independentChecks',6*m+9, ...
    'coefficientNullity',8*(m-1)^2+1,'pass', ...
    norm(res(:))<=threshold && norm(lead(:))<=threshold,'threshold',threshold);
end
