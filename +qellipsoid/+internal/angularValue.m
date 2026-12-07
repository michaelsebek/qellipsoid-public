function X = angularValue(P,u)
% ANGULARVALUE Evaluate prevalidated shell coefficients in one polarization.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      X = qellipsoid.internal.angularValue(P,u)
%
%    Inputs and options
%    P is a prevalidated 34-by-1 shell coefficient column; u is a
%    real unit 3-vector. This fast helper does not validate those contracts.
%
%    Outputs
%    X is a 10-by-1 symmetric-shape coordinate column at u. The
%    scalar-affine and tangent/radial shell components are evaluated directly.
%
%    Developer example
%      X = qellipsoid.internal.angularValue(zeros(34,1),[1;0;0]);
%     assert(isequal(X,zeros(10,1)));
%
%    See also qellipsoid.shape, qellipsoid.internal.angularRecover.
X=zeros(10,1); X(1)=P(1)+P(2:4).'*u;
Pu=eye(3)-u*u.';
for a=1:3
    ix=5+10*(a-1):14+10*(a-1); v=P(ix);
    X(2+3*(a-1):4+3*(a-1))= ...
        Pu*v(1:3)+cross(u,v(4:6))+(v(7)+v(8:10).'*u)*u;
end
end
