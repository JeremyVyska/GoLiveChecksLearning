/// <summary>
/// The inner test codeunit that runs inside GLC Transactional Runner's isolated transaction.
///
/// EXECUTION FLOW for a transactional check:
///   1. Check.RunRollback() calls GLCUtilities.RunInIsolation(CheckType, Params)
///   2. RunInIsolation stores CheckType + Params in GLC Parameter Provider (SingleInstance)
///   3. RunInIsolation calls Codeunit.Run(GLC Transactional Runner)
///   4. GLC Transactional Runner.OnRun() calls Codeunit.Run(this codeunit)
///   5. RunCurrentCheck() reads from GLC Parameter Provider and calls Check.Run(Params)
///   6. Check.Run() executes — any BC data changes happen in an isolated transaction
///   7. Results go to GLC Result Handler (SingleInstance — NOT in the transaction)
///   8. This codeunit's transaction is rolled back by the TestRunner (TestIsolation = Codeunit)
///   9. GLC Transactional Runner.OnAfterTestRun() fires — handles any unexpected errors
///  10. GLC Transactional Runner returns → RunInIsolation returns → RunRollback returns
///  11. GLC Check Runner reads GLC Result Handler and persists results to GLC Test Result table
///
/// NOTE: This app is intended for sandbox / UAT environments where test subtypes are available.
/// </summary>
codeunit 76006 "GLC Transactional Test Stub"
{
    Subtype = Test;

    [Test]
    procedure RunCurrentCheck()
    var
        Params: Record "GLC Check Parameters";
        ParamProvider: Codeunit "GLC Parameter Provider";
        Check: Interface "IGLCCheck";
    begin
        Params := ParamProvider.GetParams();
        Check := ParamProvider.GetCheckType();
        Check.RunWithWrite(Params);
    end;
}
