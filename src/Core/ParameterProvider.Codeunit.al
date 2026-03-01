/// <summary>
/// SingleInstance handoff object used by the rollback execution path.
///
/// Problem: Codeunit.Run() is parameterless — you can't pass arguments directly
/// to a codeunit when invoking it by ID or via a test runner.
///
/// Solution: Before running GLC Transactional Runner, the check's RunRollback() stores
/// the check type and params here via SetCheckAndParams(). GLC Transactional Test Stub
/// then reads them back via GetCheckType() / GetParams() to reconstruct the call.
///
/// This is the same pattern GLC Result Handler uses for outputs, applied to inputs.
/// Being SingleInstance, it survives across the test runner boundary.
///
/// ClearData() is called by GLCUtilities.RunInIsolation() after the runner returns.
/// </summary>
codeunit 76004 "GLC Parameter Provider"
{
    SingleInstance = true;

    var
        CurrentParams: Record "GLC Check Parameters";
        CurrentCheckType: Enum "GLC Check Type";

    procedure SetCheckAndParams(CheckType: Enum "GLC Check Type"; var Params: Record "GLC Check Parameters")
    begin
        CurrentCheckType := CheckType;
        CurrentParams := Params;
    end;

    procedure GetCheckType(): Enum "GLC Check Type"
    begin
        exit(CurrentCheckType);
    end;

    procedure GetParams(): Record "GLC Check Parameters"
    begin
        exit(CurrentParams);
    end;

    internal procedure ClearData()
    begin
        Clear(CurrentCheckType);
        Clear(CurrentParams);
    end;
}
