page 76002 "GLC Categories List"
{
    ApplicationArea = All;
    Caption = 'Go-Live Checklist Categories';
    CardPageId = "GLC Category Card";
    Editable = false;
    PageType = List;
    SourceTable = "GLC Category";
    UsageCategory = Tasks;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(Id; Rec.Id)
                {
                    ToolTip = 'The category identifier.';
                    Visible = false;
                }
                field(Description; Rec.Description)
                {
                    StyleExpr = LineStyle;
                    ToolTip = 'The name of this check category.';
                }
                field(Successes; Rec.Successes)
                {
                    ToolTip = 'Number of results that passed on the last run.';
                }
                field(Warnings; Rec.Warnings)
                {
                    ToolTip = 'Number of results flagged as warnings on the last run.';
                }
                field(Failures; Rec.Failures)
                {
                    ToolTip = 'Number of results that failed on the last run.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunAllTests)
            {
                Caption = 'Run All Checks';
                Image = CheckList;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                PromotedOnly = true;
                RunObject = codeunit "GLC Check Runner";
                ToolTip = 'Runs all checks across every category.';
            }
            action(RunSelectedTests)
            {
                Caption = 'Run Selected Category';
                Image = CheckList;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                PromotedOnly = true;
                ToolTip = 'Runs all checks in the selected category.';

                trigger OnAction()
                var
                    GLCCategory: Record "GLC Category";
                    GLCCheckRunner: Codeunit "GLC Check Runner";
                begin
                    CurrPage.GetRecord(GLCCategory);
                    GLCCheckRunner.SetCategoryFilter(GLCCategory);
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
