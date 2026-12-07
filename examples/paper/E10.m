% E10 Endpoint interpolation amplification from the qB04 TAC v4 article.
%
%    Syntax
%      files = qellipsoid_doc;
%      run(fullfile(files.packageRoot,'examples','paper','E10.m'))
%
%    Inputs and options
%    A script with no arguments. Run qellipsoid_setup first.
%    This case uses the ordinary public geometry/reconstruction core.
%    Calls RUN_QELLIPSOID_PAPER with Plots=false and Export=false; no report
%    files are written. Use the launcher directly for plots or export.
%
%    Outputs and side effects
%    Leaves paperResult and paperCase in the caller workspace and prints the
%    case interpretation. paperCase.data holds computed quantities;
%    paperCase.checks holds the comparisons. A failed check raises an error
%    after the complete case report is available. The script can replace
%    same-named workspace variables.
%
%    Example
%      files = qellipsoid_doc;
%      run(fullfile(files.packageRoot,'examples','paper','E10.m'));
%      paperCase.checks
%
%    See also run_qellipsoid_paper, qellipsoid_doc.
paperResult=run_qellipsoid_paper('E10','Plots',false,'Export',false);
paperCase=paperResult.cases(1);
disp(paperCase.interpretation);
assert(paperCase.ok,'This article example failed; inspect paperCase.checks and paperCase.error.');
