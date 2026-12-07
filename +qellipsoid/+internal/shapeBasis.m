function T = shapeBasis()
% SHAPEBASIS Orthogonal symmetric Hamilton matrix basis, each norm two.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      T = qellipsoid.internal.shapeBasis()
%
%    Inputs and options
%    No arguments or options.
%
%    Outputs
%    T is a 4-by-4-by-10 real symmetric basis: I4 followed by
%    L_i*R_i through L_k*R_k in left-index-major order. Basis elements
%    are Frobenius orthogonal and each has norm 2. A persistent cache
%    avoids rebuilding these fixed matrices.
%
%    Developer example
%      T = qellipsoid.internal.shapeBasis();
%     assert(norm(T(:,:,1)-eye(4),'fro')==0);
%
%    See also qellipsoid.internal.shapeCoordinates, qellipsoid.internal.shapeFromCoordinates.
persistent basis
if isempty(basis)
    basis = zeros(4,4,10); basis(:,:,1) = eye(4);
    for a=1:3
        ea = zeros(4,1); ea(a+1)=1;
        L = qellipsoid.internal.leftMatrix(ea);
        for b=1:3
            eb=zeros(4,1); eb(b+1)=1;
            basis(:,:,1+3*(a-1)+b)=L*qellipsoid.internal.rightMatrix(eb);
        end
    end
end
T=basis;
end
