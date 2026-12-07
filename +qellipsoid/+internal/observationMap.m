function [A,Info] = observationMap(D)
% OBSERVATIONMAP Linear normalized coefficient-shape observation operator.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      [A,Info] = qellipsoid.internal.observationMap(D)
%
%    Inputs and options
%    D is a complete unmodified canonical design with degree m<=8.
%    Both coefficient-shape and 4-by-4 output-shape coordinates use upper
%    triangles, with off-diagonal entries weighted by sqrt(2).
%
%    Outputs
%    A has 10*D.siteCount rows and N*(N+1)/2 columns, N=4*(m+1).
%    It maps Frobenius-isometric coefficient-shape coordinates to normalized
%    observation coordinates. Info.coefficientIndex/outputIndex retain the
%    column-major upper-triangle order. Rank/check counts are theoretical;
%    no PSD lift or proof certificate is computed.
%
%    Developer example
%      D = qellipsoid.design(1);
%     [A,Info] = qellipsoid.internal.observationMap(D);
%     assert(isequal(size(A),[50 36]) && Info.expectedRank==35);
%
%    See also qellipsoid.recover, qellipsoid.design.
D=qellipsoid.internal.validateDesign(D);
m=D.degree;N=4*(m+1);L=D.siteCount;
if m>8
    error('qellipsoid:recover:RankSize', ...
        'The explicit observation matrix is limited to degree 8.');
end
[ci,cj]=find(triu(true(N))); [oi,oj]=find(triu(true(4)));
oi4=sub2ind([4 4],oi,oj); weights=ones(10,1);weights(oi~=oj)=sqrt(2);
A=zeros(10*L,numel(ci));
for s=1:L
    E=qellipsoid.internal.shapeEvalMatrix(m,2*atan(D.frequency(s)),D.direction(:,s));
    rows=10*(s-1)+(1:10);
    for k=1:numel(ci)
        a=E(:,ci(k));b=E(:,cj(k));
        if ci(k)==cj(k),K=a*a.';
        else,K=(a*b.'+b*a.')/sqrt(2);
        end
        A(rows,k)=weights.*K(oi4);
    end
end
if m==0,rankExpected=10;checks=0;nullity=0;
else,rankExpected=34*m+1;checks=6*m+9;nullity=8*(m-1)^2+1;
end
Info=struct('expectedRank',rankExpected,'independentChecks',checks, ...
    'coefficientNullity',nullity,'coefficientIndex',[ci cj], ...
    'outputIndex',[oi oj],'coordinates','Frobenius-isometric upper triangles', ...
    'isCertificate',false);
end
