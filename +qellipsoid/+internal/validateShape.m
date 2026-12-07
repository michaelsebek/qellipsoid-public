function S = validateShape(S)
% VALIDATESHAPE Rebuild primary observations and reject inconsistent caches.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      S = qellipsoid.internal.validateShape(candidate)
%
%    Inputs and options
%    candidate is a complete field returned by qellipsoid.recover
%    with retained observations, options and definition. Altered caches are
%    rejected using exact semantic and tolerance-aware numerical comparisons.
%
%    Outputs
%    S is rebuilt from its retained observations. The same
%    consistency/physicality qualifications still apply; successful cache
%    validation is not proof of a physical coefficient lift.
%
%    Developer example
%      X = qellipsoid.example('feedback');
%     S = qellipsoid.recover(X.design,X.observations);
%     S = qellipsoid.internal.validateShape(S);
%
%    See also qellipsoid.recover, qellipsoid.shape.
if ~(isstruct(S)&&isscalar(S)&&isfield(S,'schema')&&ischar(S.schema)&& ...
        strcmp(S.schema,'qellipsoid.boundary-shape.1')&&isfield(S,'definition'))
    error('qellipsoid:shape:Schema','Expected a qellipsoid.recover boundary-shape structure.');
end
d=S.definition;needed={'design','samples','normalized','noiseBound','lift','tolerance'};
if ~(isstruct(d)&&isscalar(d)&&all(isfield(d,needed)))
    error('qellipsoid:shape:Definition','The stored reconstruction definition is incomplete.');
end
[E,~]=qellipsoid.recover(d.design,d.samples,'Normalized',d.normalized, ...
    'NoiseBound',d.noiseBound,'Lift',d.lift,'Tolerance',d.tolerance);
names=fieldnames(E);
for j=1:numel(names)
    name=names{j};
    if ~isfield(S,name)
        error('qellipsoid:shape:Modified','Missing reconstruction field %s.',name);
    end
    if strcmp(name,'linearConsistency')
        % SVD bases for the same two-dimensional nullspace may rotate across
        % platforms. Compare invariant norms and decisions, not basis signs.
        fields={'angularNorm','leadingNorm','expectedRank','independentChecks', ...
            'coefficientNullity','pass','threshold'};
        if ~isstruct(S.(name))||~all(isfield(S.(name),fields))
            error('qellipsoid:shape:Modified','Modified consistency diagnostics.');
        end
        a=cellfun(@(f) S.(name).(f),fields,'UniformOutput',false);
        b=cellfun(@(f) E.(name).(f),fields,'UniformOutput',false);
        ok=all(cellfun(@same,a,b));
    else,ok=same(S.(name),E.(name));end
    if ~ok
        error('qellipsoid:shape:Modified', ...
            'Stored field %s disagrees with the reconstruction definition.',name);
    end
end
S=E;
end
function tf=same(a,b)
if isnumeric(a)&&isnumeric(b)
    tf=isequal(size(a),size(b))&&isreal(a)&&isreal(b);
    if ~tf,return;end
    if isempty(a),return;end
    if any(~isfinite(a(:)))||any(~isfinite(b(:))),tf=isequaln(a,b);return;end
    scale=max(1,max(abs(b(:))));tf=max(abs(double(a(:))-double(b(:))))<=128*eps(scale);
elseif isstruct(a)&&isstruct(b)
    fa=fieldnames(a);fb=fieldnames(b);tf=isscalar(a)&&isscalar(b)&&isequal(sort(fa),sort(fb));
    if tf
        for k=1:numel(fa)
            if ~same(a.(fa{k}),b.(fa{k})),tf=false;return;end
        end
    end
else,tf=isequaln(a,b);end
end
