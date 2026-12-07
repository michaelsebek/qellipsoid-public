function [rho,Info] = contact(F,omega,u,varargin)
% CONTACT Least parameter budget reaching zero at one boundary point.
%
%    Syntax
%      [rho,Info] = qellipsoid.contact(F,omega,u,Name,Value,...)
%
%    Inputs and options
%    F is a complete family; omega is a finite nonnegative frequency and u a
%    real pure unit direction (3 or 4 components). Options: Tolerance=1e-10,
%    Normalized=false,
%    NormalizationDegree=max(F.degree,F.uncertaintyDegree,0).
%
%    Description
%   [RHO,I]=qellipsoid.contact(F,OMEGA,U) minimizes norm(xi) subject to
%   P0_r(OMEGA*U)+E_(OMEGA*U)*B*xi=0. The value is an ABSOLUTE budget,
%   independent of the operating F.radius. An unreachable right side
%   returns Inf with diagnostics; it is not assigned the pseudoinverse
%   cost without testing its range.
%
%   Options: Tolerance=1e-10, Normalized=false,
%   NormalizationDegree=max(F.degree,F.uncertaintyDegree,0). A common positive normalization leaves
%   the cost unchanged and helps avoid overflow at high frequency.
%
%   I contains real whitenedParameters and originalParameters (empty when
%   only a Shape was supplied), coefficientComponents and an ordinary
%   a,b,c,d witness polynomial when reachable. All results are floating-
%   point diagnostics, including rank decisions, not exact certificates.
%
%    Outputs
%    rho is the absolute minimum budget, or Inf for an unresolved/unreachable
%    numerical range test. Info.reachable and rankUncertain qualify the
%    decision. Info includes parameters, coefficientComponents, polynomial,
%    witness, rank/range residuals and admissibleAtOperatingRadius. An absent
%    witness has empty coefficient/parameter data.
%
%    Examples
%      F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
%          'Weight',[2 .25;.25 1],'Radius',.25);
%      [rho,Info] = qellipsoid.contact(F,1,[1;0;0]);
%      % rho is sqrt(2); this contact exceeds the operating budget .25.
%
%    See also qellipsoid.valueellipsoid, qellipsoid.member, qellipsoid.stabilityradius.
F=qellipsoid.internal.validateFamily(F);
o=qellipsoid.internal.options(struct('Normalized',false,'NormalizationDegree',max([F.degree,F.uncertaintyDegree,0]),'Tolerance',1e-10),varargin{:});
[c,A,u]=qellipsoid.internal.boundaryEvaluation(F,omega,u,o.Normalized,o.NormalizationDegree);
[xi,J]=qellipsoid.internal.minnorm(A,-c,o.Tolerance);rho=J.cost;
Info=J;Info.frequency=double(omega);Info.direction=u;Info.normalized=logical(o.Normalized);Info.normalizationDegree=o.NormalizationDegree;
Info.centerComponents=c;Info.whitenedParameters=xi;Info.originalParameters=[];
Info.parameterMeaning=F.parameterMeaning;Info.coefficientComponents=[];Info.polynomial=[];Info.witness=[];
Info.admissibleAtOperatingRadius=false;Info.limitingEvent='finiteBoundaryContact';
if J.reachable
    delta=F.factor*xi;
    if F.hasPhysicalParameters
        theta=F.parameterMap*xi;
        if any(~isfinite(theta))
            error('qellipsoid:ParameterOverflow','The contact parameter transformation overflows. Rescale the metric or parameters.');
        end
        Info.parameterConsistencyResidual=norm(F.generator*theta-delta);
        delta=F.generator*theta;
        Info.originalBudgetCost=norm(F.parameterMetricFactor*theta);
    else
        theta=[];Info.parameterConsistencyResidual=NaN;Info.originalBudgetCost=NaN;
    end
    C=F.center+reshape(delta,4,F.grade+1);P=qellipsoid.internal.toPolynomial(C);
    Info.originalParameters=theta;Info.coefficientComponents=C;Info.polynomial=P;
    actualCost=rho;
    if F.hasPhysicalParameters,actualCost=max(actualCost,Info.originalBudgetCost);end
    scale=max(F.radius,actualCost);Info.admissibleAtOperatingRadius=isfinite(actualCost)&&(actualCost<=F.radius+o.Tolerance*scale);
    if F.radius==0,Info.admissibleAtOperatingRadius=~any(xi~=0)&&~any(theta~=0);end
    W=F;W.center=C;[yc,~,~]=qellipsoid.internal.boundaryEvaluation(W,omega,u,o.Normalized,o.NormalizationDegree);
    Info.witnessResidual=norm(yc);Info.witness=struct('polynomial',P,'coefficientComponents',C, ...
        'whitenedParameters',xi,'originalParameters',theta,'parameterMeaning',F.parameterMeaning, ...
        'frequency',double(omega),'direction',u,'residual',norm(yc),'normalized',logical(o.Normalized));
else
    Info.witnessResidual=Inf;Info.parameterConsistencyResidual=NaN;Info.originalBudgetCost=NaN;
end
end
