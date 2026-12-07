function [S,Info] = recover(D,K,varargin)
% RECOVER Reconstruct the imaginary-boundary field from complete value shapes.
%
%    Syntax
%      [S,Info] = qellipsoid.recover(D,K,Name,Value,...)
%
%    Inputs and options
%    D is a canonical design; K is its finite real 4-by-4-by-D.siteCount
%    array. Options: Normalized=false, NoiseBound=0, Lift=[], Tolerance=1e-10,
%    CheckRank=false. NoiseBound always refers to EACH NORMALIZED Frobenius
%    observation error. Lift, if supplied, is a PSD coefficient shape.
%    Optional rank construction supports degree <= 8.
%
%    Description
%   [S,INFO] = qellipsoid.recover(D,K) uses the canonical design D and the
%   4-by-4-by-D.siteCount array K of UNNORMALIZED unit-budget shape matrices.
%   It applies the tetrahedral scalar/radial interpolation and tangent
%   least-squares fit, then signed-frequency trigonometric interpolation.
%   S describes a boundary field, NOT the unique original coefficient family.
%
%   Options (complete, nonduplicated name/value pairs):
%     Normalized false  Set true for K/(1+omega^2)^D.degree input matrices.
%     NoiseBound 0      Bound e on EACH NORMALIZED input Frobenius error.
%     Lift       []     Optional PSD coefficient matrix, size 4*(m+1).
%     Tolerance  1e-10  Floating-point symmetry/consistency/lift tolerance.
%     CheckRank  false  Compute rank of the explicit observation map (m<=8).
%
%   INFO.consistent checks the 6*m+9 independent linear conditions for m>=1.
%   The observable dimension is 34*m+1. For m=0 these are 0 and 10.
%   Linear inconsistency or indefinite input matrices are reported, not
%   silently repaired. Symmetry differences within Tolerance are averaged
%   and recorded. Tangent least squares can change samples even at a node.
%   There is no eigenvalue clipping or automatic PSD-lift optimization.
%
%   With no Lift, physical realizability is 'notChecked', even if every K
%   is PSD and INFO.consistent is true. Lift checks reproduce observations
%   within Tolerance; NoiseBound does not relax that check. A verified Lift
%   is only a selected coefficient realization and is checked in floating
%   point. It does not identify a supplier's original physical parameters.
%
%   For m>=1 the theoretical observation-error bound is
%       delta=2*(1+2*sum(1./(2*(1:m)-1)))*NoiseBound.
%   For m=0 delta=NoiseBound. This assumes one underlying physical family
%   within the specified observation error, and excludes floating roundoff.
%   INFO.isCertificate is false. Use shape(...,'Normalized',true) at infinity.
%
%
%    Outputs
%    S is a boundary-field representation, not a unique coefficient family.
%    Info.consistency and S.linearConsistency record the linear tests.
%    Info.physicality, Info.lift and Info.errorBound separately retain lift
%    checks and observation-error assumptions.
%    Info.isCertificate=false. Even positive samples with satisfied linear
%    identities need not have a physical PSD coefficient lift.
%
%    Examples
%      X = qellipsoid.example('feedback');
%      [S,Info] = qellipsoid.recover(X.design,X.observations);
%      K = qellipsoid.shape(S,.7,[1;0;0]);
%
%    See also qellipsoid.design, qellipsoid.observe, qellipsoid.shape, qellipsoid.noisebounds.
D=qellipsoid.internal.validateDesign(D);
o=struct('Normalized',false,'NoiseBound',0,'Lift',[], ...
    'Tolerance',1e-10,'CheckRank',false);
if mod(numel(varargin),2)~=0
    error('qellipsoid:recover:Options','Use complete name/value pairs.');
end
seen={};names=fieldnames(o);
for j=1:2:numel(varargin)
    key=varargin{j};
    if ~((ischar(key)&&isrow(key))||(isstring(key)&&isscalar(key)))
        error('qellipsoid:recover:Options','Option names must be text scalars.');
    end
    key=char(key);ix=find(strcmpi(key,names),1);
    if isempty(ix)||any(strcmpi(key,seen))
        error('qellipsoid:recover:Options','Unknown or duplicated option %s.',key);
    end
    seen{end+1}=key; %#ok<AGROW>
    o.(names{ix})=varargin{j+1};
end
for name={'Normalized','CheckRank'}
    v=o.(name{1});
    if ~((islogical(v)||isnumeric(v))&&isreal(v)&&isscalar(v)&&any(v==[0 1]))
        error('qellipsoid:recover:Options','%s must be a scalar logical.',name{1});
    end
    o.(name{1})=logical(v);
end
if ~(isnumeric(o.NoiseBound)&&isreal(o.NoiseBound)&&isscalar(o.NoiseBound)&& ...
        isfinite(o.NoiseBound)&&o.NoiseBound>=0)
    error('qellipsoid:recover:NoiseBound','NoiseBound must be finite and nonnegative.');
end
if ~(isnumeric(o.Tolerance)&&isreal(o.Tolerance)&&isscalar(o.Tolerance)&& ...
        isfinite(o.Tolerance)&&o.Tolerance>0&&o.Tolerance<1)
    error('qellipsoid:recover:Tolerance','Tolerance must lie strictly between zero and one.');
end
o.NoiseBound=double(o.NoiseBound);o.Tolerance=double(o.Tolerance);
if o.CheckRank && D.degree>8
    error('qellipsoid:recover:RankSize','Explicit rank checking is limited to degree 8.');
end
[S,Info]=qellipsoid.internal.recoverBuild(D,K,o);
end
