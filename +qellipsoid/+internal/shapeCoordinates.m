function X = shapeCoordinates(K)
% SHAPECOORDINATES Coefficients in I4,L_iR_i,...,L_kR_k basis.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      X = qellipsoid.internal.shapeCoordinates(K)
%
%    Inputs and options
%    K is a prevalidated real symmetric 4-by-4-by-L array.
%
%    Outputs
%    X is 10-by-L coordinates in the orthogonal Hamilton symmetric
%    basis. X(j,k) is the Frobenius inner product with basis j divided
%    by four; Frobenius norm(K(:,:,k)) equals 2*norm(X(:,k)).
%
%    Developer example
%      X = qellipsoid.internal.shapeCoordinates(eye(4));
%     assert(isequal(X,[1;zeros(9,1)]));
%
%    See also qellipsoid.internal.shapeBasis, qellipsoid.internal.shapeFromCoordinates.
T=qellipsoid.internal.shapeBasis();
X=zeros(10,size(K,3));
for j=1:size(K,3)
    for k=1:10
        A=T(:,:,k); B=K(:,:,j);
        X(k,j)=sum(A(:).*B(:))/4;
    end
end
end
