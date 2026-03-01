profile "GLC Go-Live Profile"
{
    Caption = 'Go-Live Readiness';
    ProfileDescription = 'Dashboard and tooling for go-live readiness checks in Business Central.';
    RoleCenter = "GLC Role Center";
}

page 76000 "GLC Role Center"
{
    Caption = 'Go-Live Readiness';
    PageType = RoleCenter;
    ApplicationArea = All;

    layout
    {
        area(rolecenter)
        {
            part(Activities; "GLC Activities")
            {
            }
        }
    }

    actions
    {
        area(Sections)
        {
            group(Checks)
            {
                Caption = 'Checks';

                action(Categories)
                {
                    Caption = 'Check Categories';
                    Image = CheckList;
                    RunObject = page "GLC Categories List";
                    ToolTip = 'View all check categories and run checks.';
                }
            }
        }

        area(Embedding)
        {
            action(CategoriesNav)
            {
                Caption = 'Check Categories';
                Image = CheckList;
                RunObject = page "GLC Categories List";
                ToolTip = 'View all check categories.';
            }
        }
    }
}
