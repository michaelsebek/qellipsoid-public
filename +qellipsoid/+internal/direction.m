function u = direction(u,tol)
% DIRECTION Validate a polarization; keep its sign and Hamilton orientation.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      u = qellipsoid.internal.direction(v)
%     u = qellipsoid.internal.direction(v,tol)
%
%    Inputs and options
%    v is a finite real vector of length 3, or length 4 with exactly
%    zero scalar component. Its Euclidean norm must differ from one by at
%    most tol (default 1e-10). The caller supplies a sensible positive tol.
%
%    Outputs
%    u is a normalized 3-by-1 double column. Its sign and Hamilton
%    orientation are retained; antipodes are not identified.
%
%    Developer example
%      u = qellipsoid.internal.direction([0;-1;0;0]);
%     assert(isequal(u,[-1;0;0]));
%
%    See also qellipsoid.contact, qellipsoid.valueellipsoid.
if nargin<2,tol=1e-10;end
if ~isnumeric(u)||~isreal(u)||~isvector(u)||~any(numel(u)==[3 4])||any(~isfinite(u(:)))
    error('qellipsoid:InvalidDirection','u must be a finite real unit three-vector or pure unit four-vector.');
end
u=double(u(:));
if numel(u)==4
    if u(1)~=0,error('qellipsoid:InvalidDirection','The first component of a pure quaternion direction must be zero.');end
    u=u(2:4);
end
n=norm(u);
if n==0||abs(n-1)>tol,error('qellipsoid:InvalidDirection','The polarization must have unit Euclidean norm.');end
u=u/n;
end
