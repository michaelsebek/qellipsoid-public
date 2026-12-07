function P = angularRecover(X,U)
% ANGULARRECOVER Appendix-B tetrahedral least-squares shell reconstruction.
%
%    Implementation helper; use the supported entrypoints in See also for
%    application code. This internal interface may change between releases.
%
%    Syntax
%      P = qellipsoid.internal.angularRecover(X,U)
%
%    Inputs and options
%    X is 10-by-4 symmetric-shape coordinates at one shell; U is the
%    canonical 3-by-4 tetrahedron from qellipsoid.design. Inputs are prevalidated.
%
%    Outputs
%    P is a 34-by-1 shell coefficient column: four scalar-affine
%    entries and three [p(3);d(3);c;h(3)] blocks. Tangent components use
%    the tetrahedral least-squares fit, which can change inconsistent samples.
%
%    Developer example
%      D = qellipsoid.design(1);
%     P = qellipsoid.internal.angularRecover(zeros(10,4),D.tetrahedron);
%     assert(isequal(size(P),[34 1]));
%
%    See also qellipsoid.recover, qellipsoid.internal.angularValue.
P=zeros(34,1);
P(1)=mean(X(1,:)); P(2:4)=3*U*X(1,:).'/4;
for a=1:3
    v=X(2+3*(a-1):4+3*(a-1),:);
    radial=sum(U.*v,1);
    tangent=v-U.*repmat(radial,3,1);
    p=3*sum(tangent,2)/8;
    d=-3*sum(cross(U,tangent,1),2)/8;
    c=mean(radial); h=3*U*radial.'/4;
    ix=5+10*(a-1):14+10*(a-1);
    P(ix)=[p;d;c;h];
end
end
