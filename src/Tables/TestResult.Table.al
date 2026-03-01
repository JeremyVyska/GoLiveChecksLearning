table 76003 "GLC Test Result"
{
    Caption = 'GLC Test Result';
    DataClassification = SystemMetadata;
    DrillDownPageId = "GLC Test Result List";
    LookupPageId = "GLC Test Result List";

    fields
    {
        field(1; "Category Id"; Integer)
        {
            Caption = 'Category Id';
            TableRelation = "GLC Category";
        }
        field(2; "Subcategory Id"; Integer)
        {
            Caption = 'Subcategory Id';
            TableRelation = "GLC Subcategory".Id where("Category Id" = field("Category Id"));
        }
        field(3; "Test Step Id"; Integer)
        {
            Caption = 'Test Step Id';
        }
        field(4; Id; Integer)
        {
            Caption = 'Id';
        }
        field(100; "Result Type"; Enum "GLC Result Type")
        {
            Caption = 'Result Type';
        }
        field(101; "Result Text"; Text[2048])
        {
            Caption = 'Result Text';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Category Id", "Subcategory Id", "Test Step Id", Id)
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        if Rec.Id = 0 then
            Rec.Id := GetNextId();
    end;

    local procedure GetNextId(): Integer
    var
        GLCTestResult: Record "GLC Test Result";
    begin
        GLCTestResult.SetRange("Category Id", Rec."Category Id");
        GLCTestResult.SetRange("Subcategory Id", Rec."Subcategory Id");
        GLCTestResult.SetRange("Test Step Id", Rec."Test Step Id");
        GLCTestResult.ReadIsolation(IsolationLevel::UpdLock);
        GLCTestResult.SetLoadFields(Id);
        if GLCTestResult.FindLast() then
            exit(GLCTestResult.Id + 1);
        exit(1);
    end;
}
