function I = qellipsoid_setup()
% QELLIPSOID_SETUP Connect the public package, examples and documentation.
%
%    Syntax
%      installInfo = qellipsoid_setup()
%      qellipsoid_setup
%
%    Inputs and options
%    No arguments or options. Add the package root to the path first, or
%    select it as the Current Folder. Public qstab is installed separately;
%    add its src folder for stabilityradius and robuststable.
%
%    Description
%    Connects this root, examples, docs and (when present) paper for the
%    current session. It does not recursively add docs/examples or
%    examples/paper: use RUN with their full paths to execute those scripts.
%    No custom quaternion or polynomial class is required.
%    Reconnect the package from the existing PUBLIC startup branch after a
%    restart. This function does not edit startup or call SAVEPATH.
%
%    Outputs
%    installInfo is the report from QELLIPSOID_CHECK_INSTALLATION.
%    geometryReady describes the main public geometry entrypoints;
%    stabilityReady describes the public qstab dependency. With no output,
%    the selected root and readiness flags are printed.
%
%    Example (once this function is on the path)
%      installInfo = qellipsoid_setup();
%      assert(installInfo.geometryReady);
%      catalogue = run_qellipsoid_paper();
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P01.m'));
%
%    See also qellipsoid_check_installation, run_qellipsoid_public,
%        run_qellipsoid_paper, qellipsoid_doc.
root=fileparts(mfilename('fullpath'));
addpath(root);
addpath(fullfile(root,'examples'),'-end');
addpath(fullfile(root,'docs'),'-end');
if isfolder(fullfile(root,'paper')),addpath(fullfile(root,'paper'),'-end');end
I=qellipsoid_check_installation();
if nargout==0
    fprintf('qstab Ellipsoids: %s\n',root);
    fprintf('Geometry ready: %d; qstab stability dependency: %d\n',I.geometryReady,I.stabilityReady);
    if ~I.stabilityReady,fprintf('Add the src folder of public qstab before stability analysis.\n');end
end
end
