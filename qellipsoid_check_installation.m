function I = qellipsoid_check_installation()
% QELLIPSOID_CHECK_INSTALLATION Inspect public installation and dependencies.
%
%   Syntax
%     I = qellipsoid_check_installation()
%
%   Inputs and options
%   No input arguments or name/value options.
%
%   Outputs
%   I is the inspection structure described below.
%
%   Description
%    I=QELLIPSOID_CHECK_INSTALLATION() returns a diagnostic structure.
%    QELLIPSOID_CHECK_INSTALLATION without an output prints the version,
%    package directory and stability-dependency status. There are no inputs
%    or name-value options. Add the package root to the path first.
%
%    I.geometryReady checks the presence of the principal qellipsoid entry
%    points. I.stabilityReady checks public qstab.isstable and qstab.ballradius.
%    I.qstabVersion and I.qstabPath identify the selected qstab installation;
%    I.expectedQstab describes the tested dependency baseline. I.root,
%    I.version and I.isOctave describe this package and runtime.
%
%    I.personalClassesVisible reports whether qpol or mquaternion is visible;
%    I.personalClassPaths lists the resolved constructors. Their presence is
%    reported without removing or changing any path. Use the user's PUBLIC
%    startup for an isolated public acceptance run. This inspection does not
%    construct native objects, run numerical tests, prove compatibility of all
%    dependency functions or verify byte-for-byte package integrity.
%
%    Examples:
%      qellipsoid_setup;
%      I=qellipsoid_check_installation();
%      assert(I.geometryReady && I.stabilityReady);
%      disp(I.qstabPath);
%
%    See also qellipsoid_setup, qellipsoid.about, run_qellipsoid_public,
%        test_qellipsoid, qellipsoid_doc.
root=fileparts(mfilename('fullpath'));
A=qellipsoid.about();
I=struct('root',root,'version',A.version,...
    'geometryReady',false,'stabilityReady',false,'qstabVersion','',...
    'qstabPath','','isOctave',exist('OCTAVE_VERSION','builtin')~=0,...
    'personalClassesVisible',false,'personalClassPaths',{{}});
core={'family','valueellipsoid','contact','design','observe','recover','shape'};
I.geometryReady=true;
for j=1:numel(core)
    if isempty(which(['qellipsoid.' core{j}])),I.geometryReady=false;end
end
I.stabilityReady=~isempty(which('qstab.isstable'))&&~isempty(which('qstab.ballradius'));
I.qstabPath=which('qstab.isstable');
if ~isempty(which('qstab.about'))
    A=qstab.about();if isfield(A,'version'),I.qstabVersion=A.version;end
end
types={'qpol','mquaternion'};
for j=1:numel(types)
    p=which(types{j});
    if ~isempty(p),I.personalClassPaths{end+1}=p;end
end
I.personalClassesVisible=~isempty(I.personalClassPaths);
I.expectedQstab='0.20.0 tested baseline; no internal qstab APIs';
if nargout==0
    fprintf('qellipsoid %s | geometry %d | stability dependency %d\n',I.version,I.geometryReady,I.stabilityReady);
    fprintf('Package: %s\n',I.root);
    if I.stabilityReady,fprintf('qstab %s: %s\n',I.qstabVersion,I.qstabPath);end
    if I.personalClassesVisible,fprintf('Internal classes are visible; use your PUBLIC MATLAB session for public acceptance.\n');end
end
end
