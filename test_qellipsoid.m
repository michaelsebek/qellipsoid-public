function R = test_qellipsoid(varargin)
% TEST_QELLIPSOID Run public regression tests with independent mathematical oracles.
%
%   Syntax
%     R = test_qellipsoid(Name,Value,...)
%
%   Inputs and options
%   No positional arguments. RequireQstab and Verbose are listed below.
%
%   Outputs
%   R contains per-case outcomes, counts and the runtime-specific status.
%
%   Description
%    R=TEST_QELLIPSOID() executes the 44 registered regression cases.
%    R=TEST_QELLIPSOID('RequireQstab',TF,'Verbose',TF) controls dependency
%    requirements and progress output. No report files or figures are written.
%
%    Name-value options and defaults:
%      RequireQstab  true  Require public qstab.isstable and qstab.ballradius.
%                         If false and these are absent, stability cases are
%                         skipped. If present, stability cases still run.
%      Verbose       true  Print one line per case and the final totals.
%    Add this package and its selected public qstab dependency to the path
%    before calling. The suite does not initialize user object classes.
%
%    Coverage includes component inputs, weighted and singular ellipsoids,
%    right-evaluation oracles, original parameter membership, RNG-preserving
%    sampling, tetrahedral observations, reconstruction consistency and lifts,
%    noisy fields, contacts, degree loss, robust decisions and the two exact
%    article-certificate templates. MathWorks quaternion input is optional;
%    its case is skipped when unavailable and in GNU Octave.
%
%    R.cases records group, name, status, seconds, message and numeric details.
%    R.passed, R.failed and R.skipped summarize the cases; R.ok means no case
%    failed, not that none was skipped. R.package, R.runtime and timestamps
%    identify this run. The caller's RNG, path and working directory are
%    preserved. A failure is caught per case so the remaining cases continue.
%
%    R.status distinguishes NATIVE_MATLAB_PUBLIC_OK, geometry-only MATLAB
%    acceptance with stability pending, auxiliary Octave success with native
%    MATLAB pending, and failures. Inspect skipped counts as well as status.
%    The suite does not include article rendering, the full E01--E10 macro or
%    export completeness. Use their separate runners for those checks.
%
%    Examples:
%      R=test_qellipsoid('RequireQstab',true,'Verbose',true);
%      assert(R.ok && R.skipped==0);
%      G=test_qellipsoid('RequireQstab',false,'Verbose',false);
%      disp(G.status); disp(G.skipped);
%
%    See also run_qellipsoid_public, run_qellipsoid_paper,
%        test_qellipsoid_export, test_qellipsoid_json,
%        qellipsoid_check_installation.
o=qellipsoid.internal.options(struct('RequireQstab',true,'Verbose',true),varargin{:});
if ~isscalar(o.RequireQstab)||~isscalar(o.Verbose)
    error('qellipsoid:test:Options','RequireQstab and Verbose must be scalar logical values.');
end
hasQstab=~isempty(which('qstab.isstable'))&&~isempty(which('qstab.ballradius'));
if o.RequireQstab&&~hasQstab,error('qellipsoid:test:MissingQstab','Public qstab.isstable and qstab.ballradius are required.');end
cases={
 'geometry','ordinary component and complex inputs',@t_components;
 'geometry','weighted correlated physical coordinates',@t_weight;
 'geometry','singular covariance and factor equivalence',@t_covariance;
 'geometry','declared grade versus actual degree',@t_grade;
 'geometry','invalid input rejection',@t_invalid;
 'geometry','mutated family cache rejection',@t_mutation;
 'geometry','independent right evaluation oracle',@t_right;
 'geometry','unit shape versus operating radius',@t_radius_scale;
 'geometry','normalization invariance',@t_normalization;
 'geometry','opposite quaternion directions remain distinct',@t_polarization;
 'geometry','rank-one reachable contact',@t_contact;
 'geometry','unreachable and zero-factor contacts',@t_unreachable;
 'geometry','small nonzero factor remains detectable',@t_smallfactor;
 'members','physical member coordinates',@t_member;
 'members','operating budget enforcement',@t_memberoutside;
 'members','reproducible sampling and RNG restoration',@t_sample;
 'reconstruction','tetrahedral design and sample frequencies',@t_design;
 'reconstruction','degree-zero design',@t_designzero;
 'reconstruction','literal article observation table',@t_table;
 'reconstruction','article off-node reconstruction',@t_reconstruction;
 'reconstruction','infinite-frequency normalized endpoint',@t_infinity;
 'reconstruction','independent random degree-zero through four fields',@t_degrees;
 'reconstruction','normalized input equivalence',@t_normalized_input;
 'reconstruction','observation ranks and redundancies',@t_ranks;
 'reconstruction','inconsistent observations are diagnosed',@t_inconsistent;
 'reconstruction','sample PSD does not imply a physical family',@t_physicality;
 'reconstruction','validated coefficient lift',@t_lift;
 'reconstruction','bounded normalized observation noise',@t_noise;
 'reconstruction','conditional propagation of observation uncertainty',@t_noisebounds;
 'reconstruction','boundary-invisible coefficient covariance',@t_invisible;
 'dependency','no private qstab calls',@t_dependencies;
 'stability','full coefficient unit ball',@t_unitball;
 'stability','anisotropic article feedback family',@t_feedback;
 'stability','shape-only conditional radius',@t_shape_radius;
 'stability','leading-coefficient cancellation',@t_degreeloss;
 'stability','nonzero uncertainty with infinite radius',@t_infinite;
 'stability','stable singleton',@t_singleton;
 'stability','correlated isotropic covariance',@t_correlated;
 'stability','admissible feedback counterexample',@t_robust;
 'stability','limited search has no invented lower bound',@t_budget;
 'stability','degree and nominal stability assumptions',@t_assumptions;
 'stability','noisy and inconsistent field assumptions',@t_shape_assumptions;
 'certificate','exact analytic template enclosures',@t_certificate;
 'optional','native MathWorks quaternion input',@t_nativequaternion
};
R=struct();R.package=qellipsoid.about();R.started=datestr(now,30);
isOctave=exist('OCTAVE_VERSION','builtin')~=0;
R.runtime=struct('version',version,'computer',computer,'isOctave',isOctave,...
    'isNativeMATLAB',~isOctave);
if isOctave,R.runtime.name='GNU Octave';else,R.runtime.name='MATLAB';end
R.qstabAvailable=hasQstab;
result=repmat(struct('group','','name','','status','','seconds',0,'message','','details',struct()),size(cases,1),1);
timer=tic;
for j=1:size(cases,1)
    result(j).group=cases{j,1};result(j).name=cases{j,2};watch=tic;
    try
        if strcmp(cases{j,1},'stability')&&~hasQstab
            error('qellipsoid:test:Skipped','Public qstab is not available.');
        end
        result(j).details=cases{j,3}();result(j).status='passed';
    catch problem
        if strcmp(problem.identifier,'qellipsoid:test:Skipped')
            result(j).status='skipped';
        else
            result(j).status='failed';
        end
        result(j).message=[problem.identifier ': ' problem.message];
    end
    result(j).seconds=toc(watch);
    if o.Verbose,fprintf('%-7s %2d/%2d %s (%.2fs)\n',upper(result(j).status),j,size(cases,1),result(j).name,result(j).seconds);
        if ~isempty(result(j).message),fprintf('          %s\n',result(j).message);end
    end
end
R.cases=result;R.elapsed=toc(timer);
R.passed=sum(strcmp({result.status},'passed'));R.failed=sum(strcmp({result.status},'failed'));
R.skipped=sum(strcmp({result.status},'skipped'));R.ok=R.failed==0;R.completed=datestr(now,30);
if isOctave&&R.ok,R.status='AUXILIARY_OCTAVE_OK_NATIVE_MATLAB_PENDING';
elseif isOctave,R.status='AUXILIARY_OCTAVE_FAILED';
elseif R.ok&&hasQstab,R.status='NATIVE_MATLAB_PUBLIC_OK';
elseif R.ok,R.status='NATIVE_MATLAB_GEOMETRY_OK_STABILITY_PENDING';
else,R.status='NATIVE_MATLAB_FAILED';end
if o.Verbose,fprintf('\n%s: %d passed, %d failed, %d skipped.\n',R.status,R.passed,R.failed,R.skipped);end
end

function d=t_components()
F=qellipsoid.family([1+2i 3+4i],{});
near(F.center,[1 3;2 4;0 0;0 0],1e-14);
must(F.degree==1,'Wrong actual degree.');d=struct();
end
function d=t_weight()
C1=[1 2;0 1;1 0;0 -1];C2=[0 1;1 0;0 2;1 1];H=[C1(:) C2(:)];W=[2 .25;.25 1];
F=qellipsoid.family([1 1],{component(C1),component(C2)},'Weight',W);
near(F.factor*F.factor.',H*(W\H.'),1e-13);
near(F.parameterMap.'*W*F.parameterMap,eye(2),1e-13);
d=struct('covarianceResidual',norm(F.factor*F.factor.'-H*(W\H.'),'fro'));
end
function d=t_covariance()
B=reshape(sin(1:24),12,2);F=qellipsoid.family([1 2 1],'Factor',B);
Q=qellipsoid.family([1 2 1],'Shape',B*B.','RepairPSD',true);
E=qellipsoid.valueellipsoid(F,.7,[1;2;3]/sqrt(14));Z=qellipsoid.valueellipsoid(Q,.7,[1;2;3]/sqrt(14));
near(E.unitShape,Z.unitShape,2e-13);must(~Q.hasPhysicalParameters,'A shape does not identify physical parameter coordinates.');d=struct();
end
function d=t_grade()
F=qellipsoid.family([1 2 1],{[1 1]},'Grade',4);
must(F.grade==4&&F.degree==2&&F.uncertaintyDegree==1,'Degree/grade metadata is wrong.');
must(isequal(size(F.center),[4 5]),'Padding has the wrong size.');d=struct();
end
function d=t_invalid()
bad(@()qellipsoid.family([1 1],{1},'Weight',-1));
bad(@()qellipsoid.family([1 1],'Shape',diag([-1 ones(1,7)])));
bad(@()qellipsoid.family([1 1],{1},'Radius',-1));
bad(@()qellipsoid.family([1 1],{1},'Weight',eye(2)));d=struct();
end
function d=t_mutation()
F=qellipsoid.family([1 1],{1});F.factor(1,1)=3;
bad(@()qellipsoid.valueellipsoid(F,1,[1;0;0]));d=struct();
end
function d=t_right()
C=[0 0 0;1 0 0;0 1 0;0 0 1];w=.8;u=[2;-1;3]/sqrt(14);q=[0;w*u];y=zeros(4,1);p=[1;0;0;0];
for k=1:3,y=y+qm(C(:,k),p);p=qm(p,q);end
F=qellipsoid.family(component(C),{});E=qellipsoid.valueellipsoid(F,w,u);
near(E.centerComponents,y,1e-13);d=struct('rightEvaluationResidual',norm(E.centerComponents-y));
end
function d=t_radius_scale()
F=qellipsoid.family([1 1],'Factor',[eye(4);zeros(4)],'Radius',.3);
E=qellipsoid.valueellipsoid(F,.7,[1;0;0]);near(E.unitShape,eye(4),1e-14);near(E.shape,.09*eye(4),1e-14);d=struct();
end
function d=t_normalization()
X=qellipsoid.example('feedback');F=X.family;
E=qellipsoid.valueellipsoid(F,3,[1;0;0]);Z=qellipsoid.valueellipsoid(F,3,[1;0;0],'Normalized',true);
near(Z.centerComponents,E.centerComponents/10,1e-13);near(Z.unitShape,E.unitShape/100,1e-13);
[a,~]=qellipsoid.contact(F,3,[1;0;0]);[b,~]=qellipsoid.contact(F,3,[1;0;0],'Normalized',true);near(a,b,1e-13);
P=qellipsoid.family([1 1],{1},'Grade',20);
[a,~]=qellipsoid.contact(P,1e100,[1;0;0],'Normalized',true);
must(isinf(a),'A padded grade must not create a false zero contact.');d=struct();
end
function d=t_polarization()
X=qellipsoid.example('polarization');
A=qellipsoid.valueellipsoid(X.family,1,[1;0;0]);B=qellipsoid.valueellipsoid(X.family,1,[-1;0;0]);
near(A.unitShape,diag([0 4 0 0]),1e-14);near(B.unitShape,zeros(4),1e-14);d=struct();
end
function d=t_contact()
X=qellipsoid.example('polarization');[r,I]=qellipsoid.contact(X.family,1,[1;0;0]);
near(r,1,1e-13);must(I.reachable&&I.rank==1,'Wrong singular range decision.');
must(I.witnessResidual<1e-12,'Witness does not evaluate to zero.');d=struct('cost',r,'rank',I.rank);
end
function d=t_unreachable()
X=qellipsoid.example('polarization');[r,I]=qellipsoid.contact(X.family,1,[-1;0;0]);
must(isinf(r)&&~I.reachable,'An unreachable right side received a finite pseudoinverse cost.');
F=qellipsoid.family([1 1],'Factor',zeros(8,0));[r,I]=qellipsoid.contact(F,0,[1;0;0]);
must(isinf(r)&&~I.reachable,'Zero generator should not reach nonzero centre.');d=struct();
end
function d=t_smallfactor()
F=qellipsoid.family([1 1],'Factor',1e-12*[eye(4);zeros(4)]);
[r,I]=qellipsoid.contact(F,0,[1;0;0]);near(r,1e12,1e-12);must(I.reachable,'Relative singular-value rank was lost.');d=struct('cost',r);
end
function d=t_member()
F=qellipsoid.family([1 1],{1,1i},'Weight',diag([4 1]));
[P,I]=qellipsoid.member(F,[.25;.5]);
near(P.a,[1.25 1],1e-14);near(P.b,[.5 0],1e-14);
near(I.originalParameters,[.25;.5],1e-14);must(I.admissible,'Member should be admissible.');d=struct();
end
function d=t_memberoutside()
F=qellipsoid.family([1 1],{1});bad(@()qellipsoid.member(F,2));
[~,I]=qellipsoid.member(F,2,'AllowOutside',true);must(~I.admissible,'Outside member was labeled admissible.');d=struct();
end
function d=t_sample()
X=qellipsoid.example('feedback');before=rng;
[P,I]=qellipsoid.sample(X.family,17,'Seed',321,'Boundary',true);after=rng;
must(isequal(before,after),'Sampling changed the caller RNG.');
[Q,J]=qellipsoid.sample(X.family,17,'Seed',321,'Boundary',true);
must(isequal(P,Q)&&isequal(I.originalParameters,J.originalParameters),'Seeded sampling is not reproducible.');
t=I.originalParameters;cost=sum(t.*(X.weight*t),1);
near(cost,X.family.radius^2*ones(1,17),1e-12);d=struct('samples',numel(P),'rngRestored',true);
end

function d=t_design()
D=qellipsoid.design(3);must(numel(D.frequency)==13,'Expected 4m+1 observations.');
U=D.direction(:,2:5);near(mean(U,2),zeros(3,1),1e-14);near(U*U.'/4,eye(3)/3,1e-14);
near(D.frequency(2:4:end),tan(pi*(1:3)/7),1e-14);d=struct('observations',13);
end
function d=t_designzero()
D=qellipsoid.design(0);must(numel(D.frequency)==1&&D.frequency(1)==0,'Degree zero needs only the zero-frequency observation.');
F=qellipsoid.family([1 1],{1});[K,D]=qellipsoid.observe(F,D);
[S,I]=qellipsoid.recover(D,K);must(I.consistent,'Degree-zero field failed.');
near(qellipsoid.shape(S,7,[0;1;0]),K(:,:,1),1e-13);d=struct();
end
function d=t_table()
X=qellipsoid.example('feedback');[K,D]=qellipsoid.observe(X.family,X.design);
near(K,X.observations,1e-13);must(numel(D.frequency)==5,'Feedback requires five observations.');
d=struct('tableResidual',norm(K(:)-X.observations(:)));
end
function d=t_reconstruction()
X=qellipsoid.example('feedback');[S,I]=qellipsoid.recover(X.design,X.observations);
must(I.consistent,'Literal article table is inconsistent.');
must(strcmp(S.physicality,'notChecked'),'Observation reconstruction must not certify coefficient physicality.');
W=[0 .13 2^(1/3)-1 .71 2.1 7];U=[eye(3),-eye(3),[1;2;-2]/3];err=0;
for j=1:numel(W)
    for k=1:size(U,2)
        A=qellipsoid.valueellipsoid(X.family,W(j),U(:,k));
        B=qellipsoid.shape(S,W(j),U(:,k));
        err=max(err,norm(A.unitShape-B,'fro')/max(1,norm(A.unitShape,'fro')));
    end
end
must(err<2e-11,'Off-node reconstruction did not match the direct family.');
d=struct('maxRelativeError',err,'physicality',S.physicality);
end
function d=t_infinity()
X=qellipsoid.example('feedback');S=qellipsoid.recover(X.design,X.observations);u=[1;2;2]/3;
A=qellipsoid.shape(S,Inf,u,'Normalized',true);
M=right(u);near(A,M*diag([1 1 .25 .25])*M.',2e-12);
bad(@()qellipsoid.shape(S,Inf,u));d=struct();
end
function d=t_degrees()
worst=0;
for m=0:4
    n=max(2,m);P=1;for k=1:n,P=conv(P,[1 1]);end
    rows=4*(m+1);B0=reshape(sin((1:rows*(rows+1))*.37),rows,rows+1)+[eye(rows),zeros(rows,1)];
    B=[B0;zeros(4*(n-m),rows+1)];F=qellipsoid.family(P,'Factor',B);
    [K,D]=qellipsoid.observe(F);[S,I]=qellipsoid.recover(D,K);must(I.consistent,'Forward observations should be consistent.');
    W=[0 .07 .4 1.7 8 Inf];U=[eye(3),[2;-1;2]/3];
    for j=1:numel(W)
        for k=1:size(U,2)
            if isinf(W(j)),phi=pi;else,phi=2*atan(W(j));end
            A=normalizedShape(B0,m,phi,U(:,k));Z=qellipsoid.shape(S,W(j),U(:,k),'Normalized',true);
            e=norm(A-Z,'fro')/max(1,norm(A,'fro'));worst=max(worst,e);
            must(e<2e-9,'Reconstruction failed the independent homogeneous-polynomial oracle.');
        end
    end
end
d=struct('degrees',0:4,'maxRelativeError',worst);
end
function d=t_normalized_input()
X=qellipsoid.example('feedback');K=X.observations;
for j=1:size(K,3),K(:,:,j)=K(:,:,j)/(1+X.design.frequency(j)^2);end
A=qellipsoid.recover(X.design,X.observations);B=qellipsoid.recover(X.design,K,'Normalized',true);
near(qellipsoid.shape(A,.37,[1;2;2]/3),qellipsoid.shape(B,.37,[1;2;2]/3),1e-12);d=struct();
end
function d=t_ranks()
v=zeros(3,3);
for m=1:3
    D=qellipsoid.design(m);P=1;for k=1:m,P=conv(P,[1 1]);end
    F=qellipsoid.family(P,'Factor',eye(4*(m+1)));K=qellipsoid.observe(F,D);
    [~,I]=qellipsoid.recover(D,K,'CheckRank',true);
    must(I.consistency.computedRank==34*m+1,'Wrong observation-map rank.');
    must(I.consistency.independentChecks==6*m+9,'Wrong redundancy count.');
    must(I.consistency.coefficientNullity==8*(m-1)^2+1,'Wrong coefficient-shape nullity.');
    v(m,:)=[I.consistency.computedRank,I.consistency.independentChecks,I.consistency.coefficientNullity];
end
d=struct('degrees',[1 2 3],'rankChecksNullity',v);
end
function d=t_inconsistent()
X=qellipsoid.example('feedback');K=X.observations;K(1,2,2)=K(1,2,2)+.1;K(2,1,2)=K(1,2,2);
[~,I]=qellipsoid.recover(X.design,K);must(~I.consistent,'Contradictory samples were not diagnosed.');d=struct('status',I.status);
end
function d=t_physicality()
D=qellipsoid.design(1);v=D.direction(:,2);K=zeros(4,4,5);
for j=1:5,w=D.frequency(j);K(:,:,j)=(1+w*w+3*w*(D.direction(:,j).'*v))*eye(4);end
[S,I]=qellipsoid.recover(D,K);must(I.consistent,'Linear consistency should hold for this deliberately nonphysical field.');
must(strcmp(S.physicality,'notChecked'),'Finite sample PSD must not imply a physical coefficient ellipsoid.');
near(qellipsoid.shape(S,1,-v),-eye(4),1e-12);d=struct('offSampleMinimumEigenvalue',-1,'physicality',S.physicality);
end
function d=t_lift()
X=qellipsoid.example('feedback');B=X.family.factor(1:8,:);
[S,I]=qellipsoid.recover(X.design,X.observations,'Lift',B*B.');
must(I.consistent&&strcmp(S.physicality,'verifiedFloatingPointLift'),'A consistent PSD lift was not recorded.');
bad(@()qellipsoid.recover(X.design,X.observations,'Lift',eye(8)));
bad(@()qellipsoid.recover(X.design,X.observations,'Lift',-eye(8)));d=struct('physicality',S.physicality);
end
function d=t_noise()
X=qellipsoid.example('feedback');K=X.observations;e=1e-4;Z=reshape(cos(1:16),4,4);Z=(Z+Z.')/2;Z=Z/norm(Z,'fro');
for j=1:5,K(:,:,j)=K(:,:,j)/(1+X.design.frequency(j)^2)+(-1)^j*e*Z;end
[S,~]=qellipsoid.recover(X.design,K,'Normalized',true,'NoiseBound',e);
T=qellipsoid.recover(X.design,X.observations);worst=0;U=[eye(3),-eye(3),[1;2;2]/3];
for w=[0 .1 .37 1 4 Inf]
    for j=1:size(U,2)
        A=qellipsoid.shape(S,w,U(:,j),'Normalized',true);B=qellipsoid.shape(T,w,U(:,j),'Normalized',true);
        worst=max(worst,norm(A-B,'fro'));
    end
end
must(worst<=6*e+1e-12,'Theoretical normalized reconstruction error bound was violated at a test point.');
d=struct('normalizedObservationError',e,'testedError',worst,'theoreticalBound',6*e);
end
function d=t_invisible()
S0=eye(8);S1=[eye(4),.4*eye(4);.4*eye(4),eye(4)];
F=qellipsoid.family([1 1],'Shape',S0);G=qellipsoid.family([1 1],'Shape',S1);
for w=[0 .2 1 7]
    for u=[eye(3),[1;2;2]/3]
        A=qellipsoid.valueellipsoid(F,w,u);B=qellipsoid.valueellipsoid(G,w,u);near(A.unitShape,B.unitShape,1e-13);
    end
end
H=[eye(4),eye(4)];near(H*(S1-S0)*H.',.8*eye(4),1e-13);d=struct('differentAtRealArgument',true);
end
function d=t_noisebounds()
X=qellipsoid.example('unitball');[K,D]=qellipsoid.observe(X.family);
S=qellipsoid.recover(D,K,'NoiseBound',1e-3);
[R,I]=qellipsoid.noisebounds(S,[1 1]/sqrt(3),3/4);
near([R.lower^2 R.upper^2],[375/1136 375/1114],1e-13);
must(strcmp(R.status,'conditional')&&~I.assumptionsVerified&&~R.isCertificate,'Conditional noise propagation claimed verified global assumptions.');
bad(@()qellipsoid.noisebounds(S,[1 1]/sqrt(3),I.delta));
d=struct('bounds',[R.lower R.upper],'status',R.status);
end
function d=t_dependencies()
root=fileparts(mfilename('fullpath'));paths=recursiveM(fullfile(root,'+qellipsoid'));
for j=1:numel(paths)
    text=fileread(paths{j});
    must(isempty(regexp(text,'qstab\.internal\.[A-Za-z_][A-Za-z_0-9]*\s*\(','once')),'Private qstab API dependency found.');
end
d=struct('sourceFilesInspected',numel(paths));
end

function d=t_unitball()
X=qellipsoid.example('unitball');
[b,I]=qellipsoid.stabilityradius(X.family,'MaxTime',8,'NumFrequencies',33,'NumDirections',18);
contains(b,1/sqrt(3),3e-5);must(abs(b(2)-1/sqrt(3))<3e-4,'Unit-ball contact was not resolved accurately.');
must(~I.isCertificate,'General numeric result is not an exact certificate.');d=brief(b,I);
end
function d=t_feedback()
X=qellipsoid.example('feedback');
[b,I]=qellipsoid.stabilityradius(X.family,'MaxTime',8,'NumFrequencies',25,'NumDirections',24);
contains(b,X.reference.radius,2e-5);must(abs(b(2)-X.reference.radius)<5e-4,'Article contact was not resolved accurately.');
must(~I.isCertificate,'Generic optimization claimed an exact certificate.');d=brief(b,I);
end
function d=t_shape_radius()
X=qellipsoid.example('feedback');S=qellipsoid.recover(X.design,X.observations);
[b,I]=qellipsoid.stabilityradius(X.nominal,S,'MaxTime',8,'NumFrequencies',25,'NumDirections',24);
contains(b,X.reference.radius,2e-5);must(abs(b(2)-X.reference.radius)<1e-3,'Reconstructed field contact is inaccurate.');
must(I.conditionalOnPhysicalRealizability&&~I.isCertificate,'Shape-only result lost its physicality condition.');d=brief(b,I);
end
function d=t_degreeloss()
X=qellipsoid.example('degreeloss');[b,I]=qellipsoid.stabilityradius(X.family,'MaxTime',3);
contains(b,1,1e-12);near(b(2),1,1e-12);must(strcmp(I.limitingEvent,'degreeLoss'),'Leading cancellation should be a degree-loss event.');d=brief(b,I);
end
function d=t_infinite()
X=qellipsoid.example('infinite');[b,I]=qellipsoid.stabilityradius(X.family,'MaxTime',3);
must(all(isinf(b)),'The first-order pure-imaginary constant perturbation has infinite radius.');d=brief(b,I);
end
function d=t_singleton()
F=qellipsoid.family([1 2 1],'Factor',zeros(12,0));[b,I]=qellipsoid.stabilityradius(F,'MaxTime',3);
must(all(isinf(b)),'A checked stable singleton has infinite radius.');d=brief(b,I);
end
function d=t_correlated()
X=qellipsoid.example('correlated');V=X.V;
f=@(w)abs(1+1i*w-w*w)/sqrt(real([1 1i*w -w*w]*V*[1;-1i*w;-w*w]));
[w,r]=fminbnd(f,0,4,optimset('TolX',1e-12));
[b,I]=qellipsoid.stabilityradius(X.family,'MaxTime',8,'NumFrequencies',33);
contains(b,r,3e-5);must(abs(b(2)-r)<5e-4,'Correlated isotropic contact differs from the independent scalar oracle.');
d=brief(b,I);d.oracleFrequency=w;d.oracleRadius=r;
end
function d=t_robust()
X=qellipsoid.example('feedback');[tf,I]=qellipsoid.robuststable(X.family,'MaxTime',8);
must(tf==0&&strcmp(I.status,'notStable'),'Operating radius 0.68 should admit the feedback boundary contact.');
must(~isempty(I.witness)&&I.witness.cost<=X.family.radius,'Missing admissible physical witness.');d=struct('decision',tf,'status',I.status);
end
function d=t_budget()
X=qellipsoid.example('feedback');
[b,I]=qellipsoid.stabilityradius(X.family,'MaxTime',2,'MaxEvaluations',8,'UseBallBound',false);
must(b(1)==0&&~I.isCertificate,'A finite search budget must not create a positive lower bound from samples.');d=brief(b,I);
end
function d=t_assumptions()
F=qellipsoid.family([1 1],{[0 0 1]});[~,I]=qellipsoid.stabilityradius(F,'MaxTime',1);
must(strcmp(I.status,'assumptionFailed'),'Higher-degree uncertainty should be outside the supported theorem.');
F=qellipsoid.family([-1 1],{1});[~,I]=qellipsoid.stabilityradius(F,'MaxTime',1);
must(strcmp(I.status,'assumptionFailed'),'Unstable nominal should fail the radius assumptions.');d=struct();
end
function d=t_shape_assumptions()
X=qellipsoid.example('feedback');S=qellipsoid.recover(X.design,X.observations,'NoiseBound',1e-4);
[~,I]=qellipsoid.stabilityradius(X.nominal,S,'MaxTime',1);
must(strcmp(I.status,'assumptionFailed'),'Noisy fitted shapes must not be treated as exact input to the radius solver.');
K=X.observations;K(1,2,2)=K(1,2,2)+.1;K(2,1,2)=K(1,2,2);
S=qellipsoid.recover(X.design,K);[~,I]=qellipsoid.stabilityradius(X.nominal,S,'MaxTime',1);
must(strcmp(I.status,'assumptionFailed'),'Linearly inconsistent data must fail the exact-field radius assumptions.');d=struct();
end
function d=t_certificate()
X=qellipsoid.example('feedback');[b,I]=qellipsoid.articlecertificate('feedback',X.family);
contains(b,X.reference.radius,0);must(I.isCertificate&&~I.numericWitnessIsCertificate,'Wrong analytic versus numeric certificate scope.');
must(all(structfun(@(x)logical(x),I.exactChecks)),'An exact integer check failed.');
[b,J]=qellipsoid.articlecertificate('unitball');contains(b,1/sqrt(3),0);
must(J.isCertificate,'Unit-ball theorem certificate is missing.');
F=qellipsoid.family([1 2 1.01],'Factor',X.family.factor);bad(@()qellipsoid.articlecertificate('feedback',F));
d=struct('feedbackBounds',I.bounds,'unitballBounds',J.bounds,'exactIntegerChecks',true);
end
function d=t_nativequaternion()
if exist('OCTAVE_VERSION','builtin')||isempty(which('quaternion'))
    error('qellipsoid:test:Skipped','Native MathWorks quaternion is not installed in this runtime.');
end
P=quaternion([1 1],[0 0],[0 0],[0 0]);G=quaternion(0,1,0,0);
F=qellipsoid.family(P,{G});near(F.center,[1 1;0 0;0 0;0 0],1e-14);
E=qellipsoid.valueellipsoid(F,1,[1;0;0]);near(E.centerComponents,[1;1;0;0],1e-14);d=struct();
end
function d=brief(b,I)
d=struct('bounds',b,'status',I.status,'isCertificate',I.isCertificate);
if isfield(I,'frequency'),d.frequency=I.frequency;end
if isfield(I,'evaluations'),d.evaluations=I.evaluations;end
if isfield(I,'termination'),d.termination=I.termination;end
end
function P=component(C)
P=struct('a',C(1,:),'b',C(2,:),'c',C(3,:),'d',C(4,:));
end
function c=qm(a,b)
c=[a(1)*b(1)-a(2:4).'*b(2:4);a(1)*b(2:4)+b(1)*a(2:4)+cross(a(2:4),b(2:4))];
end
function R=right(u)
R=zeros(4);Q=eye(4);for j=1:4,R(:,j)=qm(Q(:,j),[0;u]);end
end
function K=normalizedShape(B,m,phi,u)
if phi==pi,a=0;b=1;else,a=cos(phi/2);b=sin(phi/2);end
A=zeros(4,size(B,2));p=[1;0;0;0];U=[0;u];
for k=0:m
    M=zeros(4);Q=eye(4);for j=1:4,M(:,j)=qm(Q(:,j),p);end
    A=A+a^(m-k)*b^k*M*B(4*k+(1:4),:);p=qm(p,U);
end
K=A*A.';
end
function near(a,b,tol)
must(isequal(size(a),size(b)),'Compared arrays have different dimensions.');
must(all(isfinite(a(:)))&&all(isfinite(b(:))),'Unexpected nonfinite comparison.');
must(norm(a(:)-b(:))<=tol*max(1,norm(b(:))),'Numerical equality tolerance exceeded.');
end
function contains(b,r,tol)
must(isnumeric(b)&&numel(b)==2&&b(1)<=b(2),'Invalid radius enclosure.');
must(b(1)<=r+tol&&b(2)>=r-tol,'Known reference radius is outside the returned enclosure.');
end
function must(tf,message)
if ~all(tf(:)),error('qellipsoid:test:Failure','%s',message);end
end
function bad(f)
threw=false;try,f();catch,threw=true;end
must(threw,'Expected invalid input to be rejected.');
end
function paths=recursiveM(folder)
listing=dir(folder);paths={};
for j=1:numel(listing)
    if listing(j).isdir
        if ~any(strcmp(listing(j).name,{'.','..'}))
            paths=[paths,recursiveM(fullfile(folder,listing(j).name))]; %#ok<AGROW>
        end
    else
        [~,~,ext]=fileparts(listing(j).name);
        if strcmpi(ext,'.m'),paths{end+1}=fullfile(folder,listing(j).name);end %#ok<AGROW>
    end
end
end
