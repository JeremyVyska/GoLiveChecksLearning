/// <summary>
/// Lets a consultant view and adjust the typed parameters for one test step.
/// Opened from the Edit Parameters action on GLC Test Steps (ListPart).
///
/// LAYOUT:
/// - General FastTab: the associated step description and check type (read-only context)
/// - Numeric / Code / Boolean / Date / Filter FastTabs: the editable parameter slots
/// - Parameter Guide FactBox: shows what each slot means for the current check type
///
/// The Parameter Guide is populated by module installers via
/// GLCUtilities.UpsertParameterLabel(). Slots with no registered label are still
/// editable — they simply won't appear in the guide.
/// </summary>
page 76007 "GLC Check Parameters Card"
{
    Caption = 'Check Parameters';
    PageType = Card;
    SourceTable = "GLC Check Parameters";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'Step';

                field(StepDescription; StepDescription)
                {
                    Caption = 'Test Step';
                    Editable = false;
                    ToolTip = 'The test step these parameters belong to.';
                }
                field(CurrentCheckTypeDisplay; CurrentCheckType)
                {
                    Caption = 'Check Type';
                    Editable = false;
                    ToolTip = 'The check implementation that will read these parameters.';
                }
            }

            group(NumericParams)
            {
                Caption = 'Numeric Parameters';

                field(Decimal1; Rec.Decimal1)
                {
                    ToolTip = 'Numeric parameter slot 1. See the Parameter Guide for what this means for the current check.';
                }
                field(Decimal2; Rec.Decimal2)
                {
                    ToolTip = 'Numeric parameter slot 2.';
                }
                field(Decimal3; Rec.Decimal3)
                {
                    ToolTip = 'Numeric parameter slot 3.';
                }
                field(Decimal4; Rec.Decimal4)
                {
                    ToolTip = 'Numeric parameter slot 4.';
                }
                field(Decimal5; Rec.Decimal5)
                {
                    ToolTip = 'Numeric parameter slot 5.';
                }
                field(Decimal6; Rec.Decimal6)
                {
                    ToolTip = 'Numeric parameter slot 6.';
                }
                field(Decimal7; Rec.Decimal7)
                {
                    ToolTip = 'Numeric parameter slot 7.';
                }
                field(Decimal8; Rec.Decimal8)
                {
                    ToolTip = 'Numeric parameter slot 8.';
                }
                field(Decimal9; Rec.Decimal9)
                {
                    ToolTip = 'Numeric parameter slot 9.';
                }
                field(Decimal10; Rec.Decimal10)
                {
                    ToolTip = 'Numeric parameter slot 10.';
                }
            }

            group(CodeParams)
            {
                Caption = 'Code Parameters';

                field(Code1; Rec.Code1)
                {
                    ToolTip = 'Code parameter slot 1 (max 20 characters). See the Parameter Guide for meaning.';
                }
                field(Code2; Rec.Code2)
                {
                    ToolTip = 'Code parameter slot 2.';
                }
                field(Code3; Rec.Code3)
                {
                    ToolTip = 'Code parameter slot 3.';
                }
                field(Code4; Rec.Code4)
                {
                    ToolTip = 'Code parameter slot 4.';
                }
            }

            group(BooleanParams)
            {
                Caption = 'Boolean Parameters';

                field(Boolean1; Rec.Boolean1)
                {
                    ToolTip = 'Boolean parameter slot 1. See the Parameter Guide for meaning.';
                }
                field(Boolean2; Rec.Boolean2)
                {
                    ToolTip = 'Boolean parameter slot 2.';
                }
                field(Boolean3; Rec.Boolean3)
                {
                    ToolTip = 'Boolean parameter slot 3.';
                }
                field(Boolean4; Rec.Boolean4)
                {
                    ToolTip = 'Boolean parameter slot 4.';
                }
                field(Boolean5; Rec.Boolean5)
                {
                    ToolTip = 'Boolean parameter slot 5.';
                }
            }

            group(DateParams)
            {
                Caption = 'Date Parameters';

                field(Date1; Rec.Date1)
                {
                    ToolTip = 'Date parameter slot 1. See the Parameter Guide for meaning.';
                }
                field(Date2; Rec.Date2)
                {
                    ToolTip = 'Date parameter slot 2.';
                }
            }

            group(FilterParams)
            {
                Caption = 'Filter';

                field("Filter Type"; Rec."Filter Type")
                {
                    ToolTip = 'Controls how Filter Text is applied: AllInclusive processes every record, PKFilter restricts by primary key, ComplexFilter uses a full BC filter expression.';
                }
                field("Filter Text"; Rec."Filter Text")
                {
                    MultiLine = true;
                    ToolTip = 'Filter expression passed to the check. Interpretation depends on Filter Type.';
                }
            }
        }

        area(factboxes)
        {
            part(ParameterGuide; "GLC Parameter Labels FactBox")
            {
                Caption = 'Parameter Guide';
            }
        }
    }

    var
        CurrentCheckType: Enum "GLC Check Type";
        StepDescription: Text[250];

    trigger OnAfterGetRecord()
    var
        GLCTestStep: Record "GLC Test Step";
    begin
        if GLCTestStep.Get(Rec."Category Id", Rec."Subcategory Id", Rec."Test Step Id") then begin
            CurrentCheckType := GLCTestStep."Check Type";
            StepDescription := GLCTestStep.Description;
        end else begin
            Clear(CurrentCheckType);
            StepDescription := '';
        end;
        CurrPage.ParameterGuide.Page.SetCheckType(CurrentCheckType);
    end;
}
