function [P,Info] = sample(F,count,varargin)
% SAMPLE Reproducible samples of the joint whitened parameter ball.
%
%    Syntax
%      [P,Info] = qellipsoid.sample(F,count,Name,Value,...)
%      [P,Info] = qellipsoid.sample(F)
%
%    Inputs and options
%    F is a complete family. count is a nonnegative integer (default 20).
%    Options: Seed=0, an integer from 0 to 2^32-1; Boundary=false. Pass count
%    explicitly before name/value options.
%
%    Description
%   [P,I]=qellipsoid.sample(F,COUNT,'Seed',0,'Boundary',false) returns a
%   cell vector of ordinary a,b,c,d polynomial structs. I holds the real
%   whitened and original parameter columns and coefficient components.
%   The default distribution is uniform in the d-dimensional whitened
%   BALL; Boundary=true samples its sphere. With redundant generators
%   this pushforward is not uniform volume on the coefficient ellipsoid.
%
%   The caller's RNG state is restored on return or error. This uses a
%   temporary local seeded sequence and never proves robust stability.
%   Zero-dimensional or zero-radius models return the nominal member.
%
%    Outputs
%    P is a 1-by-count cell array of ordinary polynomial structures.
%    Info.whitenedParameters is d-by-count; originalParameters contains known
%    original coordinates; coefficientComponents is 4-by-(grade+1)-by-count.
%    Info records seed, distribution and boundary. The caller RNG state is
%    restored.
%
%    Examples
%      F = qellipsoid.family([1 2 1],{[1i 1],1},'Radius',.25);
%      [P,Info] = qellipsoid.sample(F,20,'Seed',7);
%      P{1}
%
%    See also qellipsoid.family, qellipsoid.member.
if nargin<2,count=20;end
F=qellipsoid.internal.validateFamily(F);
o=qellipsoid.internal.options(struct('Seed',0,'Boundary',false),varargin{:});
if ~isnumeric(count)||~isreal(count)||~isscalar(count)||~isfinite(count)||count<0||count~=fix(count)
    error('qellipsoid:InvalidSampleCount','Count must be a nonnegative integer.');
end
if ~isnumeric(o.Seed)||~isreal(o.Seed)||~isscalar(o.Seed)||~isfinite(o.Seed)||o.Seed<0||o.Seed>2^32-1||o.Seed~=fix(o.Seed)
    error('qellipsoid:InvalidSeed','Seed must be an integer from zero through 2^32-1.');
end
if ~(islogical(o.Boundary)||isnumeric(o.Boundary))||~isscalar(o.Boundary)||~isreal(o.Boundary)||~any(o.Boundary==[0 1])
    error('qellipsoid:InvalidOptionValue','Boundary must be true or false.');
end
d=F.parameterDimension;xi=zeros(d,count);
if d>0&&count>0&&F.radius>0
    state=rng;guard=onCleanup(@()rng(state)); %#ok<NASGU>
    rng(double(o.Seed),'twister');V=randn(d,count);lengths=sqrt(sum(V.^2,1));
    zero=(lengths==0);if any(zero),V(1,zero)=1;lengths(zero)=1;end
    V=bsxfun(@rdivide,V,lengths);
    if o.Boundary,r=F.radius*ones(1,count);else,r=F.radius*rand(1,count).^(1/d);end
    xi=bsxfun(@times,V,r);
end
if F.hasPhysicalParameters,theta=F.parameterMap*xi;else,theta=[];end
if any(~isfinite(theta(:)))
    error('qellipsoid:ParameterOverflow','The sampled parameter transformation overflows. Rescale the metric or budget.');
end
P=cell(1,count);components=zeros(4,F.grade+1,count);
for j=1:count
    C=F.center+reshape(F.factor*xi(:,j),4,F.grade+1);
    if any(~isfinite(C(:))),error('qellipsoid:ValueOverflow','Sampled coefficients overflow. Rescale the model/budget.');end
    P{j}=qellipsoid.internal.toPolynomial(C);components(:,:,j)=C;
end
Info=struct('whitenedParameters',xi,'originalParameters',theta,'coefficientComponents',components, ...
    'parameterMeaning',F.parameterMeaning,'seed',double(o.Seed),'boundary',logical(o.Boundary), ...
    'distribution','uniform whitened parameter ball','isCertificate',false, ...
    'assurance','samples only; no robust stability claim');
if o.Boundary,Info.distribution='uniform whitened parameter sphere';end
end
