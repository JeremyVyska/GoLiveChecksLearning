/// <summary>
/// Implemented by filter codeunits, dispatched via the GLC Filter Type enum.
///
/// Used by check implementations to scope which records they iterate.
/// The check opens a RecordRef for its target table, then calls ApplyFilter()
/// passing Params."Filter Text" as the filter expression.
///
/// Example usage inside a check's Run() method:
///   RecRef.Open(Database::Customer);
///   Filter := Params."Filter Type";
///   Filter.ApplyFilter(RecRef, Params."Filter Text");
///   if RecRef.FindSet() then ...
///
/// For checks that always process all records, simply use GLC Filter Type::AllInclusive
/// in GetDefaultParameters() and ignore RecordRef in favor of direct record variables.
/// </summary>
interface "IGLCRecordFilter"
{
    /// <summary>
    /// Applies a filter to an already-opened RecordRef.
    /// FilterValue is the raw filter expression from GLC Check Parameters."Filter Text".
    /// Returns false if the filter could not be applied (e.g. invalid expression).
    /// </summary>
    procedure ApplyFilter(var RecRef: RecordRef; FilterValue: Text): Boolean;

    /// <summary>
    /// Returns a short description of what this filter type does.
    /// Displayed in the UI to help the consultant choose the right filter.
    /// </summary>
    procedure GetDescription(): Text[100];
}
