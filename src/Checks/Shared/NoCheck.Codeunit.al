/// <summary>
/// Implementation for GLC Check Type::None.
/// A placeholder — emits a warning so unconfigured steps are visible in results.
/// Module installers use this for steps that are registered but not yet implemented.
/// </summary>
codeunit 76020 "GLC No Check" implements "IGLCCheck"
{
    procedure RunWithWrite(var Params: Record "GLC Check Parameters"): Boolean
    var
        ResultHandler: Codeunit "GLC Result Handler";
    begin
        ResultHandler.CacheWarning('No check configured for this step. Assign a Check Type to implement it.');
        exit(true);
    end;

    procedure RunRollback(var Params: Record "GLC Check Parameters"): Boolean
    begin
        exit(true);
    end;

    procedure RequiresRollback(): Boolean
    begin
        exit(false);
    end;

    procedure GetDefaultParameters(var Params: Record "GLC Check Parameters")
    begin
        // No parameters needed.
    end;

    procedure GetArea(): Enum "GLC Check Area"
    begin
        exit("GLC Check Area"::Unspecified);
    end;

    procedure GetDescription(): Text[250]
    begin
        exit('Placeholder — no validation logic. Assign a real Check Type to this step to implement it.');
    end;
}
