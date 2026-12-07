function Q = example_qellipsoid_geometry()
%EXAMPLE_QELLIPSOID_GEOMETRY Shared weighted parameters and value geometry.
%   Q=example_qellipsoid_geometry() uses base MATLAB and ordinary component
%   data only. Add qellipsoid_public and this examples directory to the path.
%   Public qstab and quaternion/polynomial classes are not required.
%
%   P(theta,s)=(1+s)^2 + theta(1)*(i+s) + theta(2)*(1+j*s),
%   with REAL theta, theta'*W*theta <= r^2, W=[2 .25;.25 1], r=.4.
%   The same theta(j) acts on every coefficient of its generator.
%   Coefficients ascend in s; right evaluation keeps them on the left.
%
%   The value ellipsoid is inspected at lambda=.7*i. This particular
%   two-parameter image cannot reach zero there, whereas a contact exists
%   at lambda=0 at a larger budget. Neither statement is a global stability
%   test. CONTACT returns an absolute budget independent of operating r.
%   SAMPLE draws from the whitened parameter ball and restores the RNG.
%
%   Syntax
%     Q = example_qellipsoid_geometry()
%
%   Inputs and options
%   No input arguments or name/value options.
%
%   Outputs
%   Q.family is the weighted two-parameter model. Q.value and valueInfo
%   describe the four-dimensional image at .7*i. fixedPointContact and
%   zeroFrequencyContact retain the two range checks, while Q.member,
%   memberInfo, samples and sampleInfo expose actual coefficients and budgets.
%   Q.shapeScalingResidual checks operating-versus-unit shape scaling.
%   With no output, this example prints a short summary.
%
%   Example
%     Q = example_qellipsoid_geometry();
%     Q.memberInfo.cost
%     Q.fixedPointContact.reachable
%     Q.zeroFrequencyCost
%
%   See also qellipsoid.family, qellipsoid.contact, qellipsoid.sample, qellipsoid_doc.
P0=[1 2 1];
G1=[1i 1];
G2=struct('a',[1 0],'b',[0 0],'c',[0 1],'d',[0 0]);
W=[2 .25;.25 1];r=.4;
F=qellipsoid.family(P0,{G1,G2},'Weight',W,'Radius',r,...
    'ParameterNames',{'calibration','crossChannel'});

omega=.7;u=[1;0;0];
[E,valueInfo]=qellipsoid.valueellipsoid(F,omega,u);
[fixedPointCost,fixedPointContact]=qellipsoid.contact(F,omega,u);
[zeroFrequencyCost,zeroFrequencyContact]=qellipsoid.contact(F,0,u);

theta=[.1;.2];
[P,memberInfo]=qellipsoid.member(F,theta);
[samples,sampleInfo]=qellipsoid.sample(F,6,'Seed',17);
sampleBudgets=sqrt(sum(sampleInfo.whitenedParameters.^2,1));

Q=struct('family',F,'value',E,'valueInfo',valueInfo,...
    'fixedPointCost',fixedPointCost,'fixedPointContact',fixedPointContact,...
    'zeroFrequencyCost',zeroFrequencyCost,'zeroFrequencyContact',zeroFrequencyContact,...
    'member',P,'memberInfo',memberInfo,'samples',{samples},...
    'sampleInfo',sampleInfo,'sampleBudgets',sampleBudgets,...
    'shapeScalingResidual',norm(E.shape-r^2*E.unitShape,'fro'));
if nargout==0
    fprintf('Operating parameter budget: %.6g\n',r);
    fprintf('Value-image rank at omega=%.6g, u=i: %d\n',omega,valueInfo.rank);
    fprintf('Zero reachable at that point: %d; required budget: %g\n',...
        fixedPointContact.reachable,fixedPointCost);
    fprintf('Zero-frequency contact budget: %.12g; within operating family: %d\n',...
        zeroFrequencyCost,zeroFrequencyContact.admissibleAtOperatingRadius);
    fprintf('Chosen member budget: %.12g; admissible: %d\n',...
        memberInfo.cost,memberInfo.admissible);
    fprintf('Largest of six sampled parameter budgets: %.12g\n',max(sampleBudgets));
end
end
