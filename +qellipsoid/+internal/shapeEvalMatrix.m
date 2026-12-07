function E = shapeEvalMatrix(m,phi,u)
% SHAPEEVALMATRIX Homogeneous evaluation E_(omega*u)/(1+omega^2)^(m/2).
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      E = qellipsoid.internal.shapeEvalMatrix(m,phi,u)
%
%    Inputs and options
%    m is a nonnegative integer, phi lies in [0,pi], and u is a
%    real unit 3-vector. The caller validates these contracts. Coefficients
%    use ascending powers and four Hamilton components per coefficient.
%
%    Outputs
%    E is 4-by-4*(m+1): the homogeneous right-evaluation matrix
%    E_(omega*u)/(1+omega^2)^(m/2), with omega=tan(phi/2). At phi=pi
%    it evaluates the finite normalized leading-coefficient endpoint.
%
%    Developer example
%      E = qellipsoid.internal.shapeEvalMatrix(1,0,[1;0;0]);
%     assert(isequal(E,[eye(4) zeros(4)]));
%
%    See also qellipsoid.internal.observationMap, qellipsoid.shape.
if phi==0,alpha=1;beta=0;
elseif phi==pi,alpha=0;beta=1;
else,alpha=cos(phi/2);beta=sin(phi/2);
end
U=qellipsoid.internal.rightMatrix([0;u]);
E=zeros(4,4*(m+1));
for k=0:m
    if mod(k,2)==0,R=(-1)^(k/2)*eye(4);
    else,R=(-1)^((k-1)/2)*U;
    end
    E(:,4*k+(1:4))=(alpha^(m-k)*beta^k)*R;
end
end
