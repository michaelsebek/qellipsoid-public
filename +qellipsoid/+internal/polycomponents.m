function C = polycomponents(P,grade)
% POLYCOMPONENTS Convert public scalar polynomial inputs to real components.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      C = qellipsoid.internal.polycomponents(P)
%     C = qellipsoid.internal.polycomponents(P,grade)
%
%    Inputs and options
%    P is ascending scalar polynomial data: numeric coefficients, a
%    finite real a,b,c,d structure, or a coefficient cell vector. Scalar
%    1-by-1-by-N tensors are accepted. Raw 4-by-N matrices are not inferred.
%    Other supported public types use qstab.polycomponents when available.
%    An optional nonnegative grade pads trailing zeros and cannot truncate.
%
%    Outputs
%    C is real double 4-by-(grade+1), or the supplied coefficient
%    count when grade is omitted. Row order is real,i,j,k. Empty/nonfinite
%    coefficients are rejected; the zero polynomial keeps its supplied grade.
%
%    Developer example
%      C = qellipsoid.internal.polycomponents([1+2i 3],3);
%     assert(isequal(C(:,1),[1;2;0;0]) && size(C,2)==4);
%
%    See also qellipsoid.family, qellipsoid.internal.toPolynomial.
if nargin<2, grade=[]; end
if isnumeric(P)||islogical(P)
    localLayout(P);
    C=[real(double(P(:).'));imag(double(P(:).'));zeros(2,numel(P))];
elseif isstruct(P)&&isscalar(P)&&all(isfield(P,{'a','b','c','d'}))
    names={'a','b','c','d'}; C=zeros(4,numel(P.a));
    for j=1:4
        v=P.(names{j});localLayout(v);
        if ~isnumeric(v)||~isreal(v)||~isequal(size(v),size(P.a))
            error('qellipsoid:InvalidComponents','a,b,c,d must have equal-size real numeric coefficient layouts.');
        end
        C(j,:)=double(v(:).');
    end
elseif iscell(P)&&isvector(P)&&~isempty(P)
    C=zeros(4,numel(P));
    for j=1:numel(P)
        c=qellipsoid.internal.polycomponents(P{j});
        if size(c,2)~=1,error('qellipsoid:InvalidPolynomial','Each coefficient cell must contain one scalar quaternion.');end
        C(:,j)=c;
    end
else
    if isempty(which('qstab.polycomponents'))
        error('qellipsoid:MissingDependency','This input type needs the public qstab.polycomponents adapter. Use numeric vectors or an a,b,c,d struct without qstab.');
    end
    try
        C=qstab.polycomponents(P);
    catch problem
        error('qellipsoid:InvalidPolynomial','Public qstab input conversion failed: %s',problem.message);
    end
end
if isempty(C)||size(C,1)~=4||~isreal(C)||any(~isfinite(C(:)))
    error('qellipsoid:InvalidPolynomial','Polynomial coefficients must be finite scalar quaternion data.');
end
if ~isempty(grade)
    if ~isnumeric(grade)||~isreal(grade)||~isscalar(grade)||~isfinite(grade)||grade<0||grade~=fix(grade)
        error('qellipsoid:InvalidGrade','Grade must be a finite nonnegative integer.');
    end
    if grade<size(C,2)-1,error('qellipsoid:GradeTooSmall','Grade cannot truncate supplied coefficients.');end
    C(:,end+1:grade+1)=0;
end
end

function localLayout(v)
if isempty(v)||~(isvector(v)||(size(v,1)==1&&size(v,2)==1&&ndims(v)<=3))
    error('qellipsoid:InvalidPolynomial','Use an ascending coefficient vector or a scalar 1-by-1-by-N tensor; explicit component matrices need a,b,c,d fields.');
end
end
