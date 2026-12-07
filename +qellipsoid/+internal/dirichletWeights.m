function w = dirichletWeights(m,phi)
% DIRICHLETWEIGHTS Trigonometric cardinal weights ordered -m,...,m.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      w = qellipsoid.internal.dirichletWeights(m,phi)
%
%    Inputs and options
%    m is a prevalidated nonnegative integer; phi is a real angular
%    query in the compactified-frequency representation. No options.
%
%    Outputs
%    w is a 1-by-(2*m+1) row of trigonometric cardinal weights in
%    node order -m:m, at nodes 2*pi*(-m:m)/(2*m+1). A query within the
%    endpoint comparison tolerance of a node returns the corresponding unit
%    row. For m=0, w=1.
%
%    Developer example
%      w = qellipsoid.internal.dirichletWeights(1,0);
%     assert(isequal(w,[0 1 0]));
%
%    See also qellipsoid.shape, qellipsoid.internal.shapeAtPhi.
if m==0, w=1; return; end
M=2*m+1; nodes=2*pi*(-m:m)/M;
x=mod(phi-nodes+pi,2*pi)-pi;
ix=find(abs(x)<=8*eps(max(1,abs(phi))),1);
if ~isempty(ix)
    w=zeros(1,M);w(ix)=1;return
end
w=sin(M*x/2)./(M*sin(x/2));
end
