function c = qmul(a,b)
% QMUL Hamilton product of real component columns, without conjugation.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      c = qellipsoid.internal.qmul(a,b)
%
%    Inputs and options
%    a and b are finite real arrays with four Hamilton-component
%    rows. Column counts agree or one operand has a singleton column.
%
%    Outputs
%    c contains the ordered Hamilton products a*b, one column per
%    matched/broadcast pair. No conjugation, norm adjustment or rotation
%    interpretation is applied.
%
%    Developer example
%      c = qellipsoid.internal.qmul([0;1;0;0],[0;0;1;0]);
%     assert(isequal(c,[0;0;0;1]));
%
%    See also qellipsoid.internal.leftMatrix, qellipsoid.internal.rightMatrix.
if ~isnumeric(a)||~isnumeric(b)||~isreal(a)||~isreal(b)||size(a,1)~=4||size(b,1)~=4||ndims(a)>2||ndims(b)>2||any(~isfinite(a(:)))||any(~isfinite(b(:)))
    error('qellipsoid:InvalidQuaternion','Hamilton components must be finite real arrays with four rows.');
end
if size(a,2)~=size(b,2)
    if size(a,2)==1,a=repmat(a,1,size(b,2));
    elseif size(b,2)==1,b=repmat(b,1,size(a,2));
    else,error('qellipsoid:QuaternionSize','Quaternion column counts must agree or be singleton.');end
end
c=[a(1,:).*b(1,:)-sum(a(2:4,:).*b(2:4,:),1); ...
   a(1,:).*b(2,:)+a(2,:).*b(1,:)+a(3,:).*b(4,:)-a(4,:).*b(3,:); ...
   a(1,:).*b(3,:)-a(2,:).*b(4,:)+a(3,:).*b(1,:)+a(4,:).*b(2,:); ...
   a(1,:).*b(4,:)+a(2,:).*b(3,:)-a(3,:).*b(2,:)+a(4,:).*b(1,:)];
end
