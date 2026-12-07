% P08 Portable family data and validated reconstruction.
%
%    Syntax
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P08.m'))
%
%    Inputs and options
%    A script with no arguments. Run qellipsoid_setup first.
%    Uses ordinary data; public qstab is not needed for this script. It defines its own model and
%    does not need variables created by another manual example.
%
%    Outputs and side effects
%    Leaves F, familyData, P and Info. familyData retains the complete
%    family definition; it is suitable for MATLAB SAVE/LOAD.
%    Like other scripts, it can replace same-named caller variables.
%
%    Example
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P08.m'));
%      Info.cost
%     assert(Info.admissible)
%
%    See also qellipsoid.family, qellipsoid.member, qellipsoid_doc.

F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
    'Weight',[2 .25;.25 1],'Radius',.25, ...
    'ParameterNames',{'calibration','offset'});
familyData = F;
% Use SAVE('family.mat','familyData') for persistence.
% Subsequent calls validate the complete definition and reject edited caches.
[P,Info] = qellipsoid.member(familyData,[.1;-.05]);
assert(abs(Info.cost-sqrt(.02))<1e-12);
disp(P);
