% P06 Conditional observation-noise bounds with analytic assumptions.
%
%    Syntax
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P06.m'))
%
%    Inputs and options
%    A script with no arguments. Run qellipsoid_setup first.
%    Uses ordinary data; public qstab is not needed for this script. It defines its own model and
%    does not need variables created by another manual example.
%
%    Outputs and side effects
%    Leaves X, K, D, S, noiseReport and noiseInfo. The uniform floor
%    and global nominal radius are supplied analytic inputs, not inferred
%    from the sampled shapes.
%    Like other scripts, it can replace same-named caller variables.
%
%    Example
%      files = qellipsoid_doc;
%      run(fullfile(files.root,'examples','P06.m'));
%      [noiseReport.lower noiseReport.upper]
%     noiseInfo.assumptionsVerified
%
%    See also qellipsoid.noisebounds, qellipsoid.recover, qellipsoid_doc.

X = qellipsoid.example('unitball');
[K,D] = qellipsoid.observe(X.family);
S = qellipsoid.recover(D,K,'NoiseBound',1e-3);
[noiseReport,noiseInfo] = qellipsoid.noisebounds(S,[1 1]/sqrt(3),3/4);
% Global radius and floor are analytic inputs, not inferred from these samples.
disp(noiseReport);
