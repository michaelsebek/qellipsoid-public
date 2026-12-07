function P = toPolynomial(C)
% TOPOLYNOMIAL Ordinary public a,b,c,d coefficient struct.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      P = qellipsoid.internal.toPolynomial(C)
%
%    Inputs and options
%    C is a prevalidated real 4-by-N ascending coefficient array
%    in row order real,i,j,k.
%
%    Outputs
%    P is a scalar structure with a,b,c,d row-vector fields. It
%    retains every supplied coefficient, including tiny values and trailing
%    zeros; it constructs no quaternion or polynomial object.
%
%    Developer example
%      P = qellipsoid.internal.toPolynomial([1 2;3 4;0 0;0 0]);
%     assert(isequal(P.a,[1 2]) && isequal(P.b,[3 4]));
%
%    See also qellipsoid.member, qellipsoid.internal.polycomponents.
P=struct('a',C(1,:),'b',C(2,:),'c',C(3,:),'d',C(4,:));
end
