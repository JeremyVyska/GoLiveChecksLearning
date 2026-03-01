permissionset 76000 "GLC All"
{
    Assignable = true;
    Caption = 'GoLive Checks - All';

    Permissions =
        tabledata "GLC Category" = RIMD,
        tabledata "GLC Check Parameters" = RIMD,
        tabledata "GLC Cue" = RIMD,
        tabledata "GLC Parameter Label" = RIMD,
        tabledata "GLC Subcategory" = RIMD,
        tabledata "GLC Test Result" = RIMD,
        tabledata "GLC Test Step" = RIMD,
        codeunit "GLC Check Runner" = X,
        codeunit "GLC Customer Block Check" = X,
        codeunit "GLC Filter All" = X,
        codeunit "GLC Filter Complex" = X,
        codeunit "GLC Filter PK" = X,
        codeunit "GLC GL Acc Type Check" = X,
        codeunit "GLC GL Module Installer" = X,
        codeunit "GLC Installation" = X,
        codeunit "GLC Item Block Check" = X,
        codeunit "GLC Item Pos Adj Check" = X,
        codeunit "GLC Items Module Installer" = X,
        codeunit "GLC No Check" = X,
        codeunit "GLC Parameter Provider" = X,
        codeunit "GLC Result Handler" = X,
        codeunit "GLC Sales Module Installer" = X,
        codeunit "GLC Transactional Runner" = X,
        codeunit "GLC Transactional Test Stub" = X,
        codeunit "GLC Utilities" = X,
        page "GLC Activities" = X,
        page "GLC Categories List" = X,
        page "GLC Category Card" = X,
        page "GLC Check Parameters Card" = X,
        page "GLC Parameter Labels FactBox" = X,
        page "GLC Role Center" = X,
        page "GLC Subcategories" = X,
        page "GLC Test Result List" = X,
        page "GLC Test Steps" = X;
}
