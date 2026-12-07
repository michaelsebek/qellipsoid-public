function K = shapeAtPhi(S,phi,u)
% SHAPEATPHI Fast normalized degree-m field for a PREVALIDATED shape S.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      K = qellipsoid.internal.shapeAtPhi(S,phi,u)
%
%    Inputs and options
%    S is a prevalidated reconstructed field; phi lies in [0,pi]
%    and u is a real unit 3-vector. phi=2*atan(omega) compactifies frequency.
%    This fast helper deliberately does not validate those contracts.
%
%    Outputs
%    K is the real symmetric 4-by-4 degree-S.degree normalized
%    unit-budget shape, including phi=pi. Positive and negative frequency
%    nodes use opposite polarizations; no PSD clipping is performed.
%
%    Developer example
%      X = qellipsoid.example('feedback');
%     S = qellipsoid.recover(X.design,X.observations);
%     K = qellipsoid.internal.shapeAtPhi(S,pi,[1;0;0]);
%
%    See also qellipsoid.shape, qellipsoid.internal.dirichletWeights.
m=S.degree;
if m==0
    K=qellipsoid.internal.shapeFromCoordinates(S.zeroCoordinates);return
end
w=qellipsoid.internal.dirichletWeights(m,phi);
X=w(m+1)*S.zeroCoordinates;
for j=1:m
    P=S.shellCoefficients(:,j);
    X=X+w(m+1+j)*qellipsoid.internal.angularValue(P,u) ...
       +w(m+1-j)*qellipsoid.internal.angularValue(P,-u);
end
K=qellipsoid.internal.shapeFromCoordinates(X);
end
