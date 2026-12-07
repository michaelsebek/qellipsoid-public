function [R,Objects]=qellipsoid_paper_impl(mode,root,selection,varargin)
%QELLIPSOID_PAPER_IMPL Private shared implementation of the article launcher.
% This identical file is distributed in each package's private directory.
% Public entrypoints document the complete interface. All helpers below use
% public qellipsoid APIs; independent Hamilton arithmetic supplies oracles.
%
% Syntax (private)
%   [R,Objects] = qellipsoid_paper_impl(mode,root,selection,Name,Value,...)
%
% Inputs and options
% mode is 'public' or 'internal'; root is the owning package folder.
% selection is the catalogue request or validated article case selection.
% The public launchers document output, plot, export and search options.
%
% Outputs
% R is the catalogue or ordinary paper report. Objects is empty in public
% mode; internal mode can return separately constructed native views.
% Run mode can write checkpoint/report files as requested by its options.
%
% Example through the supported public entrypoint
%   R = run_qellipsoid_paper('E01','Plots',false,'Export',false);
%   assert(R.ok);
%
% See also run_qellipsoid_paper, export_qellipsoid_paper_results.
catalogue=caseCatalogue();Objects=struct('id',{},'families',{},'nominals',{},'generators',{});
if textScalar(selection)&&any(strcmpi(char(selection),{'list','catalogue'}))
    if ~isempty(varargin),error('qellipsoid:paper:Options','The catalogue takes no options.');end
    R=catalogue;
    for k=1:numel(R),fprintf('%s  %s\n',R(k).id,R(k).title);end
    return
end
o=options(varargin{:});indices=selectCases(selection,catalogue);
if o.Plots&&~o.Export,error('qellipsoid:paper:Options','Plots=true requires Export=true.');end
if isempty(o.OutputDir)
    if strcmp(mode,'internal'),stem='qellipsoid_toolbox_paper_results';else,stem='qellipsoid_paper_results';end
    o.OutputDir=fullfile(root,stem);
    if isfolder(o.OutputDir)||isfile([o.OutputDir '.zip'])||isfolder([o.OutputDir '.zip'])
        base=[o.OutputDir '_' datestr(now,'yyyymmdd_HHMMSS')];o.OutputDir=base;counter=1;
        while isfolder(o.OutputDir)||isfile([o.OutputDir '.zip'])||isfolder([o.OutputDir '.zip'])
            o.OutputDir=sprintf('%s_%02d',base,counter);counter=counter+1;
        end
    end
end
if o.Export
    if isfolder(o.OutputDir)
        entries=dir(o.OutputDir);names={entries.name};
        if any(~ismember(names,{'.','..'}))
            error('qellipsoid:paper:ExistingOutput','OutputDir is not empty. Choose a new directory: %s',o.OutputDir);
        end
    else
        [ok,msg]=mkdir(o.OutputDir);if ~ok,error('qellipsoid:paper:Output','%s',msg);end
    end
    [ok,attr]=fileattrib(o.OutputDir);if ok,o.OutputDir=attr.Name;end
    if isfile([o.OutputDir '.zip'])||isfolder([o.OutputDir '.zip']),error('qellipsoid:paper:ExistingOutput','Results ZIP already exists. Choose a new OutputDir.');end
end
isOctave=exist('OCTAVE_VERSION','builtin')~=0;
R=struct('schema','qellipsoid.paper-run.1','mode',mode,'package',qellipsoid.about(), ...
    'source',articleSource(),'runtime',struct('name',version,'computer',computer, ...
    'isOctave',isOctave,'isNativeMATLAB',~isOctave), ...
    'options',o,'startedAt',datestr(now,30),'cases',[], ...
    'numericChecksPassed',false,'requestedPlotsPassed',false,'ok',false, ...
    'nativeAcceptance',false,'nativeChecks',struct('passed',0,'failed',0,'skipped',0), ...
    'status','RUNNING','files',struct('mat','','json','','text','','zip','', ...
    'csv',{{}},'plots',{{}}));
if strcmp(mode,'internal'),R.internalPackage=qellipsoidtbx.about();end
R.sourceManifest=sourceManifest(root,'package',mode);
R.selectedCoreManifest=sourceManifest(root,'core',mode);
R.dependenciesBefore=sourceManifest(root,'dependencies',mode);
start=tic;result=repmat(blankCase(),1,numel(indices));
for j=1:numel(indices)
    n=indices(j);C=blankCase();C.id=catalogue(n).id;C.title=catalogue(n).title;C.source=catalogue(n).source;
    timer=tic;
    try
        C=evaluateCase(n,C,o);C.numericChecksPassed=allChecks(C.checks);
        C.status='passed';if ~C.numericChecksPassed,C.status='failed';end
    catch ex
        C.numericChecksPassed=false;C.status='failed';C.error=struct('identifier',ex.identifier,'message',ex.message);
    end
    if C.numericChecksPassed&&strcmp(mode,'internal')
        [nativeSummary,nativeObjects]=nativeViews(C,isOctave);
        C.native=nativeSummary;
        Objects(end+1)=nativeObjects; %#ok<AGROW>
    end
    if o.Plots&&C.numericChecksPassed
        try
            C.plotFiles=makePlot(n,C,o.OutputDir);C.plotStatus='created';
            if isempty(C.plotFiles),C.plotStatus='notApplicable';end
        catch ex
            C.plotStatus='failed';C.plotMessage=ex.message;
        end
    end
    C.ok=C.numericChecksPassed&&~strcmp(C.plotStatus,'failed')&&C.native.failed==0;
    if ~C.ok,C.status='failed';end
    C.elapsed=toc(timer);result(j)=C;
    if o.Verbose,fprintf('%s  %s  %s (%.2fs)\n',upper(C.status),C.id,C.title,C.elapsed);end
end
R.cases=result;R.numericChecksPassed=all([result.numericChecksPassed]);
R.requestedPlotsPassed=~any(strcmp({result.plotStatus},'failed'));
R.nativeChecks=struct('passed',sum(arrayfun(@(c)c.native.passed,result)), ...
    'failed',sum(arrayfun(@(c)c.native.failed,result)), ...
    'skipped',sum(arrayfun(@(c)c.native.skipped,result)));
R.dependenciesAfter=sourceManifest(root,'dependencies',mode);
R.dependencySourcesUnchanged=isequal(R.dependenciesBefore,R.dependenciesAfter);
R.sourceIdentityComplete=all(strcmp({R.sourceManifest.hashStatus},'computed'))&& ...
    all(strcmp({R.selectedCoreManifest.hashStatus},'computed'))&&all(strcmp({R.dependenciesBefore.hashStatus},'computed'));
R.ok=all([result.ok])&&R.dependencySourcesUnchanged;R.completedAt=datestr(now,30);R.elapsed=toc(start);
R.nativeAcceptance=~isOctave&&R.ok&&R.sourceIdentityComplete;
if isOctave
    if R.ok,R.status='AUXILIARY_OCTAVE_PAPER_OK_NATIVE_PENDING';else,R.status='AUXILIARY_OCTAVE_PAPER_FAILED';end
elseif R.ok,R.status='NATIVE_MATLAB_PAPER_OK';else,R.status='NATIVE_MATLAB_PAPER_FAILED';end
R.summary=struct('selected',numel(result),'passed',sum([result.ok]),'failed',sum(~[result.ok]), ...
    'allArticleCasesSelected',all(ismember(1:10,indices)), ...
    'totalScalarChecks',sum(arrayfun(@(c)numel(fieldnames(c.checks)),result)));
if o.Export,R=exportRun(R);else,R.export=struct('ok',true,'status','NOT_REQUESTED','message','');end
if o.Verbose
    fprintf('%s: %d passed, %d failed. Export: %s\n',R.status,R.summary.passed,R.summary.failed,R.export.status);
    if o.Export,fprintf('Results ZIP: %s\n',R.files.zip);end
end
end

function C=blankCase()
C=struct('id','','title','','source','','referenceKind','Analytic manuscript identities evaluated in double precision; separate computed data.', ...
    'status','notRun','ok',false,'numericChecksPassed',false,'checks',struct(), ...
    'data',struct(),'families',{{}},'table',[],'columns',{{}},'interpretation','', ...
    'error',struct('identifier','','message',''),'elapsed',0,'plotFiles',{{}}, ...
    'plotStatus','notRequested','plotMessage','', ...
    'native',struct('passed',0,'failed',0,'skipped',0,'checks',{{}},'message',''));
end

function C=evaluateCase(n,C,o)
switch n
    case 1
        F=qellipsoid.family([1 2 1],{[1i 1]},'Radius',1);
        Eplus=qellipsoid.valueellipsoid(F,1,[1;0;0]);Eminus=qellipsoid.valueellipsoid(F,1,[-1;0;0]);
        [cp,Ip]=qellipsoid.contact(F,1,[1;0;0]);[cm,Im]=qellipsoid.contact(F,1,[-1;0;0]);
        t=[-1;0;1];table=zeros(3,9);
        for k=1:3
            [~,M]=qellipsoid.member(F,t(k));
            vp=rightEval(M.coefficientComponents,[0;1;0;0]);vm=rightEval(M.coefficientComponents,[0;-1;0;0]);
            table(k,:)=[t(k),vp.',vm.'];
        end
        C.checks=struct('positiveShape',near(Eplus.unitShape,diag([0 4 0 0]),1e-12), ...
            'negativeShape',near(Eminus.unitShape,zeros(4),1e-12), ...
            'positiveCentre',near(Eplus.centerComponents,[0;2;0;0],1e-12), ...
            'negativeCentre',near(Eminus.centerComponents,[0;-2;0;0],1e-12), ...
            'reachableCost',abs(cp-1)<1e-12&&Ip.reachable, ...
            'unreachableIsInfinite',isinf(cm)&&~Im.reachable&&isempty(Im.witness), ...
            'originalParameter',abs(Ip.originalParameters+1)<1e-12, ...
            'leftHamiltonChannelMap',near(leftMatrix([0;1;0;0])*[1;2;3;4],[-2;1;-4;3],1e-12), ...
            'singularContactInequality',min(eig(cp^2*Eplus.unitShape-Eplus.centerComponents*Eplus.centerComponents.'))>-1e-12, ...
            'directMembers',near(table(:,2:5),[zeros(3,1),2*(1+t),zeros(3,2)],1e-12)&& ...
            near(table(:,6:9),repmat([0 -2 0 0],3,1),1e-12));
        C.data=struct('family',F,'positiveValue',Eplus,'negativeValue',Eminus, ...
            'positiveCost',cp,'negativeCost',cm,'positiveContact',Ip,'negativeContact',Im);
        C.families={F};C.table=table;C.columns={'theta','plus_real','plus_i','plus_j','plus_k','minus_real','minus_i','minus_j','minus_k'};
        C.interpretation='The same real parameter produces a segment at +i and a fixed nonzero point at -i. Antipodes are distinct tests; a bare pseudoinverse would give a false finite cost for the unreachable point.';
    case 2
        X=qellipsoid.example('unitball');F=X.family;omega=linspace(0,3,121).';J=zeros(size(omega));shapeError=0;directionError=0;
        U=[eye(3),-eye(3),[1;2;-2]/3];
        for k=1:numel(omega)
            E=qellipsoid.valueellipsoid(F,omega(k),U(:,1));
            w=1+omega(k)^2+omega(k)^4;shapeError=max(shapeError,norm(E.unitShape-w*eye(4),'fro'));
            J(k)=qellipsoid.contact(F,omega(k),U(:,1))^2;
        end
        for k=1:size(U,2),directionError=max(directionError,abs(qellipsoid.contact(F,1,U(:,k))^2-1/3));end
        formula=(1-omega.^2+omega.^4)./(1+omega.^2+omega.^4);
        identityError=max(abs(formula-1/3-2*(omega.^2-1).^2./(3*(1+omega.^2+omega.^4))));
        [bounds,info]=qellipsoid.stabilityradius(F,'MaxTime',o.MaxTime);
        [analyticBounds,certificate]=qellipsoid.articlecertificate('unitball',F);
        lead=F.factor(9:12,:);xi=-pinv(lead)*F.center(:,3);leadCost=norm(xi);
        C.checks=struct('isotropicShapes',shapeError<1e-10,'costFormula',max(abs(J-formula))<1e-10, ...
            'everyTestDirection',directionError<1e-10,'minimumIdentity',identityError<1e-12, ...
            'computedBracket',bounds(1)<=1/sqrt(3)+1e-8&&bounds(2)>=1/sqrt(3)-1e-8&&abs(bounds(2)-1/sqrt(3))<1e-3, ...
            'analyticEnclosure',certificate.isCertificate&&analyticBounds(1)<1/sqrt(3)&&analyticBounds(2)>1/sqrt(3), ...
            'leadingCancellation',abs(leadCost-1)<1e-12&&norm(lead*xi+F.center(:,3))<1e-12);
        C.data=struct('family',F,'radiusBounds',bounds,'radiusInfo',info,'analyticBounds',analyticBounds, ...
            'certificate',certificate,'leadingCancellationCost',leadCost,'referenceRadiusSquared',1/3, ...
            'referenceFrequency',1,'shapeError',shapeError,'directionError',directionError);
        C.families={F};C.table=[omega,J,formula];C.columns={'omega','computed_squared_cost','formula_squared_cost'};
        C.interpretation='The identity J-1/3=2*(omega^2-1)^2/(3*(1+omega^2+omega^4)) proves the global reference minimum. The sampled curve and general numerical bracket are separate evidence. Leading cancellation costs 1 and is not the first event.';
    case 3
        tau=[-.75;0;.75];U=[eye(3),-eye(3),[1;2;-2]/3];omega=[0,.17,1,3.8,11];
        families=cell(1,3);errors=zeros(3,1);table=zeros(3,4);realShapes=zeros(4,4,3);observations=cell(1,3);
        for j=1:3
            Sigma=[eye(4),tau(j)*eye(4);tau(j)*eye(4),eye(4)];
            families{j}=qellipsoid.family([1 1],'Shape',Sigma,'Radius',.25);
            for k=1:numel(omega),for l=1:size(U,2)
                E=qellipsoid.valueellipsoid(families{j},omega(k),U(:,l));
                errors(j)=max(errors(j),norm(E.unitShape-(1+omega(k)^2)*eye(4),'fro'));
            end,end
            Ereal=[eye(4),eye(4)];realShapes(:,:,j)=Ereal*Sigma*Ereal.';
            [K,D]=qellipsoid.observe(families{j});observations{j}=K;
            [S,I]=qellipsoid.recover(D,K,'CheckRank',true); %#ok<ASGLU>
            table(j,:)=[tau(j),errors(j),trace(realShapes(:,:,j))/4,qellipsoid.contact(families{j},1,[1;0;0])];
        end
        C.checks=struct('sameBoundary',max(errors)<1e-10, ...
            'sameFiveObservations',near(observations{1},observations{2},1e-10)&&near(observations{2},observations{3},1e-10), ...
            'differentRealArgument',near(reshape(realShapes(1,1,:),3,1),2*(1+tau),1e-12), ...
            'sameContact',max(abs(table(:,4)-1))<1e-10, ...
            'rank35Nullity1',I.consistency.computedRank==35&&I.consistency.coefficientNullity==1);
        C.data=struct('tau',tau,'families',{families},'realArgumentShapes',realShapes,'observations',{observations}, ...
            'lastReconstruction',S,'lastRecoveryInfo',I,'radiusReference',1, ...
            'radiusReason','p=s+1 has |1+omega*u|^2/(1+omega^2)=1, and leading cancellation also costs 1.');
        C.families=families;C.table=table;C.columns={'tau','maximum_boundary_error','real_argument_shape_scale','contact_cost_at_one'};
        C.interpretation='The distinct positive definite coefficient models have exactly the same imaginary-boundary field. The independent real-argument calculation separates them. Recovery identifies the boundary field, not tau or a unique coefficient covariance.';
    case 4
        degrees=0:3;table=zeros(4,6);maxError=0;records=cell(1,4);families=cell(1,4);U=[eye(3),-eye(3),[1;2;-2]/3];
        for j=1:4
            m=degrees(j);N=4*(m+1);B=eye(N)+diag(.125*ones(N-1,1),-1);nominal=zeros(1,m+1);
            for k=0:m,nominal(k+1)=nchoosek(m,k);end
            F=qellipsoid.family(nominal,'Factor',B,'Radius',.2);families{j}=F;
            [K,D]=qellipsoid.observe(F);[S,I]=qellipsoid.recover(D,K,'CheckRank',true,'Lift',B*B.');
            error=0;
            for w=[0,.17,.63,2.4,11,Inf],for k=1:size(U,2)
                actual=qellipsoid.shape(S,w,U(:,k),'Normalized',true);
                A=normalizedFactor(F,w,U(:,k),m);expected=A*A.';
                error=max(error,norm(actual-expected,'fro')/max(1,norm(expected,'fro')));
            end,end
            maxError=max(maxError,error);
            table(j,:)=[m,D.siteCount,I.consistency.computedRank,I.consistency.independentChecks,I.consistency.coefficientNullity,error];
            records{j}=struct('design',D,'recovery',I,'shape',S);
        end
        D=qellipsoid.design(1);T=D.tetrahedron;dots=T.'*T;expected=(4/3)*eye(4)-ones(4)/3;
        V=qellipsoid.valueellipsoid(families{2},.7,[1;2;-2]/3);K=V.unitShape;supports=zeros(10,1);recoveredSupport=zeros(4);q=0;
        for a=1:4,q=q+1;supports(q)=sqrt(K(a,a));recoveredSupport(a,a)=supports(q)^2;end
        for a=1:4,for b=a+1:4,q=q+1;direction=zeros(4,1);direction([a b])=1;supports(q)=sqrt(direction.'*K*direction);v=(supports(q)^2-recoveredSupport(a,a)-recoveredSupport(b,b))/2;recoveredSupport(a,b)=v;recoveredSupport(b,a)=v;end,end
        C.checks=struct('tetrahedralGram',near(dots,expected,1e-12),'zeroMean',norm(sum(T,2))<1e-12, ...
            'secondMoment',near(T*T.'/4,eye(3)/3,1e-12), ...
            'tenHomogeneousSupports',near(recoveredSupport,K,1e-12), ...
            'siteCounts',isequal(table(:,2),[1;5;9;13]), ...
            'observableRanks',isequal(table(:,3),[10;35;69;103]), ...
            'independentConsistencyCounts',isequal(table(:,4),[0;15;21;27]), ...
            'coefficientNullities',isequal(table(:,5),[0;1;9;33]), ...
            'offNodeAndInfiniteEndpoint',maxError<1e-9, ...
            'suppliedLifts',all(cellfun(@(r)strcmp(r.recovery.physicality,'verifiedFloatingPointLift'),records)));
        C.data=struct('records',{records},'tetrahedron',T,'gramMatrix',dots,'maximumRelativeShapeError',maxError, ...
            'tenSupportMeasurements',supports,'supportReconstructedShape',recoveredSupport);
        C.families=families;C.table=table;C.columns={'uncertainty_degree','observation_count','computed_rank','consistency_count','coefficient_nullity','off_node_relative_error'};
        C.interpretation='Each site provides one full 4-by-4 shape. The counts are checked for degrees 0 through 3, including the constant exception. Off-node and normalized infinite values agree with independent Hamilton evaluation. These finite checks illustrate the article theorem; they do not prove its minimality.';
    case 5
        X=qellipsoid.example('unitball');[K,D]=qellipsoid.observe(X.family);
        [S,I]=qellipsoid.recover(D,K,'NoiseBound',1e-3);
        [B,J]=qellipsoid.noisebounds(S,[1 1]/sqrt(3),3/4);
        ratio=J.delta/J.globalFloor;expected=[375/1136,375/1114];actual=[B.lower^2,B.upper^2];
        omega=linspace(0,8,101).';floorIdentity=(1+omega.^2+omega.^4)./(1+omega.^2).^2-3/4-(omega.^2-1).^2./(4*(1+omega.^2).^2);
        C.checks=struct('deltaRatio',abs(ratio-11/1125)<1e-14,'squaredBounds',near(actual,expected,1e-13), ...
            'floorIdentity',max(abs(floorIdentity))<1e-14,'containsReference',B.lower<1/sqrt(3)&&B.upper>1/sqrt(3), ...
            'conditionalStatus',strcmp(B.status,'conditional')&&~B.isCertificate&&~J.assumptionsVerified, ...
            'observationDataConsistent',I.consistent);
        C.data=struct('family',X.family,'recoveredShape',S,'recoveryInfo',I,'noiseBounds',B,'noiseInfo',J, ...
            'referenceSquaredBounds',expected,'referenceFloor',3/4,'referenceRadiusSquared',1/3, ...
            'floorProof','(1+w^2+w^4)/(1+w^2)^2 - 3/4 = (w^2-1)^2/(4*(1+w^2)^2) >= 0.');
        C.families={X.family};C.table=[1e-3,J.delta,3/4,ratio,actual,1/3];
        C.columns={'normalized_error_e','uniform_delta','analytic_global_floor','delta_over_floor','lower_squared_radius','upper_squared_radius','reference_squared_radius'};
        C.interpretation='The data happen to return the nominal field while an external error bound e=1e-3 is declared. The positive floor and rho(C)=1/sqrt(3) are proved analytic inputs. noisebounds does not verify them and does not include floating-point roundoff.';
    case 6
        alpha=[0;.1;.01;.001;.0001];families=cell(1,numel(alpha));table=zeros(numel(alpha),7);contacts=cell(size(families));residuals=zeros(size(alpha));
        base=qellipsoid.family([24 5 5 1],{[12 1 1 0]},'Radius',1);U=[eye(3),-eye(3),[1;2;-2]/3];omega=[0,.1,.7,sqrt(6),5,30];
        for j=1:numel(alpha)
            a=alpha(j);F=qellipsoid.family([24 5 5 1],{[12-a 1 1 0]},'Radius',3);families{j}=F;
            if a==0,theta=1;w=sqrt(6);else,theta=-24/(12-a);w=0;end
            [cost,J]=qellipsoid.contact(F,w,[1;0;0],'Normalized',true);contacts{j}=J;
            [~,M]=qellipsoid.member(F,theta,'AllowOutside',true);
            residuals(j)=norm(rightEval(M.coefficientComponents,[0;w;0;0]));
            error=0;
            for ww=omega,for k=1:size(U,2)
                E=qellipsoid.valueellipsoid(F,ww,U(:,k),'Normalized',true,'NormalizationDegree',3);
                E0=qellipsoid.valueellipsoid(base,ww,U(:,k),'Normalized',true,'NormalizationDegree',3);
                error=max(error,norm(E.unitShape-E0.unitShape,'fro'));
            end,end
            table(j,:)=[a,theta,w,cost,a*(a-4),error,a*(28+a)];
        end
        thetaGrid=linspace(-1.9,1.9,79);formulaError=0;
        for a=alpha.',formulaError=max(formulaError,max(abs((5+thetaGrid).^2-(24+(12-a)*thetaGrid)-((thetaGrid-1).^2+a*thetaGrid))));end
        C.checks=struct('RouthIdentity',formulaError<1e-12,'boundaryResiduals',max(residuals)<1e-10, ...
            'contactCosts',near(table(:,4),abs(table(:,2)),1e-10), ...
            'rankOneAndFixedLeading',all(cellfun(@(F)F.rank==1&&all(F.factor(13:16,:)==0),families)), ...
            'limitingContact',abs(table(1,4)-1)<1e-10&&near([36 6 6 1],conv([6 1],[6 0 1]),1e-12), ...
            'positiveAlphaDiscriminants',all(table(2:end,5)<0), ...
            'constantLossBeforeOtherCoefficients',all(table(2:end,2)>-5), ...
            'uniformShapeComparison',all(table(:,6)<=table(:,7)+1e-12), ...
            'radiusDiscontinuity',table(end,4)>1.99&&table(1,4)<1.01);
        C.data=struct('alpha',alpha,'families',{families},'contacts',{contacts},'boundaryResiduals',residuals, ...
            'referenceRadiusFormula','r(0)=1; r(alpha)=24/(12-alpha) for 0<alpha<1; limit=2.', ...
            'uniformBoundReason','With degree-3 normalization each monomial has magnitude <=1; |g_0|<=14 and |g_alpha-g_0|<=alpha, so ||K_alpha-K_0||_F <= alpha*(28+alpha).');
        C.families=families;C.table=table;C.columns={'alpha','critical_theta','critical_frequency','computed_contact_radius','Routh_discriminant','sampled_shape_difference','analytic_uniform_shape_bound'};
        C.interpretation='The rank-one field converges uniformly but the radius does not: its positive-alpha limit is 2 while r(0)=1. The radius references follow from the real cubic Hurwitz determinant and coefficient signs. No limited generic search is used to infer an infinite radius or to certify absence of the isolated tangency.';
    case 7
        X=qellipsoid.example('feedback');F=X.family;[K,D]=qellipsoid.observe(F);
        [S,I]=qellipsoid.recover(D,X.observations,'CheckRank',true);
        B=F.factor(1:4*(D.degree+1),:);
        [SL,IL]=qellipsoid.recover(D,X.observations,'Lift',B*B.');
        U=[eye(3),-eye(3),[1;2;-2]/3];W=[0,.07,.13,2^(1/3)-1,.71,2.1,7,Inf];error=0;fiveError=0;
        for w=W,for k=1:size(U,2)
            u=U(:,k);A=normalizedFactor(F,w,u,1);direct=A*A.';
            recovered=qellipsoid.shape(S,w,u,'Normalized',true);error=max(error,norm(direct-recovered,'fro')/max(1,norm(direct,'fro')));
            if isfinite(w)
                plus=qellipsoid.shape(S,sqrt(3),u);minus=qellipsoid.shape(S,sqrt(3),-u);K0=X.observations(:,:,1);
                formula=K0+w/(2*sqrt(3))*(plus-minus)+w^2/3*((plus+minus)/2-K0);
                fiveError=max(fiveError,norm(formula-qellipsoid.shape(S,w,u),'fro')/max(1,norm(formula,'fro')));
            end
        end,end
        C.checks=struct('literalTable',near(K,X.observations,1e-12),'offNodeReconstruction',error<1e-10, ...
            'quadraticFivePointFormula',fiveError<1e-10,'observableRank',I.consistency.computedRank==35, ...
            'fifteenConsistencyChecks',I.consistency.independentChecks==15&&I.consistent, ...
            'physicalityNotInvented',strcmp(I.physicality,'notChecked')&&~I.originalCoefficientFamilyRecovered, ...
            'suppliedLiftChecked',strcmp(IL.physicality,'verifiedFloatingPointLift'), ...
            'uncertaintyDegreeOne',F.degree==2&&F.uncertaintyDegree==1&&D.siteCount==5);
        C.data=struct('family',F,'literalTableFourK',X.tableFourK,'observations',X.observations,'design',D, ...
            'recoveredShape',S,'recoveryInfo',I,'liftedShape',SL,'liftInfo',IL, ...
            'maximumOffNodeRelativeError',error,'maximumFivePointFormulaRelativeError',fiveError);
        C.families={F};C.table=[(1:5).',D.frequency.',D.direction.',X.tableFourK];
        C.columns={'site','omega','u_i','u_j','u_k','fourK_00','fourK_01','fourK_02','fourK_03','fourK_11','fourK_12','fourK_13','fourK_22','fourK_23','fourK_33'};
        C.interpretation='The five upper-triangle rows are literal 4K data from Table I. The reconstructed field agrees away from its observation points and at the normalized infinite endpoint. The optional checked lift is the supplied forward model, not an identification of the original calibration gains from the five observations.';
    case 8
        X=qellipsoid.example('feedback');F=X.family;w=X.reference.frequency;lambda=[0;w;0;0];h=lambda+[0;1;0;0];one=[1;0;0;0];
        q=-qm(one+lambda,one+lambda);den=1+h.'*h;eta1=qm(q,conjugate(h))/den;eta2=q/den;theta=[eta1;eta2];
        [cost,contact]=qellipsoid.contact(F,w,[1;0;0]);[P,M]=qellipsoid.member(F,theta);
        residual=norm(rightEval(M.coefficientComponents,lambda));budget=sqrt(theta.'*X.weight*theta);
        [analyticBounds,certificate]=qellipsoid.articlecertificate('feedback',F);
        [decision,robustInfo]=qellipsoid.robuststable(F,'MaxTime',o.MaxTime);
        omega=linspace(0,.6,121).';Ji=zeros(size(omega));Jj=Ji;
        for k=1:numel(omega),Ji(k)=qellipsoid.contact(F,omega(k),[1;0;0])^2;Jj(k)=qellipsoid.contact(F,omega(k),[0;1;0])^2;end
        JiFormula=(1+omega.^2).^2./(1+(1+omega).^2);
        JjFormula=8*(2*omega.^6-omega.^4+16*omega.^2+1)./(4*omega.^4+25*omega.^2+16);
        C.checks=struct('explicitWitnessResidual',residual<1e-10,'gainEquation',norm(qm(eta1,h)+eta2-q)<1e-10, ...
            'physicalGainAgreement',norm(theta-contact.originalParameters)<1e-10, ...
            'referenceCost',abs(cost^2-X.reference.radiusSquared)<1e-10&&abs(budget-cost)<1e-10, ...
            'admissibleOperatingCounterexample',M.admissible&&budget<17/25, ...
            'curveFormulas',max(abs(Ji-JiFormula))<1e-10&&max(abs(Jj-JjFormula))<1e-10, ...
            'sliceExcludesOperatingBudget',17/25<1/sqrt(2)&&abs(qellipsoid.contact(F,0,[0;1;0])-1/sqrt(2))<1e-10, ...
            'analyticEnclosure',certificate.isCertificate&&analyticBounds(1)<cost&&cost<analyticBounds(2), ...
            'computedRobustDecision',isequal(decision,0)&&strcmp(robustInfo.status,'notStable'), ...
            'criticalPointNotObserved',min(abs(X.design.frequency-w))>1e-3&&max(X.design.direction(:,2:end).'*[1;0;0])<1-1e-3);
        C.data=struct('family',F,'reference',X.reference,'criticalCost',cost,'contact',contact, ...
            'explicitGains',theta,'member',P,'memberInfo',M,'explicitWitnessResidual',residual,'gainBudget',budget, ...
            'analyticBounds',analyticBounds,'certificate',certificate,'operatingDecision',decision,'robustInfo',robustInfo, ...
            'sliceReferenceRadius',1/sqrt(2), ...
            'sliceProof','For u=+/-j the squared cost is >=(1+w^2)^2/(2+w^2)>=1/2, attained at w=0.');
        C.families={F};C.table=[omega,Ji,Jj,JiFormula,JjFormula];
        C.columns={'omega','Ji_computed','Jj_computed','Ji_formula','Jj_formula'};
        C.interpretation='The admissible physical gain pair destroys strict stability at r=17/25. The global analytic optimum is sqrt(8-6*cuberoot(2)); the entire prescribed j-slice still has radius 1/sqrt(2). The generic computed decision, explicit witness and analytic proof are stored separately.';
    case 9
        D=qellipsoid.design(1);U=D.tetrahedron;u=U(:,1);v=cross(u,[1;0;0]);v=v/norm(v);e=1e-4;basis=symmetricBasis();
        base=repmat(eye(4),1,1,5);knode=base;kantipode=base;
        Ti=[eye(3)-u*u.',crossMatrix(u)];inputError=zeros(2,4);
        for j=1:4
            uj=U(:,j);Tj=[eye(3)-uj*uj.',crossMatrix(uj)];z=Tj*(Ti.'*v);z=z/norm(z);
            perturb=zeros(4);for k=1:3,perturb=perturb+(e*z(k)/2)*basis(:,:,1+k);end
            knode(:,:,j+1)=eye(4)+perturb;inputError(1,j)=norm(perturb,'fro');
            signValue=1;if j==1,signValue=-1;end
            perturb=signValue*e*eye(4)/2;kantipode(:,:,j+1)=eye(4)+perturb;inputError(2,j)=norm(perturb,'fro');
        end
        [Sn,In]=qellipsoid.recover(D,knode,'Normalized',true,'NoiseBound',e);
        [Sa,Ia]=qellipsoid.recover(D,kantipode,'Normalized',true,'NoiseBound',e);
        nodalGain=norm(qellipsoid.shape(Sn,sqrt(3),u,'Normalized',true)-eye(4),'fro')/e;
        antipodalGain=norm(qellipsoid.shape(Sa,sqrt(3),-u,'Normalized',true)-eye(4),'fro')/e;
        Fstack=[];for j=1:4,uj=U(:,j);Fstack=[Fstack;eye(3)-uj*uj.',crossMatrix(uj)];end %#ok<AGROW>
        C.checks=struct('orthogonalFit',near(Fstack.'*Fstack,(8/3)*eye(6),1e-12), ...
            'perSiteErrorBudget',max(abs(inputError(:)-e))<1e-14, ...
            'sharpNodeGain',abs(nodalGain-1.5)<1e-8,'sharpAntipodeGain',abs(antipodalGain-2)<1e-8, ...
            'PSDObservedMatrices',all(In.inputPSD)&&all(Ia.inputPSD), ...
            'noPhysicalLiftInvented',strcmp(In.physicality,'notChecked')&&strcmp(Ia.physicality,'notChecked'));
        C.data=struct('design',D,'normalizedNodeInputs',knode,'normalizedAntipodeInputs',kantipode, ...
            'nodeRecoveredShape',Sn,'antipodeRecoveredShape',Sa,'nodeRecoveryInfo',In,'antipodeRecoveryInfo',Ia, ...
            'normalizedPerSiteError',e,'observedNodeGain',nodalGain,'observedAntipodeGain',antipodalGain,'tangentGram',Fstack.'*Fstack);
        C.table=[1,nodalGain,1.5,max(inputError(1,:)),In.consistent;2,antipodalGain,2,max(inputError(2,:)),Ia.consistent];
        C.columns={'query_kind_1_node_2_antipode','observed_amplification','analytic_amplification','max_per_site_Frobenius_error','linear_consistency'};
        C.interpretation='Explicit worst-case per-site perturbations attain gains 3/2 at a sampled direction and 2 at its antipode. The tangent least-squares fit can change noisy observations at their nodes. Positive observed matrices and a small error bound do not establish an exact physical coefficient lift.';
    case 10
        degrees=1:4;table=zeros(4,7);records=cell(1,4);allPhysical=true;
        for j=1:4
            m=degrees(j);D=qellipsoid.design(m);M=2*m+1;e=1e-6;
            nodes=2*pi*(-m:m)/M;weights=(ones(size(nodes))+2*sum(cos((1:m).'*(pi-nodes)),1))/M;
            merged=[weights(m+1),weights(m+2:end)+weights(m:-1:1)];
            normalizedScalar=zeros(1,m+1);A=zeros(m+1);
            for k=0:m
                phi=2*pi*k/M;a=cos(phi/2);b=sin(phi/2);
                for d=0:m,A(k+1,d+1)=a^(2*(m-d))*b^(2*d);end
                normalizedScalar(k+1)=sum(A(k+1,:));
            end
            offsets=e*sign(merged(:))/2;alpha=ones(m+1,1)+A\offsets;
            allPhysical=allPhysical&&all(alpha>0);
            K=zeros(4,4,D.siteCount);K(:,:,1)=(normalizedScalar(1)+offsets(1))*eye(4);
            for k=1:m,for d=1:4,K(:,:,1+4*(k-1)+d)=(normalizedScalar(k+1)+offsets(k+1))*eye(4);end,end
            Lift=kron(diag(alpha),eye(4));[S,I]=qellipsoid.recover(D,K,'Normalized',true,'NoiseBound',e,'Lift',Lift);
            endpoint=qellipsoid.shape(S,Inf,[1;0;0],'Normalized',true);gain=norm(endpoint-eye(4),'fro')/e;
            Lambda=(1+2*sum(1./cos(pi*(1:m)/M)))/M;Bm=1+2*sum(1./(2*(1:m)-1));lower=1/M+(4/pi)*sum(1./(2*(1:m)-1));
            table(j,:)=[m,M,Lambda,gain,Bm,lower,min(alpha)];
            records{j}=struct('design',D,'signedCardinalWeights',weights,'mergedEvenWeights',merged, ...
                'positiveDiagonalCoefficientWeights',alpha,'recoveryInfo',I,'shape',S,'endpoint',endpoint);
        end
        C.checks=struct('endpointAmplification',max(abs(table(:,3)-table(:,4)))<1e-7, ...
            'insideSimpleBound',all(table(:,3)<=table(:,5)+1e-12), ...
            'logarithmicLowerFormula',all(table(:,3)>=table(:,6)-1e-12), ...
            'physicalPerturbations',allPhysical&&all(cellfun(@(r)strcmp(r.recoveryInfo.physicality,'verifiedFloatingPointLift'),records)), ...
            'nodeOneConstant',abs(table(1,3)-5/3)<1e-12);
        C.data=struct('records',{records},'normalizedPerSiteError',1e-6, ...
            'referenceFormula','Lambda_m=(1+2*sum(sec(pi*(1:m)/(2*m+1))))/(2*m+1)');
        C.table=table;C.columns={'degree','signed_frequency_nodes','analytic_Lebesgue_factor','observed_endpoint_gain','simple_Bm_bound','harmonic_lower_bound','minimum_lift_diagonal'};
        C.interpretation='Scalar even perturbations of positive coefficient shapes attain the frequency amplification at the infinite endpoint. The exact trigonometric formula is checked for degrees 1 through 4. This demonstrates the frequency factor; it does not claim that every angular-frequency bound is simultaneously sharp for arbitrary data.';
end
end

function [S,O]=nativeViews(C,isOctave)
S=struct('passed',0,'failed',0,'skipped',0,'checks',{{}},'message','');
O=struct('id',C.id,'families',{{}},'nominals',{{}},'generators',{{}});
if isOctave,S.skipped=numel(C.families);S.message='Native qpol views require the initialized MATLAB INTERNAL environment.';return;end
for k=1:numel(C.families)
    try
        E=qellipsoidfamily(C.families{k});[P,G]=native(E);F=data(E);
        Cnative=qstabtbx.polycomponents(P,'Grade',E.Grade);
        valid=isa(E,'qellipsoidfamily')&&isa(P,'qpol')&&near(Cnative,F.center,1e-12);
        if ~valid,error('qellipsoid:paper:NativeRoundTrip','Native nominal coefficient round trip failed.');end
        if numel(G)~=F.parameterDimension,error('qellipsoid:paper:NativeRoundTrip','Native generator count differs from the family dimension.');end
        for j=1:numel(G)
            actual=qstabtbx.polycomponents(G{j},'Grade',E.Grade);
            expected=reshape(F.generator(:,j),4,E.Grade+1);
            if ~isa(G{j},'qpol')||~near(actual,expected,1e-12)
                error('qellipsoid:paper:NativeRoundTrip','Native generator %d coefficient round trip failed.',j);
            end
        end
        O.families{end+1}=E;O.nominals{end+1}=P;O.generators{end+1}=G;
        S.passed=S.passed+1;S.checks{end+1}=sprintf('family %d: qellipsoidfamily, nominal qpol and all %d generators passed',k,numel(G));
    catch ex
        S.failed=S.failed+1;S.checks{end+1}=ex.message;
    end
end
end

function files=makePlot(n,C,folder)
files={};if ~any(n==[1 2 4 6 8]),return;end
f=figure('Visible','off','Color','white','Position',[100 100 900 560]);guard=onCleanup(@()closeIfAlive(f)); %#ok<NASGU>
switch n
    case 1
        plot([0 4],[1 1],'b-','LineWidth',5);hold on;plot(2,1,'bo','MarkerFaceColor','white','MarkerSize',9);
        plot(-2,0,'ro','MarkerFaceColor','r','MarkerSize',9);plot([0 0],[-.35 1.35],'k:');
        set(gca,'YTick',[0 1],'YTickLabel',{'u = -i','u = +i'});axis([-2.6 4.6 -.4 1.4]);grid on;
        xlabel('i component of the right-evaluated quaternion');title('Article Figure 1: a reachable segment and an unreachable point');
    case 2
        plot(C.table(:,1),C.table(:,2),'b-','LineWidth',1.8);hold on;
        plot([C.table(1,1),C.table(end,1)],ones(1,2)/3,'k:');plot(1,1/3,'ko','MarkerFaceColor','k');grid on;
        xlabel('Frequency omega');ylabel('Squared coefficient budget');title('Unit coefficient ball about s^2+s+1');
        legend({'Computed contacts','Analytic minimum 1/3','Attaining frequency 1'},'Location','best');
    case 4
        U=C.data.tetrahedron;for a=1:4,for b=a+1:4,plot3(U(1,[a b]),U(2,[a b]),U(3,[a b]),'b-','LineWidth',1.2);hold on;end,end
        plot3(U(1,:),U(2,:),U(3,:),'bo','MarkerFaceColor','b','MarkerSize',8);
        labels={'+++','+--','-+-','--+'};for a=1:4,text(1.13*U(1,a),1.13*U(2,a),1.13*U(3,a),labels{a});end
        axis equal;grid on;view(35,25);xlabel('i component');ylabel('j component');zlabel('k component');
        title('Article Figure 2: four tetrahedral polarizations');
    case 6
        positive=C.table(2:end,1);plot(positive,C.table(2:end,4),'bo-','LineWidth',1.8);hold on;
        plot(0,1,'ro','MarkerFaceColor','r','MarkerSize',8);plot(0,2,'bo','MarkerFaceColor','white','MarkerSize',8);grid on;
        axis([-.005 .105 .9 2.2]);
        xlabel('alpha');ylabel('Fixed-degree radius');title('Without a positive floor: r(0)=1, but limit r(alpha)=2');
        legend({'alpha > 0','alpha = 0','positive-alpha limit'},'Location','southeast');
    case 8
        plot(C.table(:,1),C.table(:,2),'b-','LineWidth',1.8);hold on;plot(C.table(:,1),C.table(:,3),'r--','LineWidth',1.8);
        plot([0 .6],(17/25)^2*[1 1],'k:','LineWidth',1.3);
        plot(C.data.reference.frequency,C.data.reference.radiusSquared,'ko','MarkerFaceColor','k');grid on;
        axis([0 .6 .422 .75]);
        xlabel('Frequency omega');ylabel('Squared gain cost');title('Article Figure 3: feedback contact curves and operating budget');
        legend({'u = i','u = j','Operating r^2','Analytic optimum'},'Location','northwest');
end
set(f,'PaperUnits','inches','PaperSize',[9 5.6],'PaperPosition',[0 0 9 5.6]);
png=fullfile(folder,[C.id '.png']);pdf=fullfile(folder,[C.id '.pdf']);
print(f,png,'-dpng','-r160');print(f,pdf,'-dpdf');files={png,pdf};
end

function R=exportRun(R)
folder=R.options.OutputDir;R.files.mat=fullfile(folder,'qellipsoid_paper_report.mat');
R.files.json=fullfile(folder,'qellipsoid_paper_report.json');R.files.text=fullfile(folder,'qellipsoid_paper_report.txt');R.files.zip=[folder '.zip'];
R.files.receipt=fullfile(folder,'qellipsoid_paper_export.json');
R.files.csv={};R.files.plots={};
for k=1:numel(R.cases)
    C=R.cases(k);
    if ~isempty(C.table),R.files.csv{end+1}=fullfile(folder,[C.id '.csv']);end
    R.files.plots=[R.files.plots,C.plotFiles]; %#ok<AGROW>
end
% The MAT remains the immutable checkpoint for both fresh and later exports.
save(R.files.mat,'R','-v7');
root=fileparts(fileparts(mfilename('fullpath')));
R.export=qellipsoid_paper_export(R.mode,root,R.files.mat,true);
end

function o=options(varargin)
o=struct('OutputDir','','Plots',true,'Export',true,'MaxTime',12,'Verbose',true);
if mod(numel(varargin),2),error('qellipsoid:paper:Options','Use complete name-value pairs.');end
fields=fieldnames(o);seen={};
for k=1:2:numel(varargin)
    name=varargin{k};if ~textScalar(name),error('qellipsoid:paper:Options','Option names must be text scalars.');end
    j=find(strcmpi(char(name),fields),1);
    if isempty(j)||any(strcmpi(char(name),seen)),error('qellipsoid:paper:Options','Unknown or duplicated option %s.',char(name));end
    o.(fields{j})=varargin{k+1};seen{end+1}=char(name); %#ok<AGROW>
end
if ~(textScalar(o.OutputDir)||isempty(o.OutputDir)),error('qellipsoid:paper:Options','OutputDir must be a text scalar.');end
o.OutputDir=char(o.OutputDir);
for name={'Plots','Export','Verbose'}
    v=o.(name{1});if ~((isnumeric(v)||islogical(v))&&isreal(v)&&isscalar(v)&&any(v==[0 1])),error('qellipsoid:paper:Options','%s must be a scalar logical.',name{1});end
    o.(name{1})=logical(v);
end
if ~(isnumeric(o.MaxTime)&&isreal(o.MaxTime)&&isscalar(o.MaxTime)&&isfinite(o.MaxTime)&&o.MaxTime>0),error('qellipsoid:paper:Options','MaxTime must be finite and positive.');end
end

function ids=selectCases(selection,C)
if textScalar(selection)
    if strcmpi(char(selection),'all'),ids=1:numel(C);return;end
    selection={char(selection)};
end
if ~iscell(selection)||isempty(selection)||~isvector(selection),error('qellipsoid:paper:Selection','Use all, one case ID or a nonempty cell vector of IDs.');end
ids=zeros(1,numel(selection));
for j=1:numel(selection)
    if ~textScalar(selection{j}),error('qellipsoid:paper:Selection','Case identifiers must be text scalars.');end
    k=find(strcmpi(char(selection{j}),{C.id}),1);
    if isempty(k),error('qellipsoid:paper:Selection','Unknown case %s. Run the launcher without arguments for its catalogue.',char(selection{j}));end
    ids(j)=k;
end
if numel(unique(ids))~=numel(ids),error('qellipsoid:paper:Selection','Duplicate case identifiers are not allowed.');end
end

function C=caseCatalogue()
titles={'Opposite polarizations: a segment and a point', ...
    'Isotropic coefficient unit ball about s^2+s+1', ...
    'Coefficient correlations invisible on the imaginary boundary', ...
    'Tetrahedral design, observable dimensions and infinite endpoint', ...
    'Noisy unit-ball radius with an analytic positive floor', ...
    'Rank-one cubic: discontinuous radius without a positive floor', ...
    'Five feedback observations and off-node reconstruction', ...
    'Feedback critical gain, operating decision and slice discrepancy', ...
    'Sharp angular noise gains at a node and its antipode', ...
    'Sharp endpoint frequency-interpolation amplification'};
sources={'sec:notation / Coefficient budgets and value ellipsoids / fig:polar', ...
    'sec:boundary / cor:iso / quadratic following eq:iso', ...
    'sec:structure / A correlation the boundary cannot see', ...
    'sec:design / fig:tetra / th:design / th:dim / cor:consistency', ...
    'sec:design / Bounding the radius from noisy observations / unit-ball example', ...
    'sec:design / Bounding the radius from noisy observations / cubic discontinuity example', ...
    'sec:example / tab:samples / eq:servo / eq:five', ...
    'sec:example / The critical gain and the operating decision / fig:cost', ...
    'app:angle / Tetrahedral reconstruction / Error at a sampled direction', ...
    'app:angle / Frequency interpolation / endpoint Lebesgue factor'};
C=repmat(struct('id','','title','','source','','hasFigure',false),1,10);
for k=1:10,C(k).id=sprintf('E%02d',k);C(k).title=titles{k};C(k).source=sources{k};C(k).hasFigure=any(k==[1 2 4 6 8]);end
end

function S=articleSource()
S=struct('title','Robust Hurwitz Stability of Quaternionic Polynomial Families from Finitely Many Value Ellipsoids', ...
    'author','Michael Sebek','file','qB04_TAC_v4.tex','bytes',60289, ...
    'sha256','2161a69813fece16d9fe35f32c352fcab1bcd606401d76723735c02f6e162450', ...
    'scope','All concrete examples, three figures and literal feedback table of the pinned manuscript; two additional appendix identity exercises.', ...
    'coverage',caseCatalogue(),'manuscriptRedistributed',false, ...
    'proofCoverage','Numerical checks illustrate identities and examples; they do not rerun or certify all general theorem proofs.');
end

function A=normalizedFactor(F,w,u,m)
if isinf(w),a=0;b=1;else,a=1/hypot(1,w);b=w/hypot(1,w);end
A=zeros(4,size(F.factor,2));power=[1;0;0;0];
for k=0:m
    A=A+a^(m-k)*b^k*rightMatrix(power)*F.factor(4*k+(1:4),:);
    power=qm(power,[0;u]);
end
end
function y=rightEval(C,q)
y=zeros(4,1);power=[1;0;0;0];for k=1:size(C,2),y=y+qm(C(:,k),power);power=qm(power,q);end
end
function c=qm(a,b)
c=[a(1)*b(1)-a(2:4).'*b(2:4);a(1)*b(2:4)+b(1)*a(2:4)+cross(a(2:4),b(2:4))];
end
function c=conjugate(a),c=[a(1);-a(2:4)];end
function M=rightMatrix(q)
M=zeros(4);for k=1:4,e=zeros(4,1);e(k)=1;M(:,k)=qm(e,q);end
end
function M=leftMatrix(q)
M=zeros(4);for k=1:4,e=zeros(4,1);e(k)=1;M(:,k)=qm(q,e);end
end
function M=crossMatrix(u),M=[0 -u(3) u(2);u(3) 0 -u(1);-u(2) u(1) 0];end
function B=symmetricBasis()
B=zeros(4,4,10);B(:,:,1)=eye(4);for a=1:3,for b=1:3,x=zeros(4,1);y=x;x(a+1)=1;y(b+1)=1;B(:,:,1+3*(a-1)+b)=leftMatrix(x)*rightMatrix(y);end,end
end
function tf=near(a,b,tol),tf=isequal(size(a),size(b))&&all(isfinite(a(:)))&&all(isfinite(b(:)))&&norm(a(:)-b(:))<=tol*max(1,norm(b(:)));end
function tf=allChecks(C)
names=fieldnames(C);tf=~isempty(names);for k=1:numel(names),v=C.(names{k});tf=tf&&islogical(v)&&isscalar(v)&&v;end
end
function tf=textScalar(x),tf=(ischar(x)&&isrow(x))||(isstring(x)&&isscalar(x));end
function closeIfAlive(f),if ishandle(f),close(f);end,end
function out=sourceManifest(root,kind,mode)
files={};names={};
switch kind
    case 'package'
        files=sourceFiles(root);
        for k=1:numel(files),names{k}=strrep(files{k}(numel(root)+2:end),'\','/');end
        if strcmp(mode,'internal')
            croot=fullfile(fileparts(root),'@qellipsoidfamily');
            if isfolder(croot)
                added=sourceFiles(croot);
                for k=1:numel(added),files{end+1}=added{k};names{end+1}=['@qellipsoidfamily/' strrep(added{k}(numel(croot)+2:end),'\','/')];end
            end
        end
    case 'core'
        croot=fileparts(which('qellipsoid.family'));files=sourceFiles(croot);
        for k=1:numel(files),names{k}=['+qellipsoid/' strrep(files{k}(numel(croot)+2:end),'\','/')];end
    case 'dependencies'
        croot=fileparts(which('qstab.isstable'));
        if ~isempty(croot)
            files=sourceFiles(croot);
            for k=1:numel(files),names{k}=['+qstab/' strrep(files{k}(numel(croot)+2:end),'\','/')];end
        end
        if strcmp(mode,'internal')
            keys={'qstabtbx.polycomponents','qstabtbx.isstable','qstabbridge.polynomial', ...
                'qstabbridge.native','qstabbridge.call','qpolycomponents','qisstable', ...
                'qpol','mquaternion','quaternion','pol'};
            for k=1:numel(keys)
                p=which(keys{k});
                if ~isempty(p),files{end+1}=p;names{end+1}=keys{k};end
            end
            p=which('qpol');
            if ~isempty(p)
                for key={'qstab_fromcoefficients.m','value.m'}
                    f=fullfile(fileparts(p),key{1});
                    if isfile(f),files{end+1}=f;names{end+1}=['qpol/' key{1}];end
                end
            end
        end
end
out=repmat(struct('name','','path','','bytes',0,'sha256','','hashStatus',''),numel(files),1);
for k=1:numel(files)
    out(k).name=names{k};out(k).path=files{k};fid=fopen(files{k},'rb');
    if fid<0,out(k).hashStatus='unreadable';continue;end
    cleanup=onCleanup(@()fclose(fid));data=fread(fid,Inf,'*uint8');clear cleanup
    out(k).bytes=numel(data);
    try
        if exist('OCTAVE_VERSION','builtin')
            out(k).sha256=hash('sha256',char(data.'));
        else
            md=javaMethod('getInstance','java.security.MessageDigest','SHA-256');md.update(data);
            raw=typecast(md.digest(),'uint8');out(k).sha256=lower(reshape(dec2hex(raw,2).',1,[]));
        end
        out(k).hashStatus='computed';
    catch
        out(k).hashStatus='SHA-256 unavailable in this runtime';
    end
end
end
function files=sourceFiles(folder)
files={};if isempty(folder)||~isfolder(folder),return;end
list=dir(folder);
for k=1:numel(list)
    n=list(k).name;p=fullfile(folder,n);
    if list(k).isdir
        if startsWith(n,'+')||startsWith(n,'@')||any(strcmp(n,{'core','private','examples','paper','tests'}))
            files=[files sourceFiles(p)]; %#ok<AGROW>
        end
    else
        [~,~,ext]=fileparts(n);if any(strcmp(ext,{'.m','.p',['.' mexext]})),files{end+1}=p;end %#ok<AGROW>
    end
end
files=sort(files);
end
