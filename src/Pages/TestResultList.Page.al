page 76006 "GLC Test Result List"
{
    ApplicationArea = All;
    Caption = 'Test Results';
    Editable = false;
    PageType = List;
    SourceTable = "GLC Test Result";
    UsageCategory = None;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Result Type"; Rec."Result Type")
                {
                    StyleExpr = LineStyle;
                    ToolTip = 'Whether this result is a success, warning, or failure.';
                }
                field("Result Text"; Rec."Result Text")
                {
                    ToolTip = 'The detail message produced by the check.';
                }
            }
        }
    }

    var
        LineStyle: Text;

    trigger OnAfterGetRecord()
    begin
        case Rec."Result Type" of
            Rec."Result Type"::Success:
                LineStyle := 'Favorable';
            Rec."Result Type"::Warning:
                LineStyle := 'Ambiguous';
            Rec."Result Type"::Failure:
                LineStyle := 'Unfavorable';
            else
                LineStyle := 'Standard';
        end;
    end;
}
