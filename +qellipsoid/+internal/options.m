function o = options(o,varargin)
% OPTIONS Strict case-insensitive name/value parsing for simple options.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      out = qellipsoid.internal.options(defaults,Name,Value,...)
%
%    Inputs and options
%    defaults is a scalar structure whose fields name the supported
%    options. Complete case-insensitive names are required. Duplicate,
%    unknown or incomplete name/value pairs are rejected.
%
%    Outputs
%    out copies defaults and replaces named values. This parser
%    validates names, not option values; the calling operation checks types,
%    dimensions, ranges and dependencies.
%
%    Developer example
%      out = qellipsoid.internal.options(struct('Tolerance',1e-10), ...
%         'tolerance',1e-8);
%     assert(out.Tolerance==1e-8);
%
%    See also qellipsoid.family, qellipsoid.member.
if rem(numel(varargin),2),error('qellipsoid:InvalidOptions','Use complete name/value option pairs.');end
seen={};names=fieldnames(o);
for j=1:2:numel(varargin)
    x=varargin{j};
    if ~((ischar(x)&&isrow(x))||(isstring(x)&&isscalar(x)))
        error('qellipsoid:InvalidOptions','Option names must be scalar text.');
    end
    key=lower(char(x));hit=find(strcmpi(key,names));
    if isempty(hit),error('qellipsoid:UnknownOption','Unknown option: %s.',key);end
    if any(strcmp(key,seen)),error('qellipsoid:DuplicateOption','Duplicate option: %s.',key);end
    seen{end+1}=key; %#ok<AGROW>
    o.(names{hit})=varargin{j+1};
end
end
