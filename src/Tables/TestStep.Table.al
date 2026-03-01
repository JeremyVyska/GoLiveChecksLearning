table 76002 "GLC Test Step"
{
    Caption = 'GLC Test Step';
    DataClassification = SystemMetadata;
    DrillDownPageId = "GLC Test Steps";
    LookupPageId = "GLC Test Steps";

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
        field(3; Id; Integer)
        {
            Caption = 'Id';
        }
        field(10; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(20; "Check Type"; Enum "GLC Check Type")
        {
            Caption = 'Check Type';
        }
        field(30; "Last Run Date"; Date)
        {
            Caption = 'Last Run Date';
        }
        field(31; "Last Run Success"; Boolean)
        {
            Caption = 'Last Run Success';
        }
        field(1000; Results; Integer)
        {
            CalcFormula = count("GLC Test Result" where(
                "Category Id" = field("Category Id"),
                "Subcategory Id" = field("Subcategory Id"),
                "Test Step Id" = field(Id)));
            Caption = 'Results';
            Editable = false;
            FieldClass = FlowField;
        }
        field(1001; Successes; Integer)
        {
            CalcFormula = count("GLC Test Result" where(
                "Category Id" = field("Category Id"),
                "Subcategory Id" = field("Subcategory Id"),
                "Test Step Id" = field(Id),
                "Result Type" = const(Success)));
            Caption = 'Successes';
            Editable = false;
            FieldClass = FlowField;
        }
        field(1002; Failures; Integer)
        {
            CalcFormula = count("GLC Test Result" where(
                "Category Id" = field("Category Id"),
                "Subcategory Id" = field("Subcategory Id"),
                "Test Step Id" = field(Id),
                "Result Type" = const(Failure)));
            Caption = 'Failures';
            Editable = false;
            FieldClass = FlowField;
        }
        field(1003; Warnings; Integer)
        {
            CalcFormula = count("GLC Test Result" where(
                "Category Id" = field("Category Id"),
                "Subcategory Id" = field("Subcategory Id"),
                "Test Step Id" = field(Id),
                "Result Type" = const(Warning)));
            Caption = 'Warnings';
            Editable = false;
            FieldClass = FlowField;
        }
    }

    keys
    {
        key(PK; "Category Id", "Subcategory Id", Id)
        {
            Clustered = true;
        }
        key(Description; Description) { }
    }

    trigger OnInsert()
    begin
        if Rec.Id = 0 then
            Rec.Id := GetNextId();
    end;

    local procedure GetNextId(): Integer
    var
        GLCTestStep: Record "GLC Test Step";
    begin
        GLCTestStep.SetRange("Category Id", Rec."Category Id");
        GLCTestStep.SetRange("Subcategory Id", Rec."Subcategory Id");
        GLCTestStep.ReadIsolation(IsolationLevel::UpdLock);
        GLCTestStep.SetLoadFields(Id);
        if GLCTestStep.FindLast() then
            exit(GLCTestStep.Id + 1);
        exit(1);
    end;
}
