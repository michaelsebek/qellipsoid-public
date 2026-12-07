function I = about()
% ABOUT Version, scope, dependencies and assurance of qstab Ellipsoids.
%
%    Syntax
%      I = qellipsoid.about()
%
%    Inputs and options
%    No input arguments or options.
%
%    Description
%    Reports this distribution's identity, coefficient conventions,
%    dependency contract, numerical assurance and recorded validation scope.
%    It does not check the current MATLAB path or run numerical tests. Use
%    qellipsoid_check_installation for the selected installation.
%
%    Outputs
%    I is an ordinary structure with version, dependency, scope and validation
%    metadata. No output prints a short description.
%
%    Examples
%      I = qellipsoid.about();
%      I.version
%
%    See also qellipsoid.family, qellipsoid_setup, qellipsoid_doc.
I=struct();
I.name='qstab Ellipsoids';
I.version='0.1.1';
I.date='2026-12-07';
I.namespace='qellipsoid';
I.targetMATLAB='R2024b';
I.scope='Scalar continuous-time quaternion polynomial coefficient ellipsoids and reconstructed imaginary-boundary value shapes';
I.coefficients='Ascending powers, four real rows in the order 1,i,j,k; vectorization by coefficient';
I.geometryDependencies='Base MATLAB for real/complex/component-struct inputs';
I.stabilityDependencies='Public qstab; native baseline 0.20.0-rc.2; auxiliary source baseline 0.20.0 (commit 7d2532fc7e11cceca300aaa7cd93d82c9a7cbd26)';
I.optionalInputs='MathWorks quaternion via public qstab.polycomponents when available';
I.customClassesRequired=false;
I.internalToolboxRequired=false;
I.assurance='General computations are floating-point diagnostics and bounds, not outward-rounded proofs. Inspect each report; narrowly scoped analytic certificates are separately identified.';
I.boundaryData='A reconstructed boundary field does not identify the original coefficient family or original physical parameters.';
I.nativeMATLABValidation='Candidate 0.1.1-rc.2 accepted in native MATLAB R2024b Update 2 / PCWIN64 with public qstab 0.20.0-rc.2 on 2026-12-07: 44 regression cases passed, no failures or skips; focused article and exports passed; separate E01-E10 run passed 76 scalar checks, plots and export. Final 0.1.1 changes release metadata and documentation, not numerical algorithms. Original reports retain their tested candidate identity. See verification/RELEASE_STATUS.md.';
I.nativeMATLABBaseline='0.1.1-rc.2';
I.documentation='Full MATLAB help, offline HTML and PDF manual; qellipsoid_doc opens the installed manual.';
I.articleLauncher='run_qellipsoid_paper';
I.reference='Michael Sebek, Robust Hurwitz Stability of Quaternionic Polynomial Families from Finitely Many Value Ellipsoids, qB04 TAC source version 4.';
if nargout==0
    fprintf('%s %s\n%s\n%s\n',I.name,I.version,I.scope,I.assurance);
end
end
