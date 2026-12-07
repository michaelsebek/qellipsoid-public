function report = test_reconstruction_details
%TEST_RECONSTRUCTION_DETAILS Focused deterministic reconstruction regression.
%   REPORT = test_reconstruction_details checks degrees 0:4, off-node
%   reconstruction, normalized endpoints, independent consistency counts,
%   supplied PSD lifts, observation-error bounds, the literal article table,
%   and invalid-data handling. Put qellipsoid_public and this tests folder
%   on the MATLAB path before calling. No qstab dependency is needed.
%   The caller's RNG state is restored, including after a failed assertion.
%
% Syntax
%   report = test_reconstruction_details()
%
% Inputs and options
% No inputs or name/value options. The tests folder must be on the path.
%
% Outputs
% report.passed is true after all assertions; ranks, independentChecks and
% coefficientNullities give the five tested degrees. forwardComparisons,
% noiseComparisons and worstRelativeReconstructionError summarize the
% numerical checks. A failed assertion raises an error. Prints a summary.
%
% Example
%   root = fileparts(which('qellipsoid_setup'));
%   addpath(fullfile(root,'tests'));
%   report = test_reconstruction_details();
%   assert(report.passed);
%
% See also test_qellipsoid, qellipsoid.recover, qellipsoid.shape.
timer=tic;oldRng=rng;cleanup=onCleanup(@() rng(oldRng)); %#ok<NASGU>
rng(314159,'twister');worst=0;forwardCount=0;noiseCount=0;
ranks=zeros(1,5);redundancy=zeros(1,5);nullities=zeros(1,5);
for m=0:4
    n=m+1;p=1;
    for k=1:n,p=conv(p,[1 1]);end
    B=[randn(4*(m+1),m+3);zeros(4,m+3)];
    F=qellipsoid.family(p,'Factor',B);
    [K,D]=qellipsoid.observe(F);
    Z=B(1:4*(m+1),:)*B(1:4*(m+1),:).';
    [S,I]=qellipsoid.recover(D,K,'Lift',Z,'CheckRank',true);
    assert(I.consistent);
    assert(I.consistency.computedRank==I.consistency.expectedRank);
    assert(strcmp(S.physicality,'verifiedFloatingPointLift'));
    ranks(m+1)=I.consistency.computedRank;
    redundancy(m+1)=I.consistency.independentChecks;
    nullities(m+1)=I.consistency.coefficientNullity;
    for w=[0 .12 .7 1.31 7.2]
        for j=1:8
            u=randn(3,1);u=u/norm(u);
            E=qellipsoid.valueellipsoid(F,w,u);
            T=qellipsoid.shape(S,w,u,'Normalized',true);
            T0=E.unitShape/(1+w*w)^m;
            gap=norm(T-T0,'fro')/max(1,norm(T0,'fro'));
            worst=max(worst,gap);forwardCount=forwardCount+1;
            assert(gap<2e-10);
        end
    end
    u=[2;-3;1];u=u/norm(u);
    E=qellipsoid.internal.shapeEvalMatrix(m,pi,u);
    endpoint=qellipsoid.shape(S,Inf,u,'Normalized',true);
    assert(norm(endpoint-E*Z*E.','fro')<2e-10*max(1,norm(Z,'fro')));
    Y=K;
    for k=1:D.siteCount,Y(:,:,k)=Y(:,:,k)/(1+D.frequency(k)^2)^m;end
    [Sn,In]=qellipsoid.recover(D,Y,'Normalized',true);
    assert(In.consistent);
    assert(norm(qellipsoid.shape(Sn,.83,u)-qellipsoid.shape(S,.83,u),'fro') ...
        <1e-9*max(1,norm(Z,'fro')));
    e=1e-4;Ynoise=Y;
    for k=1:D.siteCount
        M=randn(4);M=(M+M')/2;M=M/norm(M,'fro');
        Ynoise(:,:,k)=Ynoise(:,:,k)+e*M;
    end
    [Se,Ie]=qellipsoid.recover(D,Ynoise,'Normalized',true,'NoiseBound',e);
    for k=1:30
        w=tan(rand*pi/2);u=randn(3,1);u=u/norm(u);
        err=norm(qellipsoid.shape(Se,w,u,'Normalized',true) ...
            -qellipsoid.shape(S,w,u,'Normalized',true),'fro');
        assert(err<=Ie.errorBound.delta+1e-9);noiseCount=noiseCount+1;
    end
    if m>0
        Kbad=K;Kbad(1,1,2)=Kbad(1,1,2)+100;
        [Sb,Ib]=qellipsoid.recover(D,Kbad);assert(~Ib.consistent);
        qellipsoid.shape(Sb,.9,[1;0;0]);
        Sp=S;Sp.shellCoefficients(1,1)=Sp.shellCoefficients(1,1)+.1;
        expectError(@() qellipsoid.shape(Sp,1,[1;0;0]),'qellipsoid:shape:Modified');
    end
end
assert(isequal(ranks,[10 35 69 103 137]));
assert(isequal(redundancy,[0 15 21 27 33]));
assert(isequal(nullities,[0 1 9 33 73]));

% The observed matrices here are literal article table entries, independent
% of the coefficient-model evaluation used for the comparison.
X=qellipsoid.example('feedback');
Sf=qellipsoid.recover(X.design,X.observations);
for w=[0 .12 2^(1/3)-1 .83 sqrt(3) 2.71]
    for u=[[1;0;0],[0;1;0],[0;0;1],[-1;0;0],[1;2;-3]/sqrt(14)]
        E=qellipsoid.valueellipsoid(X.family,w,u);
        T=qellipsoid.shape(Sf,w,u);
        gap=norm(T-E.unitShape,'fro')/max(1,norm(E.unitShape,'fro'));
        worst=max(worst,gap);forwardCount=forwardCount+1;
        assert(gap<2e-10);
    end
end
Z=X.family.factor(1:8,:)*X.family.factor(1:8,:).';
[Sl,Il]=qellipsoid.recover(X.design,X.observations,'Lift',Z);
assert(strcmp(Il.physicality,'verifiedFloatingPointLift'));
badZ=Z;badZ(1,1)=-100;
expectError(@() qellipsoid.recover(X.design,X.observations,'Lift',badZ), ...
    'qellipsoid:recover:LiftPSD');
expectError(@() qellipsoid.recover(X.design,X.observations,'Lift',Z+eye(8)), ...
    'qellipsoid:recover:LiftMismatch');
Sp=Sl;Sp.definition.lift(1,1)=-100;
expectError(@() qellipsoid.shape(Sp,1,[1;0;0]),'qellipsoid:recover:LiftPSD');
expectError(@() qellipsoid.shape(Sf,1,[1;1;1]),'qellipsoid:shape:Direction');

% Relative radius propagation uses independently supplied analytic inputs.
X=qellipsoid.example('unitball');[K,D]=qellipsoid.observe(X.family);
S=qellipsoid.recover(D,K,'NoiseBound',1e-3);
[R,J]=qellipsoid.noisebounds(S,[1 1]/sqrt(3),3/4);
assert(norm([R.lower^2 R.upper^2]-[375/1136 375/1114],Inf)<2e-14);
assert(strcmp(R.status,'conditional')&&~R.isCertificate&&~J.assumptionsVerified);
expectError(@() qellipsoid.noisebounds(S,[0 1],S.errorBound.delta), ...
    'qellipsoid:noisebounds:Floor');
expectError(@() qellipsoid.noisebounds(S,[2 1],3/4), ...
    'qellipsoid:noisebounds:RadiusBounds');
R0=qellipsoid.noisebounds(qellipsoid.recover(D,K),struct('lower',0,'upper',Inf),3/4);
assert(R0.lower==0&&isinf(R0.upper));
report=struct('passed',true,'degrees',0:4,'ranks',ranks, ...
    'independentChecks',redundancy,'coefficientNullities',nullities, ...
    'forwardComparisons',forwardCount,'noiseComparisons',noiseCount, ...
    'worstRelativeReconstructionError',worst,'elapsedSeconds',toc(timer));
fprintf('Reconstruction details passed: %d forward and %d noise comparisons; worst relative error %.3g.\n', ...
    forwardCount,noiseCount,worst);
end
function expectError(f,id)
caught=false;
try,f();catch problem,caught=strcmp(problem.identifier,id);end
assert(caught,['Expected error ' id]);
end
