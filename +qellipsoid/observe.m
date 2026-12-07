function [K,D] = observe(F,D)
% OBSERVE Complete unit-budget value shapes at a canonical finite design.
%
%    Syntax
%      [K,D] = qellipsoid.observe(F)
%      [K,D] = qellipsoid.observe(F,D)
%
%    Inputs and options
%    F is a coefficient family. D is an optional canonical design whose degree
%    covers F.uncertaintyDegree; absent or empty D selects the smallest
%    suitable design. There are no name/value options.
%
%    Description
%   [K,D] = qellipsoid.observe(F) uses design(F.uncertaintyDegree).
%   [K,D] = qellipsoid.observe(F,D) uses the supplied canonical design.
%   K is 4-by-4-by-D.siteCount and is NOT frequency-normalized. F.radius
%   does not multiply K: observations describe the unit-budget shape.
%   D.degree must be at least the highest uncertain coefficient degree.
%
%    Outputs
%    K is 4-by-4-by-D.siteCount and stores complete UNNORMALIZED unit-budget
%    shapes. F.radius does not scale K. D is the actual canonical design used.
%
%    Examples
%      X = qellipsoid.example('feedback');
%      [K,D] = qellipsoid.observe(X.family);
%      [S,Info] = qellipsoid.recover(D,K);
%
%    See also qellipsoid.design, qellipsoid.recover, qellipsoid.valueellipsoid.
F=qellipsoid.internal.validateFamily(F);
if nargin<2 || isempty(D),D=qellipsoid.design(F.uncertaintyDegree);end
D=qellipsoid.internal.validateDesign(D);
if D.degree<F.uncertaintyDegree
    error('qellipsoid:observe:Degree', ...
        'The observation degree must cover every uncertain coefficient.');
end
K=zeros(4,4,D.siteCount);
for j=1:D.siteCount
    E=qellipsoid.valueellipsoid(F,D.frequency(j),D.direction(:,j));
    K(:,:,j)=E.unitShape;
end
end
