page 76003 "GLC Category Card"
{
    Caption = 'Category';
    PageType = Card;
    SourceTable = "GLC Category";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';

                field(Id; Rec.Id)
                {
                    Editable = false;
                    ToolTip = 'The category identifier (auto-assigned).';
                }
                field(Description; Rec.Description)
                {
                    Editable = false;
                    ToolTip = 'The display name for this check category.';
                }
            }

            part(Subcategories; "GLC Subcategories")
            {
                Caption = 'Subcategories';
                SubPageLink = "Category Id" = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunSelected)
            {
                Caption = 'Run This Category';
                Image = CheckList;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                PromotedOnly = true;
                ToolTip = 'Runs all checks in this category.';

                trigger OnAction()
                var
                    GLCCheckRunner: Codeunit "GLC Check Runner";
                begin
                    GLCCheckRunner.SetCategoryFilter(Rec);
                    GLCCheckRunner.Run();
                end;
            }
        }
    }
}
