function L = leftMatrix(h)
% LEFTMATRIX Real matrix for x -> h*x in the ordered Hamilton basis.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      L = qellipsoid.internal.leftMatrix(h)
%
%    Inputs and options
%    h is one finite real 4-component quaternion in Hamilton order
%    [real;i;j;k]. No normalization or conjugation is applied.
%
%    Outputs
%    L is a real 4-by-4 matrix satisfying L*x = components(h*x).
%
%    Developer example
%      L = qellipsoid.internal.leftMatrix([0;1;0;0]);
%     assert(isequal(L*[0;0;1;0],[0;0;0;1]));
%
%    See also qellipsoid.internal.qmul, qellipsoid.internal.rightMatrix.
if ~isnumeric(h)||~isreal(h)||~isvector(h)||numel(h)~=4||any(~isfinite(h(:)))
    error('qellipsoid:InvalidQuaternion','Supply four finite real Hamilton components.');
end
h=double(h(:));a=h(1);b=h(2);c=h(3);d=h(4);
L=[a -b -c -d;b a -d c;c d a -b;d -c b a];
end
