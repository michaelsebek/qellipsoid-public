function X = example(name)
% EXAMPLE Deterministic models and reference data for qstab Ellipsoids.
%
%    Syntax
%      X = qellipsoid.example(name)
%
%    Inputs and options
%    name is 'feedback', 'unitball', 'polarization', 'degreeloss', 'infinite',
%    or 'correlated'. An omitted name selects feedback. There are no
%    name/value options.
%
%    Description
%   X = qellipsoid.example('feedback') supplies the four-channel feedback
%   family from qB04 TAC v4, its FIVE supplied value-shape matrices, the
%   canonical observation design, and separately labelled analytic values.
%   The table in the manuscript reports 4*K; X.observations contains K.
%
%   Other names: 'unitball', 'polarization', 'degreeloss', 'infinite',
%   'correlated'. X.family is an ordinary public component-data family.
%   Analytic references are test oracles, not newly computed experiments.
%   No custom quaternion or polynomial class is required.
%
%    Outputs
%    X is a portable model/reference structure. X.family is an ordinary
%    coefficient family. Further fields depend on the named fixture; feedback
%    includes nominal, generators, weight, design, literal observations and
%    reference. Analytic references are explicitly identified; they are not
%    results of a new solver run.
%
%    Examples
%      X = qellipsoid.example('feedback');
%      F = X.family;
%      D = X.design;
%
%    See also qellipsoid.family, qellipsoid.articlecertificate, run_qellipsoid_paper.
if nargin==0, name='feedback'; end
if ~(ischar(name)||(isstring(name)&&isscalar(name)))
    error('qellipsoid:example:Name','Supply one example name.');
end
name=lower(char(name)); X=struct('name',name,'source','qB04 TAC v4 / implementation regression');
switch name
    case 'feedback'
        Ri=[0 -1 0 0;1 0 0 0;0 0 0 1;0 0 -1 0];
        H=[Ri eye(4);eye(4) zeros(4);zeros(4,8)];
        G=cell(1,8);
        for j=1:8,G{j}=componentStruct(reshape(H(:,j),4,3));end
        X.weight=diag([1 1 4 4 1 1 4 4]);
        X.family=qellipsoid.family([1 2 1],G,'Weight',X.weight,'Radius',17/25);
        X.design=qellipsoid.design(1);
        X.tableFourK=[8 0 0 0 8 0 0 2 0 2;...
            22 0 6 -6 22 6 6 13 0 13;...
            22 0 -6 6 22 -6 -6 13 0 13;...
            6 0 0 0 6 0 0 9 0 9;...
            6 0 0 0 6 0 0 9 0 9];
        X.observations=zeros(4,4,5);
        for k=1:5
            v=X.tableFourK(k,:)/4; M=zeros(4);t=0;
            for a=1:4,for b=a:4,t=t+1;M(a,b)=v(t);M(b,a)=v(t);end,end
            X.observations(:,:,k)=M;
        end
        c=2^(1/3); X.reference=struct('frequency',c-1,'direction',[1;0;0],...
            'radiusSquared',8-6*c,'radius',sqrt(8-6*c),...
            'sliceRadius',1/sqrt(2),'operatingRadius',17/25,...
            'exactFrequency','2^(1/3)-1','exactRadiusSquared','8-6*2^(1/3)');
        X.nominal=[1 2 1];
        X.referenceKind='Analytic theorem/example values; double displays are approximations';
    case 'unitball'
        X.family=qellipsoid.family([1 1 1],'Factor',eye(12),'Radius',0.5);
        X.reference=struct('radius',1/sqrt(3),'radiusSquared',1/3,'frequency',1);
        X.nominal=[1 1 1];
    case 'polarization'
        X.family=qellipsoid.family([1 2 1],{[1i 1]},'Radius',1);
        X.reference=struct('frequency',1,'positiveShape',diag([0 4 0 0]),...
            'negativeShape',zeros(4));
    case 'degreeloss'
        X.family=qellipsoid.family([1 1],{[0 1]},'Radius',0.5);
        X.reference=struct('radius',1,'frequency',Inf,'parameter',-1,...
            'limitingEvent','degreeLoss');
    case 'infinite'
        X.family=qellipsoid.family([1 1],{1i},'Radius',1);
        X.reference=struct('radius',Inf,'rootFormula','-1-theta*i');
    case 'correlated'
        L=[1 0 0;.25 .75 0;-.125 .25 .5];
        X.V=L*L.';
        X.family=qellipsoid.family([1 1 1],'Factor',kron(L,eye(4)),'Radius',.25);
        X.reference=struct('shapeFormula','(zeta''*V*zeta)*eye(4)');
    otherwise
        error('qellipsoid:example:Name','Use feedback, unitball, polarization, degreeloss, infinite or correlated.');
end
end
function P=componentStruct(C)
P=struct('a',C(1,:),'b',C(2,:),'c',C(3,:),'d',C(4,:));
end
