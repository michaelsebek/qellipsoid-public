function [E,Info] = valueellipsoid(F,omega,u,varargin)
% VALUEELLIPSOID Right-evaluation geometry in a specified polarization.
%
%    Syntax
%      [E,Info] = qellipsoid.valueellipsoid(F,omega,u,Name,Value,...)
%
%    Inputs and options
%    F is a complete family from qellipsoid.family. omega is finite, real and
%    nonnegative. u is a real unit 3-vector or a pure unit 4-vector. Options:
%    Normalized=false;
%    NormalizationDegree=max(F.degree,F.uncertaintyDegree,0); Tolerance=1e-10
%    for rank diagnostics.
%
%    Description
%   [E,I]=qellipsoid.valueellipsoid(F,OMEGA,U) returns the centre and full
%   four-dimensional ellipsoid at lambda=OMEGA*U. OMEGA is a finite
%   nonnegative scalar; U is a real unit three-vector or pure real four-
%   vector in the Hamilton basis. Its sign is preserved.
%
%   E.centerComponents is vec(P0_r(lambda)); E.factor=E_lambda*B;
%   E.unitShape=E.factor*E.factor' is for UNIT parameter budget;
%   E.shape=F.radius^2*E.unitShape is the operating ellipsoid's shape.
%   Neither shape is a norm-polynomial value or a covariance assumption.
%
%   'Normalized',true applies a common factor
%   (1+OMEGA^2)^(-NormalizationDegree/2) to centre and generator; default
%   NormalizationDegree=max(F.degree,F.uncertaintyDegree,0). Use this at
%   large frequency. Extra zero Grade padding does not change it. The matrix
%   shape then has the square of this factor. NormalizationDegree must
%   cover the active nominal and uncertain powers, not merely one of them.
%
%   E is an ordinary struct of real arrays. Singular ellipsoids are kept
%   singular. This call performs no robust-stability decision.
%
%    Outputs
%    E.centerComponents is a real 4-by-1 column; E.factor is the 4-by-d unit-budget
%    image factor; E.unitShape and E.shape are unit-budget and operating
%    4-by-4 shapes. Info reports singularValues, rank, rankTolerance,
%    normalization and numerical assurance. A shape is geometric and implies
%    no probability model.
%
%    Examples
%      F = qellipsoid.family([1 2 1],{[1i 1],1});
%      [E,Info] = qellipsoid.valueellipsoid(F,1,[1;0;0]);
%      E.unitShape
%
%    See also qellipsoid.contact, qellipsoid.observe, qellipsoid.shape.
F=qellipsoid.internal.validateFamily(F);
o=qellipsoid.internal.options(struct('Normalized',false,'NormalizationDegree',max([F.degree,F.uncertaintyDegree,0]),'Tolerance',1e-10),varargin{:});
[c,A,u]=qellipsoid.internal.boundaryEvaluation(F,omega,u,o.Normalized,o.NormalizationDegree);
if ~isnumeric(o.Tolerance)||~isreal(o.Tolerance)||~isscalar(o.Tolerance)||~isfinite(o.Tolerance)||o.Tolerance<=0||o.Tolerance>=1
    error('qellipsoid:InvalidTolerance','Tolerance must lie strictly between zero and one.');
end
K=A*A.';operating=(F.radius*A)*(F.radius*A).';
if any(~isfinite(K(:)))||any(~isfinite(operating(:)))
    error('qellipsoid:ValueOverflow','The value shape overflows. Normalize or rescale the model/budget.');
end
s=svd(A);if isempty(s)||s(1)==0,rk=0;cut=0;else,cut=max(o.Tolerance*s(1),max(size(A))*eps(s(1)));rk=sum(s>cut);end
E=struct('schema','qellipsoid.value.1','centerComponents',c,'unitShape',K,'shape',operating, ...
    'factor',A,'frequency',double(omega),'direction',u,'radius',F.radius, ...
    'normalized',logical(o.Normalized),'normalizationDegree',double(o.NormalizationDegree), ...
    'componentOrder','real,i,j,k','evaluation','right');
Info=struct('rank',rk,'rankTolerance',cut,'singularValues',s,'isCertificate',false, ...
    'assurance','floating-point linear image','normalizationDegree',E.normalizationDegree, ...
    'normalized',E.normalized,'unitBudget',1,'operatingBudget',F.radius);
end
