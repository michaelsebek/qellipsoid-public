function R = rightMatrix(h)
% RIGHTMATRIX Real matrix for x -> x*h in the ordered Hamilton basis.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      R = qellipsoid.internal.rightMatrix(h)
%
%    Inputs and options
%    h is one finite real 4-component quaternion in Hamilton order
%    [real;i;j;k]. No normalization or conjugation is applied.
%
%    Outputs
%    R is a real 4-by-4 matrix satisfying R*x = components(x*h).
%
%    Developer example
%      R = qellipsoid.internal.rightMatrix([0;1;0;0]);
%     assert(isequal(R*[0;0;1;0],[0;0;0;-1]));
%
%    See also qellipsoid.internal.qmul, qellipsoid.internal.leftMatrix.
if ~isnumeric(h)||~isreal(h)||~isvector(h)||numel(h)~=4||any(~isfinite(h(:)))
    error('qellipsoid:InvalidQuaternion','Supply four finite real Hamilton components.');
end
h=double(h(:));a=h(1);b=h(2);c=h(3);d=h(4);
R=[a -b -c -d;b a d -c;c -d a b;d c -b a];
end
