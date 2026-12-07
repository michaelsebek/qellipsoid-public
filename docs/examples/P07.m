% P07 Generic numerical radius and separate named certificate.
%
%    Syntax
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P07.m'))
%
%    Inputs and options
%    A script with no arguments. Run qellipsoid_setup first.
%    Requires public qstab for stability analysis. It defines its own model and
%    does not need variables created by another manual example.
%
%    Outputs and side effects
%    Leaves X, bounds, radiusInfo, analyticBounds and certificateInfo.
%    The general radius result is numerical; the named canonical-template
%    integer-enclosure certificate is retained separately.
%    Like other scripts, it can replace same-named caller variables.
%
%    Example
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P07.m'));
%      radiusInfo.status
%     certificateInfo.rationalBounds
%
%    See also qellipsoid.stabilityradius, qellipsoid.articlecertificate, qellipsoid_doc.

X = qellipsoid.example('unitball');
[bounds,radiusInfo] = qellipsoid.stabilityradius(X.family,'MaxTime',12);
[analyticBounds,certificateInfo] = qellipsoid.articlecertificate('unitball');
disp(bounds);disp(radiusInfo.status);disp(analyticBounds);
assert(~radiusInfo.isCertificate);
assert(certificateInfo.isCertificate);
