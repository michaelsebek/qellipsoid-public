function [tf,Info] = robuststable(F,varargin)
% ROBUSTSTABLE Test the operating radius of a coefficient ellipsoid.
%
%    Syntax
%      [tf,Info] = qellipsoid.robuststable(F,Name,Value,...)
%
%    Inputs and options
%    F is a complete coefficient family; shape-only input is not accepted. All
%    stabilityradius options apply with identical defaults: Method=auto,
%    AbsTol=1e-5, RelTol=1e-4, Tolerance=1e-10, MaxTime=30,
%    MaxEvaluations=6000, NumFrequencies=25, NumDirections=26, RefineStarts=8,
%    UseBallBound=true, BoundMaxCells=1024.
%
%    Description
%   [TF,I]=qellipsoid.robuststable(F,...) calls stabilityradius with the same
%   options. TF is 1 for a sufficient stable result, 0 for an admissible
%   numerical boundary/degree-loss witness, and NaN when unresolved.
%   These double-precision decisions retain the assurance of the computed
%   bounds. I.isCertificate is false; inspect I.assurance and I.radiusReport.
%   The closed family at its exact first contact is not strictly Hurwitz
%   with preserved degree. A reconstructed shape alone does not identify a
%   coefficient family and is not accepted by this operating-budget routine.
%
%    Outputs
%    tf is 1 (sufficient numerical stable result), 0 (nominal instability or a
%    checked admissible first-loss witness), or NaN (unresolved).
%    Info.radiusReport retains the complete radius result. Info.witness is
%    only the admissible witness accepted by the decision, not an arbitrary
%    searched contact.
%
%    Examples
%      F = qellipsoid.family([1 1],{1},'Radius',.25);
%      [tf,Info] = qellipsoid.robuststable(F);
%      assert(tf==1);
%
%    See also qellipsoid.stabilityradius, qellipsoid.contact, qellipsoid.articlecertificate.
F=qellipsoid.internal.validateFamily(F);
[bounds,R]=qellipsoid.stabilityradius(F,varargin{:});
Info=struct('schema','qellipsoid.robust.1','status','undetermined','isStable',[],...
    'isCertificate',false,'assurance',R.assurance,'radius',F.radius,'radiusBounds',bounds,...
    'radiusReport',R,'witness',[],'message','');tf=NaN;
if strcmp(R.status,'assumptionFailed')
    if isfield(R,'nominalDecision')&&R.nominalDecision==0
        tf=0;Info.status='notStable';Info.isStable=false;
        Info.message='The nominal member is not strictly Hurwitz.';
    else
        Info.status='assumptionFailed';Info.message=R.message;
    end
    return
end
if strcmp(R.status,'invalidBoundaryField')||strcmp(R.status,'inconsistentNumericalBounds')||strcmp(R.status,'witnessReconstructionFailed')
    Info.message=R.message;return
end
if F.radius==0
    tf=1;Info.status='stable';Info.isStable=true;
    Info.message='Zero operating budget gives the checked strictly stable nominal singleton.';return
end
tol=R.options.Tolerance;
separation=100*tol*max([1 F.radius]);
if isinf(bounds(1)) || F.radius<bounds(1)-separation
    tf=1;Info.status='stable';Info.isStable=true;
    Info.message='The operating budget lies strictly below the sufficient global lower bound, with numerical separation.';
elseif ~isempty(R.witness)&&R.witness.valid&&isfinite(R.witness.cost) && ...
        R.witness.cost<=F.radius && (~F.hasPhysicalParameters || ...
        (isfinite(R.witness.originalBudgetCost)&&R.witness.originalBudgetCost<=F.radius))
    tf=0;Info.status='notStable';Info.isStable=false;Info.witness=R.witness;
    Info.message='A numerically checked boundary or leading-cancellation member has computed parameter norm no greater than the operating radius.';
else
    Info.message='The available global bound and admissible contact do not decide this operating budget.';
end
end
