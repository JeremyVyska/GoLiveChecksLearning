table 76001 "GLC Subcategory"
{
    Caption = 'GLC Subcategory';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Category Id"; Integer)
        {
            Caption = 'Category Id';
            TableRelation = "GLC Category";
        }
        field(2; Id; Integer)
        {
            Caption = 'Id';
        }
        field(10; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(20; "Last Run Date"; Date)
        {
            Caption = 'Last Run Date';
        }
        field(1000; "Test Steps"; Integer)
        {
            CalcFormula = count("GLC Test Step" where("Category Id" = field("Category Id"), "Subcategory Id" = field(Id)));
            Caption = 'Test Steps';
            Editable = false;
            FieldClass = FlowField;
        }
        field(1010; Results; Integer)
        {
            CalcFormula = count("GLC Test Result" where("Category Id" = field("Category Id"), "Subcategory Id" = field(Id)));
            Caption = 'Results';
            Editable = false;
            FieldClass = FlowField;
        }
        field(1011; Successes; Integer)
        {
            CalcFormula = count("GLC Test Result" where("Category Id" = field("Category Id"), "Subcategory Id" = field(Id), "Result Type" = const(Success)));
            Caption = 'Successes';
            Editable = false;
            FieldClass = FlowField;
        }
        field(1012; Failures; Integer)
        {
            CalcFormula = count("GLC Test Result" where("Category Id" = field("Category Id"), "Subcategory Id" = field(Id), "Result Type" = const(Failure)));
            Caption = 'Failures';
            Editable = false;
            FieldClass = FlowField;
        }
        field(1013; Warnings; Integer)
        {
            CalcFormula = count("GLC Test Result" where("Category Id" = field("Category Id"), "Subcategory Id" = field(Id), "Result Type" = const(Warning)));
            Caption = 'Warnings';
            Editable = false;
            FieldClass = FlowField;
        }
    }

    keys
    {
        key(PK; "Category Id", Id)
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
        GLCSubcategory: Record "GLC Subcategory";
    begin
        GLCSubcategory.SetRange("Category Id", Rec."Category Id");
        GLCSubcategory.ReadIsolation(IsolationLevel::UpdLock);
        GLCSubcategory.SetLoadFields(Id);
        if GLCSubcategory.FindLast() then
            exit(GLCSubcategory.Id + 1);
        exit(1);
    end;
}
