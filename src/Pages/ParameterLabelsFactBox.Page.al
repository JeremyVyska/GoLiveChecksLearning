/// <summary>
/// FactBox that shows which parameter slots a given check uses and what each slot means.
/// The parent card (GLC Check Parameters Card) calls SetCheckType() in OnAfterGetRecord
/// to filter this list to the relevant check. Read-only — labels are registered by each
/// module installer via UpsertParameterLabel().
/// </summary>
page 76008 "GLC Parameter Labels FactBox"
{
    Caption = 'Parameter Guide';
    Editable = false;
    PageType = ListPart;
    SourceTable = "GLC Parameter Label";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Parameter Slot"; Rec."Parameter Slot")
                {
                    ToolTip = 'The slot name in GLC Check Parameters (e.g. Decimal1, Code1).';
                }
                field("Label"; Rec.Label)
                {
                    ToolTip = 'Human-readable name for this parameter slot.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Explains what value to enter in this slot.';
                }
                field(Required; Rec.Required)
                {
                    ToolTip = 'Whether this parameter must be set before running the check.';
                }
            }
        }
    }

    procedure SetCheckType(NewCheckType: Enum "GLC Check Type")
    begin
        Rec.SetRange("Check Type", NewCheckType);
        CurrPage.Update(false);
    end;
}
