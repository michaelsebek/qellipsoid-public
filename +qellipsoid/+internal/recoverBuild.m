function [S,I] = recoverBuild(D,K,o)
% RECOVERBUILD Build the reconstruction and its floating-point diagnostics.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      [S,Info] = qellipsoid.internal.recoverBuild(D,K,options)
%
%    Inputs and options
%    D is a complete canonical design; K is its finite real
%    4-by-4-by-D.siteCount array. options is the validated structure with
%    Normalized, NoiseBound, Lift, Tolerance and CheckRank fields supplied
%    by qellipsoid.recover. Do not pass incomplete option structures.
%
%    Outputs
%    S is the boundary field and Info records consistency, PSD/lift
%    diagnostics, symmetry correction and conditional observation errors.
%    This is the numerical construction kernel; no automatic PSD projection
%    or identification of original physical coordinates is performed.
%
%    Developer example
%      F = qellipsoid.family([1 1],{1});
%     [K,D] = qellipsoid.observe(F);
%     options = struct('Normalized',false,'NoiseBound',0,'Lift',[], ...
%         'Tolerance',1e-10,'CheckRank',false);
%     [S,Info] = qellipsoid.internal.recoverBuild(D,K,options);
%     assert(Info.consistent && S.degree==0);
%
%    See also qellipsoid.recover, qellipsoid.internal.validateShape.
D=qellipsoid.internal.validateDesign(D);m=D.degree;L=D.siteCount;
if ~(isnumeric(K) && isreal(K) && ndims(K)<=3 && ...
        size(K,1)==4 && size(K,2)==4 && size(K,3)==L && ...
        all(isfinite(K(:))))
    error('qellipsoid:recover:Samples', ...
        'Supply one finite real 4-by-4 matrix per canonical site.');
end
K=double(K);Y=zeros(size(K));symmetryCorrection=zeros(1,L);
for j=1:L
    M=K(:,:,j);scale=max(1,norm(M,'fro'));
    symmetryCorrection(j)=norm(M-M.','fro')/2;
    if 2*symmetryCorrection(j)>o.Tolerance*scale
        error('qellipsoid:recover:Symmetry','Input matrix %d is not symmetric within Tolerance.',j);
    end
    M=(M+M.')/2;
    if ~o.Normalized
        M=M*exp(-2*m*log(hypot(1,D.frequency(j))));
    end
    Y(:,:,j)=M;
end
X=qellipsoid.internal.shapeCoordinates(Y);P=zeros(34,m);
for j=1:m
    P(:,j)=qellipsoid.internal.angularRecover(X(:,2+4*(j-1):1+4*j),D.tetrahedron);
end
C=qellipsoid.internal.shapeConsistency(D,X,P,o.Tolerance);
minEigenvalue=zeros(1,L);inputPSD=true;
for j=1:L
    M=Y(:,:,j);minEigenvalue(j)=min(real(eig(M)));
    inputPSD=inputPSD && minEigenvalue(j)>=-o.Tolerance*max(1,norm(M,2));
end
if m==0,Bm=1;Lambda=1;angularFactor=1;nodalFactor=1;
else
    Bm=1+2*sum(1./(2*(1:m)-1));
    Lambda=(1+2*sum(1./cos(pi*(1:m)/(2*m+1))))/(2*m+1);
    angularFactor=2;nodalFactor=1.5;
end
noise=struct('inputNormalizedFrobenius',o.NoiseBound, ...
    'frequencyBound',Bm,'frequencyLebesgue',Lambda, ...
    'angularFactor',angularFactor,'angularNodalFactor',nodalFactor, ...
    'delta',angularFactor*Bm*o.NoiseBound, ...
    'deltaSharp',angularFactor*Lambda*o.NoiseBound, ...
    'includesFloatingPointRoundoff',false, ...
    'assumption','Each normalized observation is within NoiseBound of one physical degree-m coefficient family.');
lift=[];physicality='notChecked';liftInfo=struct('status','notChecked', ...
    'maximumResidual',NaN,'minimumEigenvalue',NaN,'isCertificate',false);
if ~isempty(o.Lift)
    N=4*(m+1);Z=o.Lift;
    if ~(isnumeric(Z)&&isreal(Z)&&isequal(size(Z),[N N])&&all(isfinite(Z(:))))
        error('qellipsoid:recover:Lift','Lift must be a finite real 4*(m+1) square matrix.');
    end
    Z=double(Z);zs=max(1,norm(Z,'fro'));
    if norm(Z-Z.','fro')>o.Tolerance*zs
        error('qellipsoid:recover:LiftSymmetry','The supplied lift is not symmetric.');
    end
    Z=(Z+Z.')/2;minZ=min(real(eig(Z)));
    if minZ < -o.Tolerance*max(1,norm(Z,2))
        error('qellipsoid:recover:LiftPSD','The supplied lift is not positive semidefinite within Tolerance.');
    end
    residual=zeros(1,L);
    for j=1:L
        E=qellipsoid.internal.shapeEvalMatrix(m,2*atan(D.frequency(j)),D.direction(:,j));
        residual(j)=norm(E*Z*E.'-Y(:,:,j),'fro');
    end
    threshold=o.Tolerance*max(1,max(sqrt(sum(reshape(Y,16,L).^2,1))))*max(1,m+1);
    if max(residual)>threshold
        error('qellipsoid:recover:LiftMismatch', ...
            'The supplied lift does not reproduce the normalized observations within Tolerance.');
    end
    lift=Z;physicality='verifiedFloatingPointLift';
    liftInfo=struct('status',physicality,'maximumResidual',max(residual), ...
        'minimumEigenvalue',minZ,'threshold',threshold,'isCertificate',false);
end
definition=struct('design',D,'samples',K,'normalized',o.Normalized, ...
    'noiseBound',o.NoiseBound,'lift',o.Lift,'tolerance',o.Tolerance);
S=struct('schema','qellipsoid.boundary-shape.1','degree',m,'design',D, ...
    'samplesNormalized',Y,'zeroCoordinates',X(:,1),'shellCoefficients',P, ...
    'noiseBound',o.NoiseBound,'errorBound',noise,'tolerance',o.Tolerance, ...
    'linearConsistency',C,'physicality',physicality,'lift',lift, ...
    'inputPSD',inputPSD,'definition',definition, ...
    'witnessScope','Boundary field only; a supplied lift is a selected coefficient realization.', ...
    'isCertificate',false);
if o.NoiseBound>0,status='noisyReconstruction';
elseif ~inputPSD,status='inputNotPSD';
elseif ~C.pass,status='inconsistent';
else,status='consistent';end
rankInfo=C;rankInfo.computedRank=NaN;rankInfo.rankCheckPerformed=false;
if o.CheckRank
    [map,~]=qellipsoid.internal.observationMap(D);
    singularValues=svd(map,'econ');
    threshold=max(size(map))*eps(max(singularValues));
    rankInfo.computedRank=sum(singularValues>threshold);
    rankInfo.rankCheckPerformed=true;rankInfo.rankThreshold=threshold;
    rankInfo.singularValues=singularValues;
end
I=struct('status',status,'consistent',C.pass,'consistency',rankInfo, ...
    'inputPSD',inputPSD,'inputMinimumEigenvalue',minEigenvalue, ...
    'inputSymmetryCorrection',symmetryCorrection, ...
    'physicality',physicality,'lift',liftInfo,'errorBound',noise, ...
    'assurance','floatingPointReconstruction','isCertificate',false, ...
    'originalCoefficientFamilyRecovered',false);
end
