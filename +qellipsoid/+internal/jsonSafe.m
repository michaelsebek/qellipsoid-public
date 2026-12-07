function J = jsonSafe(value)
%JSONSAFE Convert report data to JSON-compatible values without losing complex parts.
%   Implementation helper used by package export; not a separate public API.
%   J=jsonSafe(V) is suitable for MATLAB jsonencode. Scalar structs remain
%   ordinary objects. Real double arrays of exact finite integers within
%   +/-flintmax remain ordinary numbers. Other numeric arrays are tagged:
%     schema='qellipsoid.json.numeric.1', matlabClass, size, isComplex,
%     isSparse, encoding, and real/imag (flat, column-major) or integer hex.
%   Floating components use 17-digit decimal strings, so a runtime's JSON
%   formatter cannot round tiny nonzero residuals to zero. NaN, +Inf and
%   -Inf components are explicit strings. Integer classes use exact
%   fixed-width hexadecimal strings, including uint64 values above 2^53.
%
%   Cells and nonscalar struct arrays also carry size and item wrappers so
%   jsondecode cannot silently collapse their element types. Character and
%   string data retain native JSON text behavior. Unsupported MATLAB objects
%   are rejected with their field path; they are not silently converted.
%
%   qellipsoid.internal.jsonRestore reverses tagged values. Natural finite
%   integer-valued double arrays retain the JSON convention, so orientation
%   can differ after jsondecode. MAT remains the authoritative native report.
%
% Syntax
%   J = qellipsoid.internal.jsonSafe(value)
%
% Inputs and options
% value contains ordinary numeric/logical/text values, cells and structures.
% Unsupported custom objects raise an error with the offending field path.
% No name/value options.
%
% Outputs
% J is JSON-compatible data, including explicit tags where needed for type,
% shape or exceptional components. Pass J to JSONENCODE, not the original
% possibly complex value.
%
% Developer example
%   value = struct('root',1+2i,'bound',Inf);
%   J = qellipsoid.internal.jsonSafe(value);
%   restored = qellipsoid.internal.jsonRestore(jsondecode(jsonencode(J)));
%   assert(isequaln(restored,value));
%
% See also export_qellipsoid_results, qellipsoid.internal.jsonRestore.
J=convert(value,'R');
end

function out=convert(x,path)
if isnumeric(x)
    if ~any(strcmp(class(x),{'double','single','int8','uint8','int16','uint16','int32','uint32','int64','uint64'}))
        unsupported(x,path);
    end
    exceptional=~isa(x,'double')||~isreal(x)||issparse(x)||isempty(x)||ndims(x)>2||...
        any(~isfinite(x(:)))||any(x(:)~=fix(x(:)))||any(abs(x(:))>flintmax);
    if ~exceptional,out=x;return;end
    out=struct('schema','qellipsoid.json.numeric.1','matlabClass',class(x),...
        'size',double(size(x)),'isComplex',~isreal(x),'isSparse',issparse(x));
    if isinteger(x)
        out.encoding='hex-integer';
        out.hex=integerHex(x);
    else
        out.encoding='decimal-components';
        out.real=componentPayload(full(real(x(:))).');
        if ~isreal(x),out.imag=componentPayload(full(imag(x(:))).');end
    end
elseif islogical(x)
    if ~isscalar(x)||issparse(x)
        out=struct('schema','qellipsoid.json.numeric.1','matlabClass','logical',...
            'size',double(size(x)),'isComplex',false,'isSparse',issparse(x),...
            'encoding','split-components','real',double(full(x(:))).');
    else,out=x;end
elseif isstruct(x)
    names=fieldnames(x);
    if isscalar(x)
        out=x;
        for k=1:numel(names)
            name=names{k};out.(name)=convert(x.(name),[path '.' name]);
        end
    else
        entries=cell(1,numel(x));
        for j=1:numel(x),entries{j}=struct('value',convert(x(j),sprintf('%s(%d)',path,j)));end
        out=struct('schema','qellipsoid.json.struct-array.1','size',double(size(x)),...
            'fields',{names},'items',{entries});
    end
elseif iscell(x)
    entries=cell(1,numel(x));
    for j=1:numel(x),entries{j}=struct('value',convert(x{j},sprintf('%s{%d}',path,j)));end
    out=struct('schema','qellipsoid.json.cell.1','size',double(size(x)),'items',{entries});
elseif ischar(x)||isstring(x)
    out=x;
else
    unsupported(x,path);
end
end

function out=componentPayload(x)
values=cell(1,numel(x));
for k=1:numel(x)
    if isnan(x(k)),values{k}='NaN';
    elseif x(k)==Inf,values{k}='+Inf';
    elseif x(k)==-Inf,values{k}='-Inf';
    else,values{k}=sprintf('%.17g',double(x(k)));end
end
out=values;
end

function cells=integerHex(x)
switch class(x)
    case {'uint8','int8'},unsigned='uint8';digits=2;
    case {'uint16','int16'},unsigned='uint16';digits=4;
    case {'uint32','int32'},unsigned='uint32';digits=8;
    otherwise,unsigned='uint64';digits=16;
end
u=typecast(x(:),unsigned);cells=cell(1,numel(u));alphabet='0123456789abcdef';
mask=cast(15,unsigned);
for j=1:numel(u)
    s=repmat('0',1,digits);
    for k=1:digits
        digit=bitand(bitshift(u(j),-4*(digits-k)),mask);
        s(k)=alphabet(double(digit)+1);
    end
    cells{j}=s;
end
end

function unsupported(x,path)
error('qellipsoid:jsonSafe:UnsupportedType',...
    'Cannot export %s at %s. Expected report structs, cells, numeric/logical arrays or text.',class(x),path);
end
