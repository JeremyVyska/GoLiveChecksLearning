page 76004 "GLC Subcategories"
{
    Caption = 'Subcategories';
    Editable = false;
    PageType = ListPart;
    SourceTable = "GLC Subcategory";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(Id; Rec.Id)
                {
                    ToolTip = 'The subcategory identifier.';
                    Visible = false;
                }
                field(Description; Rec.Description)
                {
                    StyleExpr = LineStyle;
                    ToolTip = 'The name of this subcategory.';
                }
                field("Test Steps"; Rec."Test Steps")
                {
                    ToolTip = 'Number of test steps registered under this subcategory.';
                }
                field("Last Run Date"; Rec."Last Run Date")
                {
                    ToolTip = 'Date this subcategory was last run.';
                }
                field(Successes; Rec.Successes)
                {
                    ToolTip = 'Successful results from the last run.';
                }
                field(Warnings; Rec.Warnings)
                {
                    ToolTip = 'Warnings from the last run.';
                }
                field(Failures; Rec.Failures)
                {
                    ToolTip = 'Failures from the last run.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunSelected)
            {
                Caption = 'Run Selected Subcategory';
                Image = CheckList;
                ToolTip = 'Runs all checks in the selected subcategory.';

                trigger OnAction()
                var
                    GLCSubcategory: Record "GLC Subcategory";
                    GLCCheckRunner: Codeunit "GLC Check Runner";
                begin
                    CurrPage.GetRecord(GLCSubcategory);
                    GLCCheckRunner.SetSubcategoryFilter(GLCSubcategory);
                    GLCCheckRunner.Run();
                end;
            }
        }
    }

    var
        LineStyle: Text;

    trigger OnAfterGetRecord()
    var
        GLCUtilities: Codeunit "GLC Utilities";
    begin
        Rec.CalcFields(Successes, Failures);
        LineStyle := GLCUtilities.GetStyleText(Rec.Successes, Rec.Failures);
    end;
}
