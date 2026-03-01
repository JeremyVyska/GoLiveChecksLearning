/// <summary>
/// Implemented by each check codeunit, dispatched via the GLC Check Type enum.
///
/// FRAMEWORK CONTRACT:
///   Run()         — executes the check; writes to GLC Result Handler (SingleInstance).
///                   Called directly by GLC Check Runner for non-rollback checks.
///                   Also called by GLC Transactional Test Stub when running in isolation.
///   RunRollback() — wraps Run() inside a rolled-back transaction via the Transactional Runner.
///                   Default pattern: call GLCUtilities.RunInIsolation() with your enum value.
///                   Only invoked when RequiresRollback() returns true.
///   RequiresRollback() — return true for checks that post/modify BC data.
///   GetDefaultParameters() — called at install time to seed the GLC Check Parameters record.
///   GetArea()     — functional area for display grouping.
///   GetDescription() — short description shown in the UI and docs.
/// </summary>
interface "IGLCCheck"
{
    procedure RunWithWrite(var Params: Record "GLC Check Parameters"): Boolean;

    procedure RunRollback(var Params: Record "GLC Check Parameters"): Boolean;

    procedure RequiresRollback(): Boolean;

    procedure GetDefaultParameters(var Params: Record "GLC Check Parameters");

    procedure GetArea(): Enum "GLC Check Area";

    procedure GetDescription(): Text[250];
}
