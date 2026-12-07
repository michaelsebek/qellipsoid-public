% P02 Unit-budget and operating value shapes.
%
%    Syntax
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P02.m'))
%
%    Inputs and options
%    A script with no arguments. Run qellipsoid_setup first.
%    Uses ordinary data; public qstab is not needed for this script. It defines its own model and
%    does not need variables created by another manual example.
%
%    Outputs and side effects
%    Leaves F, V and valueInfo. V.unitShape has unit parameter budget;
%    V.shape equals F.radius^2 times that matrix.
%    Like other scripts, it can replace same-named caller variables.
%
%    Example
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P02.m'));
%      V.unitShape
%     V.shape
%
%    See also qellipsoid.valueellipsoid, qellipsoid.family, qellipsoid_doc.

F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
    'Weight',[2 .25;.25 1],'Radius',.25, ...
    'ParameterNames',{'calibration','offset'});
[V,valueInfo] = qellipsoid.valueellipsoid(F,1,[1;0;0]);
assert(norm(V.shape-F.radius^2*V.unitShape,'fro')<1e-12);
disp(V);disp(valueInfo);
