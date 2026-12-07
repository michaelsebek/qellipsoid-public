function D = design(m)
% DESIGN Canonical finite observation design for quaternion value ellipsoids.
%
%    Syntax
%      D = qellipsoid.design(m)
%
%    Inputs and options
%    m is the highest uncertain coefficient degree: an integer from 0 through
%    64. There are no name/value options. The design is canonical; arbitrary
%    measurement locations are not accepted by recovery.
%
%    Description
%   D = qellipsoid.design(M) returns the zero-frequency site followed by
%   four tetrahedral polarizations at each positive frequency
%       omega_j = tan(pi*j/(2*M+1)), j=1,...,M.
%   M is the highest uncertain coefficient degree, not the nominal degree.
%   M=0 uses one observation. This implementation accepts 0 <= M <= 64.
%
%   D.frequency is 1-by-(4*M+1); D.direction is 3-by-(4*M+1). The four
%   columns at every positive frequency have signs +++, +--, -+-, --+,
%   divided by sqrt(3). At zero the direction is immaterial and is e1.
%   One observation is a complete symmetric 4-by-4 unit-budget shape in
%   the SAME Hamilton output basis. Semiaxis lengths alone do not suffice.
%   Frequencies and directions are ordinary double approximations of the
%   canonical algebraic design; no exact-arithmetic certificate is claimed.
%
%
%    Outputs
%    D contains degree, siteCount=4*m+1, frequency, direction and canonical
%    design metadata. For m=0 it contains one zero-frequency site. Each site
%    requests a full 4-by-4 symmetric shape in the same output basis.
%
%    Examples
%      D = qellipsoid.design(1);
%      D.frequency
%      D.direction
%
%    See also qellipsoid.observe, qellipsoid.recover, qellipsoid.shape.
if ~(isnumeric(m) && isreal(m) && isscalar(m) && isfinite(m) && ...
        m == fix(m) && m >= 0 && m <= 64)
    error('qellipsoid:design:Degree','Degree must be an integer from 0 to 64.');
end
m = double(m);
U = [1 1 -1 -1; 1 -1 1 -1; 1 -1 -1 1]/sqrt(3);
positive = tan(pi*(1:m)/(2*m+1));
frequency = zeros(1,4*m+1);
direction = zeros(3,4*m+1); direction(:,1) = [1;0;0];
for j=1:m
    ix = 2+4*(j-1):1+4*j;
    frequency(ix) = positive(j);
    direction(:,ix) = U;
end
D = struct('schema','qellipsoid.design.1','degree',m, ...
    'frequency',frequency,'direction',direction, ...
    'positiveFrequencies',positive,'tetrahedron',U, ...
    'normalizationDegree',m,'siteCount',4*m+1, ...
    'outputBasis','Hamilton [1 i j k]','unitBudget',1, ...
    'siteOrder','zero; then +++, +--, -+-, --+ at each positive frequency', ...
    'isExactArithmetic',false);
end
