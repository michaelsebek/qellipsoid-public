function files = qellipsoid_doc(format)
%QELLIPSOID_DOC Open the complete offline qellipsoid public documentation.
%
%   Syntax
%     qellipsoid_doc
%     qellipsoid_doc('pdf')
%     files = qellipsoid_doc(format)
%
%   Description
%   A call without an output opens the chosen manual in the system viewer.
%   A call with an output returns ordinary paths WITHOUT opening a viewer.
%   No setup, numerical analysis, custom-help indexing or path change runs.
%
%   Input
%   format is 'html' (default) or 'pdf', case-insensitive, supplied as a
%   character row or scalar string. No other options are supported.
%
%   Output
%   files.root is the documentation directory; files.packageRoot is the
%   installation root, and files.html, files.pdf and files.source identify
%   the HTML, PDF and editable Markdown editions. files.selected follows
%   format. The selected file must exist in the installed distribution.
%
%   Examples
%     files = qellipsoid_doc;
%     assert(isfile(files.pdf));
%     qellipsoid_doc('pdf')
%
%   See also help, doc, web, builddocsearchdb.
narginchk(0,1);
if nargin<1,format='html';end
if ~((ischar(format)&&isrow(format))||(isstring(format)&&isscalar(format)))
    error('qellipsoid:DocumentationFormat','Format must be html or pdf.');
end
format=lower(char(format));
if ~any(strcmp(format,{'html','pdf'}))
    error('qellipsoid:DocumentationFormat','Format must be html or pdf.');
end
packageRoot=fileparts(mfilename('fullpath'));docRoot=fullfile(packageRoot,'docs');
files=struct('packageRoot',packageRoot,'root',docRoot, ...
    'html',fullfile(docRoot,'index.html'), ...
    'pdf',fullfile(docRoot,'qellipsoid_manual.pdf'), ...
    'source',fullfile(docRoot,'MANUAL.md'),'selected','');
files.selected=files.(format);
if ~isfile(files.selected)
    error('qellipsoid:DocumentationMissing', ...
        'Documentation file is missing: %s. Install the complete ZIP.',files.selected);
end
if nargout==0
    if strcmp(format,'pdf')&&ispc
        winopen(files.selected);
    else
        web(files.selected,'-browser');
    end
    clear files
end
end
