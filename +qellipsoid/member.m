function [P,Info] = member(F,x,varargin)
% MEMBER Form one member of a correlated quaternion polynomial ellipsoid.
%
%    Syntax
%      [P,Info] = qellipsoid.member(F,x,Name,Value,...)
%
%    Inputs and options
%    F is a complete family; x is one finite real vector of length
%    F.parameterDimension. Options: Coordinates='auto' ('original' or
%    'whitened'), AllowOutside=false, Tolerance=1e-10. Original coordinates
%    require a supplied generator or factor definition.
%
%    Description
%   [P,I]=qellipsoid.member(F,X) returns ordinary a,b,c,d coefficient
%   arrays. X is one real column of original generator parameters, or the
%   supplied Factor coordinates. For a Shape input it is a column in the
%   synthesized whitened factor coordinates, with no physical labels.
%
%   'Coordinates','whitened' always interprets X as xi, norm(xi)<=Radius.
%   'Coordinates','original' uses theta'*Weight*theta<=Radius^2 and is not
%   available when the original parameterization was not supplied.
%   Default 'auto' follows the first paragraph. 'AllowOutside',true forms
%   a member of the associated homothetic law outside the operating budget
%   while reporting I.admissible=false. It never silently enlarges F.
%   'Tolerance' defaults to 1e-10 for floating-point membership checks.
%
%    Outputs
%    P is a scalar ordinary a,b,c,d coefficient structure. Info contains
%    coefficientComponents, originalParameters, whitenedParameters,
%    coordinates, parameterMeaning, cost, radius, admissible and
%    parameterConsistencyResidual. A rejected budget throws an error unless
%    AllowOutside=true.
%
%    Examples
%      F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
%          'Weight',[2 .25;.25 1],'Radius',.25);
%      [P,Info] = qellipsoid.member(F,[.1;-.05]);
%      % P = 0.95 + 0.1*i + 2.1*s + s^2; cost = sqrt(.02).
%
%    See also qellipsoid.family, qellipsoid.sample, qellipsoid.contact.
F=qellipsoid.internal.validateFamily(F);
o=qellipsoid.internal.options(struct('Coordinates','auto','AllowOutside',false,'Tolerance',1e-10),varargin{:});
if ~((ischar(o.Coordinates)&&isrow(o.Coordinates))||(isstring(o.Coordinates)&&isscalar(o.Coordinates)))
    error('qellipsoid:InvalidCoordinates','Coordinates must be auto, original or whitened.');
end
co=lower(char(o.Coordinates));
if strcmp(co,'auto'),if F.hasPhysicalParameters,co='original';else,co='whitened';end,end
if ~any(strcmp(co,{'original','whitened'})),error('qellipsoid:InvalidCoordinates','Coordinates must be auto, original or whitened.');end
if ~(islogical(o.AllowOutside)||isnumeric(o.AllowOutside))||~isscalar(o.AllowOutside)||~isreal(o.AllowOutside)||~any(o.AllowOutside==[0 1])
    error('qellipsoid:InvalidOptionValue','AllowOutside must be true or false.');
end
if ~isnumeric(o.Tolerance)||~isreal(o.Tolerance)||~isscalar(o.Tolerance)||~isfinite(o.Tolerance)||o.Tolerance<=0||o.Tolerance>=1
    error('qellipsoid:InvalidTolerance','Tolerance must lie strictly between zero and one.');
end
d=F.parameterDimension;
if ~isnumeric(x)||~isreal(x)||(~isvector(x)&&~(d==0&&isempty(x)))||numel(x)~=d||any(~isfinite(x(:)))
    error('qellipsoid:InvalidParameters','Supply one finite real vector of length %d.',d);
end
x=double(x(:));
if strcmp(co,'original')
    if ~F.hasPhysicalParameters,error('qellipsoid:UnavailableParameters','Shape input has no original physical parameter coordinates.');end
    theta=x;xi=F.parameterMetricFactor*theta;
else
    xi=x;if F.hasPhysicalParameters,theta=F.parameterMap*xi;else,theta=[];end
end
if any(~isfinite(xi(:)))||any(~isfinite(theta(:)))
    error('qellipsoid:ParameterOverflow','The parameter transformation overflows. Rescale the metric or parameters.');
end
cost=norm(xi);admissible=isfinite(cost)&&(cost<=F.radius+o.Tolerance*max(F.radius,cost));
if F.radius==0,admissible=~any(xi~=0)&&~any(theta~=0);end
if ~admissible&&~o.AllowOutside,error('qellipsoid:OutsideFamily','The supplied parameters exceed the joint ellipsoid budget.');end
if strcmp(co,'original'),delta=F.generator*theta;else,delta=F.factor*xi;end
C=F.center+reshape(delta,4,F.grade+1);
if any(~isfinite(C(:))),error('qellipsoid:ValueOverflow','The parameterized coefficient vector overflows.');end
P=qellipsoid.internal.toPolynomial(C);
Info=struct('coefficientComponents',C,'whitenedParameters',xi,'originalParameters',theta, ...
    'coordinates',co,'parameterMeaning',F.parameterMeaning,'cost',cost,'radius',F.radius, ...
    'admissible',admissible,'isCertificate',false,'assurance','floating-point membership check');
Info.parameterConsistencyResidual=0;
if F.hasPhysicalParameters,Info.parameterConsistencyResidual=norm(F.generator*theta-F.factor*xi);end
end
