function F = validateFamily(F)
% VALIDATEFAMILY Reject edited or incomplete model caches before calculations.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      F = qellipsoid.internal.validateFamily(candidate)
%
%    Inputs and options
%    candidate is a complete qellipsoid.family structure retaining
%    its original definition. Edited cached factors or semantic fields are
%    rejected; shape-factor comparisons account for equivalent eigenbases.
%
%    Outputs
%    F is rebuilt from the authoritative definition. Tolerated
%    representation roundoff in a cache is not used as new model data.
%    This validates representation, not stability or global certification.
%
%    Developer example
%      F = qellipsoid.family([1 1],{1});
%     F = qellipsoid.internal.validateFamily(F);
%     assert(F.degree==1);
%
%    See also qellipsoid.family, qellipsoid.internal.buildFamily.
if ~isstruct(F)||~isscalar(F)||~isfield(F,'schema')||~strcmp(F.schema,'qellipsoid.family.1')||~isfield(F,'definition')
    error('qellipsoid:InvalidFamily','Expected the complete struct returned by qellipsoid.family.');
end
Q=qellipsoid.internal.buildFamily(F.definition);
fields=fieldnames(Q);
if ~all(isfield(F,fields)),error('qellipsoid:InvalidFamily','The family is missing required model or provenance fields.');end
% Definition, exact source data and all semantic metadata are authoritative.
semantic={'schema','kind','variable','center','radius','degree','grade','uncertaintyDegree', ...
    'isZeroUncertainty','hasPhysicalParameters','parameterMeaning','parameterNames','sourceType', ...
    'coefficientOrder','componentOrder','assurance'};
for j=1:numel(semantic)
    k=semantic{j};if ~isequaln(F.(k),Q.(k)),error('qellipsoid:ModifiedFamily','Family field %s disagrees with its retained definition. Rebuild the family.',k);end
end
if strcmp(F.sourceType,'shape')
    % A saved eigenfactor can differ by orthogonal basis changes across
    % platforms. Check its actual Gram matrix, not an arbitrary eigenbasis.
    B=F.factor;N=4*(F.grade+1);d=size(B,2);tol=F.definition.tolerance;
    if ~isnumeric(B)||~isreal(B)||ndims(B)>2||size(B,1)~=N||any(~isfinite(B(:)))|| ...
            d~=F.parameterDimension||d~=Q.parameterDimension||~isequal(F.generator,B)||~isequal(F.weight,eye(d))|| ...
            ~isequal(F.parameterMetricFactor,eye(d))||~isempty(F.parameterMap)
        error('qellipsoid:ModifiedFamily','The synthesized Shape factor metadata is inconsistent.');
    end
    A=Q.factor*Q.factor.';err=norm(B*B.'-A,'fro');scale=max(norm(A,'fro'),realmin);
    if err>max(50*eps,10*tol)*scale
        error('qellipsoid:ModifiedFamily','The stored factor no longer represents the retained Shape.');
    end
    if ~isequaln(F.shapeRepair,Q.shapeRepair)
        % norm/eigen diagnostics can vary slightly across platforms.
        if ~isstruct(F.shapeRepair)||~all(isfield(F.shapeRepair,{'requested','applied'}))||F.shapeRepair.requested~=Q.shapeRepair.requested||F.shapeRepair.applied~=Q.shapeRepair.applied
            error('qellipsoid:ModifiedFamily','The PSD repair provenance is inconsistent.');
        end
    end
    if ~isnumeric(F.rank)||~isscalar(F.rank)||F.rank~=Q.rank,error('qellipsoid:ModifiedFamily','Stored numerical rank disagrees with the retained Shape.');end
else
    numeric={'factor','generator','weight','parameterMap','parameterMetricFactor','parameterDimension','rank'};
    for j=1:numel(numeric)
        k=numeric{j};a=F.(k);b=Q.(k);
        if ~isnumeric(a)&&~islogical(a),error('qellipsoid:ModifiedFamily','Invalid family field %s.',k);end
        if ~isreal(a)||~isequal(size(a),size(b))||any(~isfinite(a(:)))||norm(double(a(:))-double(b(:)))>64*eps*max(norm(double(b(:))),realmin)
            error('qellipsoid:ModifiedFamily','Family field %s disagrees with its retained definition. Rebuild the family.',k);
        end
    end
    if ~isequaln(F.shapeRepair,Q.shapeRepair),error('qellipsoid:ModifiedFamily','Unexpected shape repair metadata.');end
end
% Use freshly derived fields so tolerated representation roundoff in a
% stored cache cannot change the evaluated coefficient family.
F=Q;
end
