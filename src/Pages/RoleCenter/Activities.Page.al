page 76001 "GLC Activities"
{
    Caption = 'Activities';
    PageType = CardPart;
    RefreshOnActivate = true;
    SourceTable = "GLC Cue";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            cuegroup(Overview)
            {
                Caption = 'Check Overview';

                field("Total Checks"; Rec."Total Checks")
                {
                    ToolTip = 'Total number of registered test steps.';
                }
                field("Passing Checks"; Rec."Passing Checks")
                {
                    StyleExpr = PassingStyle;
                    ToolTip = 'Test steps whose last run produced zero failures.';
                }
                field("Failing Checks"; Rec."Failing Checks")
                {
                    StyleExpr = FailingStyle;
                    ToolTip = 'Test steps whose last run produced at least one failure.';
                }
            }

            cuegroup(Results)
            {
                Caption = 'Result Totals';

                field("Total Failures"; Rec."Total Failures")
                {
                    StyleExpr = FailingStyle;
                    ToolTip = 'Total failure results across all test steps from the last run.';
                }
                field("Total Warnings"; Rec."Total Warnings")
                {
                    StyleExpr = WarningStyle;
                    ToolTip = 'Total warning results across all test steps from the last run.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunAll)
            {
                Caption = 'Run All Checks';
                Image = CheckList;
                RunObject = codeunit "GLC Check Runner";
                ToolTip = 'Runs every registered check across all categories.';
            }
            action(OpenCategories)
            {
                Caption = 'View Categories';
                Image = List;
                RunObject = page "GLC Categories List";
                ToolTip = 'Opens the full list of check categories.';
            }
        }
    }

    var
        FailingStyle: Text;
        PassingStyle: Text;
        WarningStyle: Text;

    trigger OnOpenPage()
    begin
        if not Rec.Get('') then begin
            Rec.Init();
            Rec."Primary Key" := '';
            Rec.Insert();
        end;
        Rec.CalcFields("Total Checks", "Passing Checks", "Failing Checks", "Total Failures", "Total Warnings");
        SetStyles();
    end;

    trigger OnAfterGetRecord()
    begin
        Rec.CalcFields("Total Checks", "Passing Checks", "Failing Checks", "Total Failures", "Total Warnings");
        SetStyles();
    end;

    local procedure SetStyles()
    begin
        if Rec."Failing Checks" > 0 then
            FailingStyle := 'Unfavorable'
        else
            FailingStyle := 'Favorable';

        if Rec."Passing Checks" = Rec."Total Checks" then
            PassingStyle := 'Favorable'
        else
            PassingStyle := 'Standard';

        if Rec."Total Warnings" > 0 then
            WarningStyle := 'Ambiguous'
        else
            WarningStyle := 'Standard';
    end;
}
