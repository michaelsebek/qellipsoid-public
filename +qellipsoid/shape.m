function [K,Info] = shape(S,omega,u,varargin)
% SHAPE Evaluate a reconstructed unit-budget value-ellipsoid shape.
%
%    Syntax
%      [K,Info] = qellipsoid.shape(S,omega,u)
%      [K,Info] = qellipsoid.shape(S,omega,u,'Normalized',true)
%
%    Inputs and options
%    S is a field from recover. omega is real and nonnegative; Inf is allowed
%    only with Normalized=true. u is a real unit 3-vector or pure unit
%    4-vector. The only name/value option is Normalized=false.
%
%    Description
%   K = qellipsoid.shape(S,OMEGA,U) returns the unnormalized 4-by-4 shape
%   at frequency OMEGA>=0 and pure unit polarization U (real 3-vector or
%   pure real 4-vector). S is returned by qellipsoid.recover.
%   K = qellipsoid.shape(...,'Normalized',true) returns
%       K/(1+OMEGA^2)^S.degree.
%   OMEGA=Inf is allowed only in normalized mode and evaluates the closed
%   endpoint phi=pi. The degree here is the UNCERTAINTY degree m. A nominal
%   polynomial of degree n uses an extra cos(phi/2)^(2*(n-m)) factor.
%
%   [K,INFO] includes local PSD diagnostics and the uniform observation-error
%   bound in the units of K. No eigenvalue clipping is applied: noisy or
%   nonphysical observations can reconstruct indefinite matrices. Positivity
%   at one query is not proof of global physical realizability.
%   Original coefficients and physical parameter witnesses are not recovered.
%   All arithmetic is double; INFO.isCertificate is false.
%
%    Outputs
%    K is the real symmetric 4-by-4 unit-budget shape. Info includes
%    minimumEigenvalue, isPSD, consistent, physicality, normalized,
%    normalizationDegree and
%    uniformObservationError. No clipping, global positivity proof or original
%    coefficient witness is implied.
%
%    Examples
%      X = qellipsoid.example('feedback');
%      S = qellipsoid.recover(X.design,X.observations);
%      [K,Info] = qellipsoid.shape(S,Inf,[1;0;0],'Normalized',true);
%
%    See also qellipsoid.recover, qellipsoid.valueellipsoid, qellipsoid.noisebounds.
S=qellipsoid.internal.validateShape(S);normalized=false;
if ~isempty(varargin)
    if numel(varargin)~=2||~((ischar(varargin{1})&&isrow(varargin{1}))|| ...
            (isstring(varargin{1})&&isscalar(varargin{1})))|| ...
            ~strcmpi(char(varargin{1}),'Normalized')
        error('qellipsoid:shape:Options','The only option is Normalized.');
    end
    v=varargin{2};
    if ~((islogical(v)||isnumeric(v))&&isreal(v)&&isscalar(v)&&any(v==[0 1]))
        error('qellipsoid:shape:Options','Normalized must be a scalar logical.');
    end
    normalized=logical(v);
end
if ~(isnumeric(omega)&&isreal(omega)&&isscalar(omega)&&~isnan(omega)&&omega>=0)
    error('qellipsoid:shape:Frequency','Frequency must be a nonnegative real scalar.');
end
if isinf(omega)&&~normalized
    error('qellipsoid:shape:Infinity','Use Normalized=true to evaluate the infinite-frequency endpoint.');
end
if ~(isnumeric(u)&&isreal(u)&&isvector(u)&&any(numel(u)==[3 4])&&all(isfinite(u(:))))
    error('qellipsoid:shape:Direction','Direction must be a finite real 3-vector or pure 4-vector.');
end
u=double(u(:));if numel(u)==4
    if abs(u(1))>1e-12,error('qellipsoid:shape:Direction','A four-component direction must be pure.');end
    u=u(2:4);
end
nu=norm(u);if abs(nu-1)>1e-10
    error('qellipsoid:shape:Direction','The pure direction must have unit norm.');
end
u=u/nu;
if isinf(omega),phi=pi;else,phi=2*atan(double(omega));end
K=qellipsoid.internal.shapeAtPhi(S,phi,u);scale=1;
if ~normalized && S.degree>0
    scale=exp(2*S.degree*log(hypot(1,double(omega))));
    if ~isfinite(scale)||any(~isfinite(reshape(K*scale,[],1)))
        error('qellipsoid:shape:Overflow','Unnormalized shape overflows; use Normalized=true.');
    end
    K=K*scale;
end
minEigenvalue=min(real(eig(K)));delta=S.errorBound.delta*scale;
Info=struct('frequency',double(omega),'direction',u,'inputDirectionNorm',nu, ...
    'normalized',normalized,'normalizationDegree',S.degree, ...
    'minimumEigenvalue',minEigenvalue, ...
    'isPSD',minEigenvalue>=-S.tolerance*max(1,norm(K,2)), ...
    'consistent',S.linearConsistency.pass,'physicality',S.physicality, ...
    'uniformObservationError',delta,'errorBoundIncludesRoundoff',false, ...
    'assurance','floatingPointReconstruction','isCertificate',false);
end
