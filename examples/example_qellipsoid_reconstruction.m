function R = example_qellipsoid_reconstruction()
%EXAMPLE_QELLIPSOID_RECONSTRUCTION Recover literal article observations.
%   Geometry/reconstruction only; public qstab is not required.
%
%   Syntax
%     R = example_qellipsoid_reconstruction()
%
%   Inputs and options
%   No input arguments or name/value options.
%
%   Outputs
%   R.shape is recovered without a coefficient lift; R.diagnostics
%   includes computed observation rank. offNodeShape and normalizedInfinity
%   are queried shapes. selectedLiftShape and selectedLiftDiagnostics retain
%   the separately supplied, checked coefficient lift. It is not a recovery
%   of the original physical parameter coordinates.
%   With no output, this example prints a short summary.
%
%   Example
%     R = example_qellipsoid_reconstruction();
%     R.diagnostics.consistency.computedRank
%     R.shape.physicality
%     R.selectedLiftShape.physicality
%
%   See also qellipsoid.recover, qellipsoid.shape, qellipsoid.observe, qellipsoid_doc.
X=qellipsoid.example('feedback');
[S,I]=qellipsoid.recover(X.design,X.observations,'CheckRank',true);
K=qellipsoid.shape(S,.37,[1;2;2]/3);
Ginf=qellipsoid.shape(S,Inf,[1;0;0],'Normalized',true);
B=X.family.factor(1:8,:);
[Sl,Il]=qellipsoid.recover(X.design,X.observations,'Lift',B*B.');
R=struct('shape',S,'diagnostics',I,'offNodeShape',K,'normalizedInfinity',Ginf,...
    'selectedLiftShape',Sl,'selectedLiftDiagnostics',Il);
if nargout==0
    fprintf('Linear consistency: %d; observable rank: %d\n',I.consistent,I.consistency.computedRank);
    fprintf('Without lift: %s\nWith checked lift: %s\n',S.physicality,Sl.physicality);
    disp(K);
end
end
