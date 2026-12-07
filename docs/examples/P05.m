% P05 Literal feedback observations and off-node recovery.
%
%    Syntax
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P05.m'))
%
%    Inputs and options
%    A script with no arguments. Run qellipsoid_setup first.
%    Uses ordinary data; public qstab is not needed for this script. It defines its own model and
%    does not need variables created by another manual example.
%
%    Outputs and side effects
%    Leaves X, S, recoveryInfo, V, valueInfo, K and shapeInfo. The
%    assertion compares a recovered off-node shape with direct evaluation.
%    Like other scripts, it can replace same-named caller variables.
%
%    Example
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P05.m'));
%      recoveryInfo.consistent
%     norm(K-V.unitShape,'fro')
%
%    See also qellipsoid.recover, qellipsoid.shape, qellipsoid.observe, qellipsoid_doc.

X = qellipsoid.example('feedback');
[S,recoveryInfo] = qellipsoid.recover(X.design,X.observations);
[V,valueInfo] = qellipsoid.valueellipsoid(X.family,.7,[1;0;0]);
[K,shapeInfo] = qellipsoid.shape(S,.7,[1;0;0]);
assert(norm(K-V.unitShape,'fro')<1e-9);
disp(recoveryInfo);
