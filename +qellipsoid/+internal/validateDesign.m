function D = validateDesign(D)
% VALIDATEDESIGN Require a complete, unaltered canonical observation design.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      D = qellipsoid.internal.validateDesign(candidate)
%
%    Inputs and options
%    candidate must be a complete qellipsoid.design structure.
%
%    Outputs
%    D is the freshly generated canonical design. Missing or
%    modified required fields are rejected. Extra user metadata is omitted
%    from the returned design; it does not alter canonical sites.
%
%    Developer example
%      D = qellipsoid.internal.validateDesign(qellipsoid.design(1));
%     assert(D.siteCount==5);
%
%    See also qellipsoid.design, qellipsoid.recover.
if ~(isstruct(D) && isscalar(D) && isfield(D,'schema') && ...
        ischar(D.schema) && strcmp(D.schema,'qellipsoid.design.1') && ...
        isfield(D,'degree'))
    error('qellipsoid:design:Schema','Expected a qellipsoid.design structure.');
end
expected = qellipsoid.design(D.degree);
names = fieldnames(expected);
for k=1:numel(names)
    name = names{k};
    if ~isfield(D,name) || ~isequaln(D.(name),expected.(name))
        error('qellipsoid:design:Modified', ...
            'The canonical design field %s is missing or modified.',name);
    end
end
D = expected;
end
