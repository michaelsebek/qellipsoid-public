function [R,Info] = noisebounds(S,rhoBounds,kappa)
% NOISEBOUNDS Conditional radius bounds from a uniform shape-error bound.
%
%    Syntax
%      [R,Info] = qellipsoid.noisebounds(S,rhoBounds,kappa)
%
%    Inputs and options
%    S is a recovered field with a specified normalized observation
%    NoiseBound. rhoBounds is [lower upper] of GLOBAL absolute radii (or a
%    structure with lower and upper). kappa is an externally justified uniform
%    positive lower bound for the normalized field. No options.
%
%    Description
%   [R,INFO] = qellipsoid.noisebounds(S,[LOWER UPPER],KAPPA) transforms
%   supplied GLOBAL bounds on rho(C), the stability radius of the field C
%   reconstructed in S, into conditional bounds for an underlying family.
%   rhoBounds may instead be a scalar structure with fields lower and upper.
%   LOWER and UPPER are absolute radii, not squared radii or budget factors.
%
%   The caller must establish ALL of the following outside this function:
%     1. Each normalized observation differs by at most S.noiseBound in
%        Frobenius norm from one common physical degree-m coefficient family.
%     2. C(phi,u) >= KAPPA*eye(4) for EVERY phi in [0,pi] and u on S^2,
%        where C is the degree-m normalized field returned by shape.
%     3. LOWER <= rho(C) <= UPPER for the intended strictly stable nominal
%        polynomial, with the appropriate nominal-degree normalization.
%   A grid minimum of eigenvalues does not establish condition 2. A local
%   numerical contact search alone does not establish a positive LOWER.
%
%   With delta=S.errorBound.delta and KAPPA>delta, the transformation is
%       R.lower = LOWER/sqrt(1+delta/KAPPA);
%       R.upper = UPPER/sqrt(1-delta/KAPPA).
%   The bound delta is 2*B_m*S.noiseBound for m>=1, and S.noiseBound for m=0.
%   If nominal degree n>m, both shape fields acquire the same factor
%   cos(phi/2)^(2*(n-m)); the relative comparison remains valid. rho(C)
%   must still have been computed using that nominal-degree convention.
%
%   This function checks data types and algebraic applicability only. It
%   does NOT verify any global assumption or perform a stability search.
%   All arithmetic is double; roundoff and directed interval enclosures
%   are not included. R.status='conditional'; R.isCertificate=false.
%
%   Example (the analytic unit-ball example from the manuscript):
%     X=qellipsoid.example('unitball');
%     [K,D]=qellipsoid.observe(X.family);
%     S=qellipsoid.recover(D,K,'NoiseBound',1e-3);
%     R=qellipsoid.noisebounds(S,[1 1]/sqrt(3),3/4);
%     % R.lower^2 ~= 375/1136; R.upper^2 ~= 375/1114.
%     % The radius and global floor in this example are analytic inputs.
%
%
%    Outputs
%    R.lower and R.upper are conditional numerical radius bounds. R.status is
%    conditional and isCertificate is false. Info records the transformation
%    and hypotheses. Input validation does not establish a common physical
%    family, a uniform eigenvalue floor or a global radius bracket.
%
%    Examples
%      X = qellipsoid.example('unitball');
%      [K,D] = qellipsoid.observe(X.family);
%      S = qellipsoid.recover(D,K,'NoiseBound',1e-3);
%      R = qellipsoid.noisebounds(S,[1 1]/sqrt(3),3/4);
%
%    See also qellipsoid.recover, qellipsoid.shape, qellipsoid.stabilityradius.
S=qellipsoid.internal.validateShape(S);
if isstruct(rhoBounds)&&isscalar(rhoBounds)&& ...
        all(isfield(rhoBounds,{'lower','upper'}))
    lo=rhoBounds.lower;hi=rhoBounds.upper;
elseif isnumeric(rhoBounds)&&isreal(rhoBounds)&&isvector(rhoBounds)&&numel(rhoBounds)==2
    lo=rhoBounds(1);hi=rhoBounds(2);
else
    error('qellipsoid:noisebounds:RadiusBounds', ...
        'Use a real two-element [lower upper] vector or a structure with lower and upper.');
end
if ~(isnumeric(lo)&&isreal(lo)&&isscalar(lo)&&~isnan(lo)&&lo>=0&& ...
        isnumeric(hi)&&isreal(hi)&&isscalar(hi)&&~isnan(hi)&&hi>=lo)
    error('qellipsoid:noisebounds:RadiusBounds', ...
        'Radius bounds must be real scalars with 0 <= lower <= upper; +Inf is allowed.');
end
if ~(isnumeric(kappa)&&isreal(kappa)&&isscalar(kappa)&&isfinite(kappa)&&kappa>0)
    error('qellipsoid:noisebounds:Floor','The supplied global floor must be finite and positive.');
end
lo=double(lo);hi=double(hi);kappa=double(kappa);delta=S.errorBound.delta;
if ~(kappa>delta)
    error('qellipsoid:noisebounds:Floor', ...
        'The two-sided relative bound requires the supplied global floor to exceed delta.');
end
eta=delta/kappa;
R=struct('lower',lo/sqrt(1+eta),'upper',hi/sqrt(1-eta), ...
    'status','conditional','assurance','conditionalFloatingPointErrorPropagation', ...
    'isCertificate',false);
assumptions={ ...
    'All observations have the stated normalized Frobenius error from one common physical coefficient family.', ...
    'The degree-m normalized reconstructed field has the supplied positive eigenvalue floor at every point.', ...
    'The supplied radius bounds are valid globally for the same stable nominal polynomial and reconstruction.'};
Info=struct('inputRadiusBounds',[lo hi],'globalFloor',kappa, ...
    'delta',delta,'relativeShapeError',eta,'normalizationDegree',S.degree, ...
    'assumptions',{assumptions},'assumptionsVerified',false, ...
    'includesFloatingPointRoundoff',false,'usesDirectedRounding',false, ...
    'status',R.status,'assurance',R.assurance,'isCertificate',false);
end
