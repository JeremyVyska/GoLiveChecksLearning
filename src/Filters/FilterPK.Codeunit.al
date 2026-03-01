/// <summary>
/// IGLCRecordFilter implementation for GLC Filter Type::PKFilter.
/// Applies FilterValue as a BC filter expression on the first field of the primary key.
/// Use standard BC filter syntax: e.g. "C00010|C00020" or "C00010..C00099".
/// </summary>
codeunit 76011 "GLC Filter PK" implements "IGLCRecordFilter"
{
    procedure ApplyFilter(var RecRef: RecordRef; FilterValue: Text): Boolean
    var
        FldRef: FieldRef;
        KeyRef: KeyRef;
    begin
        if FilterValue = '' then
            exit(true);

        KeyRef := RecRef.KeyIndex(1);
        FldRef := KeyRef.FieldIndex(1);
        FldRef.SetFilter(FilterValue);
        exit(true);
    end;

    procedure GetDescription(): Text[100]
    begin
        exit('Filter by primary key field. Supports standard BC filter syntax (e.g. A..Z, X|Y).');
    end;
}
