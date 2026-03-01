table 76000 "GLC Category"
{
    Caption = 'GLC Category';
    DataCaptionFields = Description;
    DataClassification = SystemMetadata;
    DrillDownPageId = "GLC Categories List";
    LookupPageId = "GLC Categories List";

    fields
    {
        field(1; Id; Integer)
        {
            Caption = 'Id';
        }
        field(10; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(1000; Results; Integer)
        {
            CalcFormula = count("GLC Test Result" where("Category Id" = field(Id)));
            Caption = 'Results';
            Editable = false;
            FieldClass = FlowField;
        }
        field(1001; Successes; Integer)
        {
            CalcFormula = count("GLC Test Result" where("Category Id" = field(Id), "Result Type" = const(Success)));
            Caption = 'Successes';
            Editable = false;
            FieldClass = FlowField;
        }
        field(1002; Failures; Integer)
        {
            CalcFormula = count("GLC Test Result" where("Category Id" = field(Id), "Result Type" = const(Failure)));
            Caption = 'Failures';
            Editable = false;
            FieldClass = FlowField;
        }
        field(1003; Warnings; Integer)
        {
            CalcFormula = count("GLC Test Result" where("Category Id" = field(Id), "Result Type" = const(Warning)));
            Caption = 'Warnings';
            Editable = false;
            FieldClass = FlowField;
        }
    }

    keys
    {
        key(PK; Id)
        {
            Clustered = true;
        }
        key(Description; Description) { }
    }
}
