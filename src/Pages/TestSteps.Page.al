page 76005 "GLC Test Steps"
{
    Caption = 'Test Steps';
    Editable = false;
    PageType = ListPart;
    SourceTable = "GLC Test Step";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(Description; Rec.Description)
                {
                    StyleExpr = LineStyle;
                    ToolTip = 'What this test step validates.';
                }
                field("Check Type"; Rec."Check Type")
                {
                    ToolTip = 'The check implementation assigned to this step.';
                }
                field("Last Run Date"; Rec."Last Run Date")
                {
                    ToolTip = 'Date this step was last executed.';
                }
                field("Last Run Success"; Rec."Last Run Success")
                {
                    ToolTip = 'Whether the last run produced zero failures.';
                }
                field(Successes; Rec.Successes)
                {
                    DrillDown = true;
                    DrillDownPageId = "GLC Test Result List";
                    ToolTip = 'Successful results from the last run.';
                }
                field(Warnings; Rec.Warnings)
                {
                    ToolTip = 'Warnings from the last run.';
                }
                field(Failures; Rec.Failures)
                {
                    DrillDown = true;
                    DrillDownPageId = "GLC Test Result List";
                    ToolTip = 'Failures from the last run.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(EditParameters)
            {
                Caption = 'Edit Parameters';
                Image = Setup;
                ToolTip = 'View and edit the parameters for this test step.';

                trigger OnAction()
                var
                    GLCCheckParams: Record "GLC Check Parameters";
                    GLCTestStep: Record "GLC Test Step";
                    ParamsCard: Page "GLC Check Parameters Card";
                begin
                    CurrPage.GetRecord(GLCTestStep);
                    if not GLCCheckParams.Get(GLCTestStep."Category Id", GLCTestStep."Subcategory Id", GLCTestStep.Id) then begin
                        GLCCheckParams.Init();
                        GLCCheckParams."Category Id" := GLCTestStep."Category Id";
                        GLCCheckParams."Subcategory Id" := GLCTestStep."Subcategory Id";
                        GLCCheckParams."Test Step Id" := GLCTestStep.Id;
                        GLCCheckParams.Insert(true);
                    end;
                    ParamsCard.SetRecord(GLCCheckParams);
                    ParamsCard.RunModal();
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
