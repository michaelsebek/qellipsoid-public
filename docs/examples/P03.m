% P03 Distinct signed-direction contacts.
%
%    Syntax
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P03.m'))
%
%    Inputs and options
%    A script with no arguments. Run qellipsoid_setup first.
%    Uses ordinary data; public qstab is not needed for this script. It defines its own model and
%    does not need variables created by another manual example.
%
%    Outputs and side effects
%    Leaves F, rhoPlus, rhoMinus, plusInfo and minusInfo. The weighted
%    cost at +i is sqrt(2); zero is unreachable at -i.
%    Like other scripts, it can replace same-named caller variables.
%
%    Example
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P03.m'));
%      [rhoPlus rhoMinus]
%     plusInfo.admissibleAtOperatingRadius
%
%    See also qellipsoid.contact, qellipsoid.valueellipsoid, qellipsoid_doc.

F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
    'Weight',[2 .25;.25 1],'Radius',.25, ...
    'ParameterNames',{'calibration','offset'});
[rhoPlus,plusInfo] = qellipsoid.contact(F,1,[1;0;0]);
[rhoMinus,minusInfo] = qellipsoid.contact(F,1,[-1;0;0]);
assert(abs(rhoPlus-sqrt(2))<1e-10);
assert(isinf(rhoMinus));
disp([rhoPlus rhoMinus]);
