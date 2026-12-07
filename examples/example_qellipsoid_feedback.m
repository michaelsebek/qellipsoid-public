function R = example_qellipsoid_feedback()
%EXAMPLE_QELLIPSOID_FEEDBACK Inspect the article family and its critical member.
%   Add this examples directory and qellipsoid_public to the MATLAB path.
%   The stability portion requires public qstab.
%
%   Syntax
%     R = example_qellipsoid_feedback()
%
%   Inputs and options
%   No input arguments or name/value options.
%
%   Outputs
%   R.family, observations and boundaryShape retain the canonical model
%   and its recovered field. R.bounds/radius are the numerical radius result;
%   R.decision/robust are the operating-budget decision. R.analyticBounds
%   and certificate separately hold the named analytic-template enclosure.
%   With no output, this example prints a short summary.
%
%   Example
%     R = example_qellipsoid_feedback();
%     R.bounds
%     R.decision
%     R.certificate.rationalBounds
%
%   See also qellipsoid.example, qellipsoid.stabilityradius, qellipsoid.articlecertificate, qellipsoid_doc.
X=qellipsoid.example('feedback');
[K,D]=qellipsoid.observe(X.family);
[S,reconstruction]=qellipsoid.recover(D,X.observations);
[bounds,radius]=qellipsoid.stabilityradius(X.family);
[tf,robust]=qellipsoid.robuststable(X.family);
[analyticBounds,certificate]=qellipsoid.articlecertificate('feedback');
R=struct('family',X.family,'observations',K,'reconstruction',reconstruction,...
    'boundaryShape',S,'bounds',bounds,'radius',radius,'decision',tf,...
    'robust',robust,'analyticBounds',analyticBounds,'certificate',certificate);
if nargout==0
    fprintf('Numerical radius [%.12g, %.12g]\n',bounds);
    fprintf('Frequency %.12g; operating decision %g\n',radius.frequency,tf);
    disp(radius.witness.originalParameters);
end
end
