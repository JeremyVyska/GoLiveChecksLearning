/// <summary>
/// Determines how GLC Check Parameters."Filter Text" is applied when a check iterates records.
///
/// Extensible = true — module authors can add their own filter strategies.
///
/// The Implementation binding wires each value to a codeunit that implements IGLCRecordFilter.
/// Checks call: Filter := Params."Filter Type"; Filter.ApplyFilter(RecRef, Params."Filter Text");
/// </summary>
enum 76001 "GLC Filter Type" implements "IGLCRecordFilter"
{
    Extensible = true;

    value(0; AllInclusive)
    {
        Caption = 'All Records';
        Implementation = "IGLCRecordFilter" = "GLC Filter All";
    }
    value(1; PKFilter)
    {
        Caption = 'Primary Key Filter';
        Implementation = "IGLCRecordFilter" = "GLC Filter PK";
    }
    value(2; ComplexFilter)
    {
        Caption = 'Complex Filter';
        Implementation = "IGLCRecordFilter" = "GLC Filter Complex";
    }
}
