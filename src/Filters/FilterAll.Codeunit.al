/// <summary>
/// IGLCRecordFilter implementation for GLC Filter Type::AllInclusive.
/// Applies no filter — the check processes every record in the table.
/// FilterValue is ignored.
/// </summary>
codeunit 76010 "GLC Filter All" implements "IGLCRecordFilter"
{
    procedure ApplyFilter(var RecRef: RecordRef; FilterValue: Text): Boolean
    begin
        // No filter applied — all records included.
        exit(true);
    end;

    procedure GetDescription(): Text[100]
    begin
        exit('All records — no filter applied.');
    end;
}
