% P04 Reproducible parameter sampling and RNG restoration.
%
%    Syntax
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P04.m'))
%
%    Inputs and options
%    A script with no arguments. Run qellipsoid_setup first.
%    Uses ordinary data; public qstab is not needed for this script. It defines its own model and
%    does not need variables created by another manual example.
%
%    Outputs and side effects
%    Leaves F, rngBefore, P, P2, sampleInfo and sampleInfo2. Two calls
%    with Seed=7 give identical parameter columns and restore the caller RNG.
%    Like other scripts, it can replace same-named caller variables.
%
%    Example
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P04.m'));
%      P{1}
%     sampleInfo.whitenedParameters(:,1)
%
%    See also qellipsoid.sample, qellipsoid.member, qellipsoid_doc.

F = qellipsoid.family([1 2 1],{[1i 1],1}, ...
    'Weight',[2 .25;.25 1],'Radius',.25, ...
    'ParameterNames',{'calibration','offset'});
rngBefore = rng;
[P,sampleInfo] = qellipsoid.sample(F,20,'Seed',7);
assert(isequal(rng,rngBefore));
[P2,sampleInfo2] = qellipsoid.sample(F,20,'Seed',7);
assert(isequal(sampleInfo.whitenedParameters,sampleInfo2.whitenedParameters));
disp(P{1});
