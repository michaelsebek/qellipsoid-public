function A = run_qellipsoid_article(varargin)
% RUN_QELLIPSOID_ARTICLE Reproduce the article's four-channel feedback example.
%
%   Syntax
%     A = run_qellipsoid_article(Name,Value,...)
%
%   Inputs and options
%   No positional arguments. Name/value defaults are listed below.
%
%   Outputs
%   A is the focused feedback report; this runner creates no MAT or ZIP.
%
%   Description
%    A=RUN_QELLIPSOID_ARTICLE() performs the legacy feedback study in memory.
%    A=RUN_QELLIPSOID_ARTICLE(Name,Value,...) controls output and search time.
%    With no output, the function prints numerical errors, radius bounds,
%    reference values and the overall check result.
%
%    This focused runner checks the literal five-matrix 4K table from qB04 TAC
%    v4, reconstructs shapes at unused frequencies and polarizations including
%    the normalized infinite endpoint, searches both the coefficient family
%    and recovered boundary field, reconstructs the explicit physical gain
%    witness, and compares the i- and j-direction contact curves. For ALL
%    article examples, figures and appendix exercises use RUN_QELLIPSOID_PAPER.
%
%    Name-value options and defaults:
%      OutputDir  ''     No files by default. A nonempty directory receives
%                       article_contact_curves.csv; the directory is created
%                       if absent. Existing named output files are replaced.
%      Plots      false  If true, also write a PNG/PDF contact-curve figure.
%                       A nonempty OutputDir is required. Only the figure
%                       created by this call is closed afterward.
%      MaxTime    12     Cooperative seconds per general radius-search call.
%                       Both family and recovered-field searches use it.
%    Public qstab is required. Inputs are ordinary component arrays; no
%    personal polynomial classes or Symbolic Math Toolbox are needed.
%
%    A.familyBounds and A.fieldBounds are floating-point numerical brackets;
%    their complete diagnostics are A.familyRadius and A.fieldRadius.
%    A.analyticReference, A.analyticBounds and A.certificate separately retain
%    the manuscript formula and its narrow canonical-template enclosure.
%    A.numericWitness, A.explicitGainWitness, A.explicitGainBudget and the
%    residual fields allow independent inspection of the physical gains.
%    A.curves is 121-by-5, with columns named by A.curveColumns.
%
%    A.numericChecksPassed reports the numerical comparisons;
%    A.requestedPlotsPassed reports requested figure creation. A.ok requires
%    both. A.plotStatus is notRequested, created or failed; plotMessage records
%    a rendering error. A.validationStatus distinguishes native MATLAB from
%    an auxiliary Octave run; it must be read with A.ok. This runner does not
%    create a report MAT or ZIP. A generic search or finite curve is not an
%    exact global certificate, and a reconstructed field does not identify
%    the supplier's original coefficient parameters.
%
%    Example:
%      A=run_qellipsoid_article('OutputDir',fullfile(tempdir,'qell_feedback'), ...
%          'Plots',true,'MaxTime',12);
%      assert(A.ok); disp(A.familyBounds); disp(A.analyticReference.radius);
%
%    See also run_qellipsoid_paper, run_qellipsoid_public,
%        qellipsoid.example, qellipsoid.articlecertificate,
%        qellipsoid.stabilityradius.
o=qellipsoid.internal.options(struct('OutputDir','','Plots',false,'MaxTime',12),varargin{:});
if ~isscalar(o.Plots)||~any(o.Plots==[0 1]),error('qellipsoid:article:Options','Plots must be scalar logical.');end
if ~isempty(o.OutputDir)&&~isfolder(o.OutputDir),mkdir(o.OutputDir);end
X=qellipsoid.example('feedback');F=X.family;
[K,D]=qellipsoid.observe(F,X.design);
[S,reconstruction]=qellipsoid.recover(D,X.observations,'CheckRank',true);
tableError=norm(K(:)-X.observations(:));
W=[0 .07 .13 X.reference.frequency .71 2.1 7 Inf];
U=[eye(3),-eye(3),[1;2;-2]/3];offNodeError=0;
for j=1:numel(W)
    for k=1:size(U,2)
        % Use uncertainty degree 1 for both normalized boundary shapes.
        if isinf(W(j)),alpha=0;beta=1;else,phi=atan(W(j));alpha=cos(phi);beta=sin(phi);end
        R=right(U(:,k));B=alpha*F.factor(1:4,:)+beta*R*F.factor(5:8,:);
        direct=B*B.';recovered=qellipsoid.shape(S,W(j),U(:,k),'Normalized',true);
        offNodeError=max(offNodeError,norm(direct-recovered,'fro')/max(1,norm(direct,'fro')));
    end
end
[familyBounds,familyRadius]=qellipsoid.stabilityradius(F,'MaxTime',o.MaxTime);
[fieldBounds,fieldRadius]=qellipsoid.stabilityradius(X.nominal,S,'MaxTime',o.MaxTime);
[analyticBounds,certificate]=qellipsoid.articlecertificate('feedback',F);
[contactRadius,witness]=qellipsoid.contact(F,X.reference.frequency,[1;0;0]);

% Independent explicit physical gain formula from the article.
w=X.reference.frequency;lambda=[0;w;0;0];one=[1;0;0;0];iu=[0;1;0;0];
q=-qm(one+lambda,one+lambda);h=lambda+iu;den=1+h.'*h;
eta1=qm(q,[h(1);-h(2:4)])/den;eta2=q/den;theta=[eta1;eta2];
explicitResidual=norm(qm(eta1,h)+eta2-q);
gainDifference=norm(theta-witness.originalParameters);

omega=linspace(0,.6,121).';Ji=zeros(size(omega));Jj=Ji;
for k=1:numel(omega)
    Ji(k)=qellipsoid.contact(F,omega(k),[1;0;0])^2;
    Jj(k)=qellipsoid.contact(F,omega(k),[0;1;0])^2;
end
JiFormula=(1+omega.^2).^2./(1+(1+omega).^2);
JjFormula=8*(2*omega.^6-omega.^4+16*omega.^2+1)./(4*omega.^4+25*omega.^2+16);
curveError=max([abs(Ji-JiFormula);abs(Jj-JjFormula)]);
isOctave=exist('OCTAVE_VERSION','builtin')~=0;
A=struct('schema','qellipsoid.article-run.1','package',qellipsoid.about(),...
    'runtime',struct('name',version,'isOctave',isOctave,'isNativeMATLAB',~isOctave),...
    'source','Supplied qB04 TAC v4 manuscript; literal Table 4K and independent analytic formulas',...
    'tableError',tableError,'maxOffNodeNormalizedRelativeError',offNodeError,...
    'reconstruction',reconstruction,'familyBounds',familyBounds,'familyRadius',familyRadius,...
    'fieldBounds',fieldBounds,'fieldRadius',fieldRadius,'analyticBounds',analyticBounds,...
    'analyticReference',X.reference,'certificate',certificate,'contactRadius',contactRadius,...
    'numericWitness',witness,'explicitGainWitness',theta,...
    'explicitGainBudget',sqrt(theta.'*X.weight*theta),...
    'explicitWitnessResidual',explicitResidual,'minimumNormGainDifference',gainDifference,...
    'curveMaxAbsoluteError',curveError,'curves',[omega,Ji,Jj,JiFormula,JjFormula],...
    'curveColumns',{{'omega','Ji_computed','Jj_computed','Ji_formula','Jj_formula'}},...
    'operatingRadius',F.radius,'operatingFamilyHasBoundaryMember',contactRadius<=F.radius,...
    'plotFiles',{{}},'plotStatus','notRequested','plotMessage','');
A.ok=reconstruction.consistent&&tableError<1e-10&&offNodeError<1e-10&&...
    curveError<1e-10&&explicitResidual<1e-10&&gainDifference<1e-10&&...
    abs(familyBounds(2)-X.reference.radius)<1e-3&&abs(fieldBounds(2)-X.reference.radius)<1e-3;
A.numericChecksPassed=A.ok;
if ~isempty(o.OutputDir)
    csvPath=fullfile(o.OutputDir,'article_contact_curves.csv');
    fid=fopen(csvPath,'w');if fid<0,error('qellipsoid:article:Output','Cannot create CSV output.');end
    cleaner=onCleanup(@()fclose(fid));fprintf(fid,'omega,Ji_computed,Jj_computed,Ji_formula,Jj_formula\n');
    fprintf(fid,'%.17g,%.17g,%.17g,%.17g,%.17g\n',A.curves.');clear cleaner
end
if o.Plots
    if isempty(o.OutputDir),error('qellipsoid:article:Output','Plots=true requires OutputDir.');end
    f=[];
    try
        f=figure('Visible','off','Color','white','Position',[100 100 900 560]);
        plot(omega,Ji,'b-','LineWidth',1.8);hold on
        plot(omega,Jj,'r--','LineWidth',1.8);
        plot([omega(1),omega(end)],F.radius^2*[1 1],'k:','LineWidth',1.4);
        plot(X.reference.frequency,X.reference.radiusSquared,'ko','MarkerFaceColor','k');
        grid on;xlabel('Imaginary frequency \omega');ylabel('Squared minimum parameter budget');
        legend({'u = i','u = j','Operating budget r = 0.68','Analytic optimum'},'Location','northwest');
        if isOctave,runtimeLabel='auxiliary GNU Octave run';else,runtimeLabel='native MATLAB run';end
        title(['Quaternionic feedback example (' runtimeLabel ')']);
        set(f,'PaperUnits','inches','PaperSize',[9 5.6],'PaperPosition',[0 0 9 5.6]);
        png=fullfile(o.OutputDir,'article_contact_curves.png');pdf=fullfile(o.OutputDir,'article_contact_curves.pdf');
        print(f,png,'-dpng','-r160');print(f,pdf,'-dpdf');
        close(f);f=[];A.plotFiles={png,pdf};A.plotStatus='created';
    catch problem
        if ~isempty(f)&&ishandle(f),close(f);end
        A.plotStatus='failed';A.plotMessage=problem.message;
    end
end
A.requestedPlotsPassed=~o.Plots||strcmp(A.plotStatus,'created');
A.ok=A.numericChecksPassed&&A.requestedPlotsPassed;
if isOctave,A.validationStatus='AUXILIARY_OCTAVE_ARTICLE_CHECK_NATIVE_MATLAB_PENDING';
else,A.validationStatus='NATIVE_MATLAB_ARTICLE_CHECK';end
if nargout==0
    fprintf('%s\n',A.validationStatus);
    fprintf('Table error %.3g; off-node normalized error %.3g; curve error %.3g\n',tableError,offNodeError,curveError);
    fprintf('Family radius [%.12g, %.12g]; analytic reference %.12g\n',familyBounds,X.reference.radius);
    fprintf('Numerical contact omega %.12g; explicit gain budget %.12g\n',familyRadius.frequency,A.explicitGainBudget);
    fprintf('Article checks passed: %d\n',A.ok);
end
end
function R=right(u)
R=zeros(4);Q=eye(4);for j=1:4,R(:,j)=qm(Q(:,j),[0;u]);end
end
function c=qm(a,b)
c=[a(1)*b(1)-a(2:4).'*b(2:4);a(1)*b(2:4)+b(1)*a(2:4)+cross(a(2:4),b(2:4))];
end
