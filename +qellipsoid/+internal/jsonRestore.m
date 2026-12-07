function value = jsonRestore(J)
%JSONRESTORE Restore qellipsoid tagged numeric/container values after jsondecode.
%   Implementation helper used by package export; not a separate public API.
%   V=jsonRestore(jsondecode(jsonencode(jsonSafe(V)))) restores all tagged
%   complex/nonfinite values, numeric classes and their stored dimensions.
%   Natural integer-valued double arrays keep jsondecode's conventions.
%   The MAT report remains authoritative for untagged vector orientation
%   and MATLAB-specific text representation.
%
% Syntax
%   value = qellipsoid.internal.jsonRestore(J)
%
% Inputs and options
% J is decoded ordinary JSON data produced through jsonSafe. Malformed
% numerical/container tags raise an error. No name/value options.
%
% Outputs
% value restores tagged classes, dimensions and exceptional components.
% Untagged native JSON numbers/text retain JSONDECODE conventions.
%
% Developer example
%   original = [1+2i NaN];
%   J = qellipsoid.internal.jsonSafe(original);
%   value = qellipsoid.internal.jsonRestore(jsondecode(jsonencode(J)));
%   assert(isequaln(value,original));
%
% See also export_qellipsoid_results, qellipsoid.internal.jsonSafe.
value=restore(J,'R');
end

function out=restore(x,path)
if isstruct(x)
    if isscalar(x)&&isfield(x,'schema')&&ischar(x.schema)
        switch x.schema
            case 'qellipsoid.json.numeric.1'
                out=numericValue(x,path);return
            case 'qellipsoid.json.cell.1'
                dims=shapeSize(x,path);count=prod(dims);
                out=cell(dims);
                checkItems(x,count,path);
                for j=1:count,out{j}=restore(itemValue(x.items,j,path),sprintf('%s{%d}',path,j));end
                return
            case 'qellipsoid.json.struct-array.1'
                dims=shapeSize(x,path);count=prod(dims);checkItems(x,count,path);
                if ~isfield(x,'fields'),invalid(path,'Missing struct field names.');end
                names=textList(x.fields,path);
                if isempty(names),base=struct();else,base=cell2struct(cell(numel(names),1),names(:),1);end
                out=repmat(base,dims);
                for j=1:count
                    value=restore(itemValue(x.items,j,path),sprintf('%s(%d)',path,j));
                    if ~isstruct(value)||~isscalar(value)||~isequal(fieldnames(value),names(:))
                        invalid(path,'Struct-array fields do not match the stored names.');
                    end
                    out(j)=value;
                end
                return
        end
    end
    out=x;names=fieldnames(x);
    for j=1:numel(x)
        for k=1:numel(names)
            name=names{k};out(j).(name)=restore(x(j).(name),[path '.' name]);
        end
    end
elseif iscell(x)
    out=cell(size(x));
    for j=1:numel(x),out{j}=restore(x{j},sprintf('%s{%d}',path,j));end
else
    out=x;
end
end

function out=numericValue(x,path)
required={'matlabClass','isComplex','isSparse','encoding'};
if ~all(isfield(x,required)),invalid(path,'Incomplete numeric tag.');end
classes={'double','single','logical','int8','uint8','int16','uint16','int32','uint32','int64','uint64'};
if ~ischar(x.matlabClass)||~any(strcmp(x.matlabClass,classes)),invalid(path,'Unsupported numeric class.');end
dims=shapeSize(x,path);count=prod(dims);
if ~ischar(x.encoding),invalid(path,'Invalid numeric encoding.');end
switch x.encoding
    case 'hex-integer'
        if ~any(strcmp(x.matlabClass,classes(4:end)))||~isfield(x,'hex')||x.isComplex
            invalid(path,'Invalid integer tag.');
        end
        strings=textList(x.hex,path);
        if numel(strings)~=count,invalid(path,'Integer payload length does not match size.');end
        switch x.matlabClass
            case {'uint8','int8'},unsigned='uint8';digits=2;
            case {'uint16','int16'},unsigned='uint16';digits=4;
            case {'uint32','int32'},unsigned='uint32';digits=8;
            otherwise,unsigned='uint64';digits=16;
        end
        values=zeros(count,1,unsigned);
        for j=1:count
            s=strings{j};
            if numel(s)~=digits||any(~ismember(lower(s),'0123456789abcdef'))
                invalid(path,'Malformed integer hexadecimal payload.');
            end
            v=uint64(0);
            for k=1:digits
                digit=find('0123456789abcdef'==lower(s(k)),1)-1;
                v=bitor(bitshift(v,4),uint64(digit));
            end
            values(j)=cast(v,unsigned);
        end
        out=reshape(typecast(values(:),x.matlabClass),dims);
    case {'decimal-components','split-components'}
        if ~any(strcmp(x.matlabClass,classes(1:3)))||~isfield(x,'real')
            invalid(path,'Invalid floating/logical tag.');
        end
        re=readComponents(x.real,count,path);re=cast(re,x.matlabClass);
        if x.isComplex
            if strcmp(x.matlabClass,'logical')||~isfield(x,'imag'),invalid(path,'Missing or invalid imaginary payload.');end
            im=cast(readComponents(x.imag,count,path),x.matlabClass);
            out=reshape(complex(re,im),dims);
        else,out=reshape(re,dims);end
    otherwise
        invalid(path,'Unknown numeric encoding.');
end
if x.isSparse
    if numel(dims)>2,invalid(path,'Sparse arrays must be two-dimensional.');end
    out=sparse(out);
end
end

function values=readComponents(payload,count,path)
if isnumeric(payload)&&isreal(payload)&&all(isfinite(payload(:)))
    values=double(payload(:));
elseif iscell(payload)
    values=zeros(numel(payload),1);
    for k=1:numel(payload)
        z=payload{k};
        if isnumeric(z)&&isreal(z)&&isscalar(z)&&isfinite(z),values(k)=double(z);
        elseif ischar(z)&&strcmp(z,'NaN'),values(k)=NaN;
        elseif ischar(z)&&strcmp(z,'+Inf'),values(k)=Inf;
        elseif ischar(z)&&strcmp(z,'-Inf'),values(k)=-Inf;
        elseif ischar(z)&&~isempty(regexp(z,'^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)([eE][+-]?[0-9]+)?$','once'))
            values(k)=str2double(z);
            if ~isfinite(values(k)),invalid(path,'Nonfinite decimal requires an explicit NaN/Inf token.');end
        else,invalid(path,'Invalid numeric component payload.');end
    end
else
    invalid(path,'Invalid numeric component array.');
end
if numel(values)~=count,invalid(path,'Numeric payload length does not match size.');end
end

function dims=shapeSize(x,path)
if ~isfield(x,'size')||~isnumeric(x.size)||~isreal(x.size)||numel(x.size)<2||...
        any(~isfinite(x.size(:)))||any(x.size(:)<0)||any(x.size(:)~=fix(x.size(:)))
    invalid(path,'Invalid stored dimensions.');
end
dims=double(x.size(:)).';
end

function list=textList(x,path)
if isempty(x),list={};return;end
if ischar(x),list={x};
elseif iscell(x)&&all(cellfun(@ischar,x(:))),list=x(:);
elseif isstring(x),list=cellstr(x(:));
else,invalid(path,'Expected a text array.');end
end

function checkItems(x,count,path)
if ~isfield(x,'items')||numel(x.items)~=count
    invalid(path,'Container payload length does not match size.');
end
end

function value=itemValue(items,j,path)
if iscell(items),entry=items{j};elseif isstruct(items),entry=items(j);
else,invalid(path,'Invalid container payload.');end
if ~isstruct(entry)||~isscalar(entry)||~isfield(entry,'value')
    invalid(path,'Invalid container item wrapper.');
end
value=entry.value;
end

function invalid(path,message)
error('qellipsoid:jsonRestore:InvalidTag','%s at %s',message,path);
end
