% P01 Weighted shared-parameter family and one member.
%
%    Syntax
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P01.m'))
%
%    Inputs and options
%    A script with no arguments. Run qellipsoid_setup first.
%    Uses ordinary data; public qstab is not needed for this script. It defines its own model and
%    does not need variables created by another manual example.
%
%    Outputs and side effects
%    Leaves F, theta, P and memberInfo. The weighted cost is sqrt(.02);
%    P represents .95+.1*i+2.1*s+s^2.
%    Like other scripts, it can replace same-named caller variables.
%
%    Example
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P01.m'));
%      memberInfo.cost
%     assert(memberInfo.admissible)
%
%    See also qellipsoid.family, qellipsoid.member, qellipsoid_doc.

F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
    'Weight',[2 .25;.25 1],'Radius',.25, ...
    'ParameterNames',{'calibration','offset'});
theta = [.10;-.05];
[P,memberInfo] = qellipsoid.member(F,theta);
disp(P);disp(memberInfo.cost);disp(memberInfo.admissible);
assert(abs(memberInfo.cost-sqrt(.02))<1e-12);
