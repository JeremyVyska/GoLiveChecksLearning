/// <summary>
/// IGLCRecordFilter implementation for GLC Filter Type::ComplexFilter.
/// Applies FilterValue as a FILTERGROUP(0) view string on the RecordRef.
/// The filter string must be a valid BC GETVIEW / SETVIEW format.
///
/// Example Filter Text value:
///   WHERE(Blocked=FILTER(&lt;&gt; ))   — only non-blocked records
/// </summary>
codeunit 76012 "GLC Filter Complex" implements "IGLCRecordFilter"
{
    procedure ApplyFilter(var RecRef: RecordRef; FilterValue: Text): Boolean
    begin
        if FilterValue = '' then
            exit(true);

        RecRef.SetView(FilterValue);
        exit(true);
    end;

    procedure GetDescription(): Text[100]
    begin
        exit('Apply a full BC view filter string (GETVIEW format). Use for multi-field or complex conditions.');
    end;
}
