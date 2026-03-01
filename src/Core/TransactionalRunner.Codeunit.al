/// <summary>
/// TestRunner that provides transaction isolation for checks requiring rollback.
///
/// TestIsolation = Codeunit means each codeunit run inside OnRun() gets its own
/// transaction that is rolled back when that codeunit completes.
///
/// Only invoked by GLCUtilities.RunInIsolation() — never called directly.
///
/// OnAfterTestRun fires after the stub's transaction is rolled back, allowing us
/// to capture any unexpected (uncaught) execution errors into GLC Result Handler.
/// Normal results are already in GLC Result Handler from inside Check.Run() —
/// they survive the rollback because GLC Result Handler is a SingleInstance (in-memory).
/// </summary>
codeunit 76005 "GLC Transactional Runner"
{
    Subtype = TestRunner;
    TestIsolation = Codeunit;

    trigger OnRun()
    begin
        Codeunit.Run(Codeunit::"GLC Transactional Test Stub");
    end;

    trigger OnAfterTestRun(CodeunitId: Integer; CodeunitName: Text; FunctionName: Text; Permissions: TestPermissions; Success: Boolean)
    var
        ResultHandler: Codeunit "GLC Result Handler";
        UnexpectedErr: Label 'Unexpected error during isolated check execution: %1', Comment = '%1 will be whatever error the platform threw.';
    begin
        // Having this trigger suppresses BC dialog messages during test execution.
        // If the stub threw an unhandled error, capture it so the runner can report it.
        if not Success then
            ResultHandler.CacheError(
                StrSubstNo(UnexpectedErr, GetLastErrorText()));
    end;
}
