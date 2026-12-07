function K = shapeFromCoordinates(X)
% SHAPEFROMCOORDINATES Recover matrices from Hamilton symmetric coordinates.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      K = qellipsoid.internal.shapeFromCoordinates(X)
%
%    Inputs and options
%    X is a prevalidated real 10-by-L coordinate array in the
%    symmetric Hamilton basis returned by shapeBasis.
%
%    Outputs
%    K is the symmetric real 4-by-4-by-L matrix array. Each matrix
%    is explicitly symmetrized after combining basis elements. This is
%    a linear basis conversion, not a projection onto PSD matrices.
%
%    Developer example
%      K = qellipsoid.internal.shapeFromCoordinates([1;zeros(9,1)]);
%     assert(isequal(K,eye(4)));
%
%    See also qellipsoid.internal.shapeCoordinates, qellipsoid.internal.shapeBasis.
T=qellipsoid.internal.shapeBasis();
K=zeros(4,4,size(X,2));
for j=1:size(X,2)
    for k=1:10
        K(:,:,j)=K(:,:,j)+X(k,j)*T(:,:,k);
    end
    K(:,:,j)=(K(:,:,j)+K(:,:,j).')/2;
end
end
