table 76006 "GLC Cue"
{
    Caption = 'GLC Cue';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(10; "Total Checks"; Integer)
        {
            CalcFormula = count("GLC Test Step");
            Caption = 'Total Checks';
            Editable = false;
            FieldClass = FlowField;
        }
        field(11; "Passing Checks"; Integer)
        {
            CalcFormula = count("GLC Test Step" where("Last Run Success" = const(true)));
            Caption = 'Passing Checks';
            Editable = false;
            FieldClass = FlowField;
        }
        field(12; "Failing Checks"; Integer)
        {
            CalcFormula = count("GLC Test Step" where("Last Run Success" = const(false)));
            Caption = 'Failing Checks';
            Editable = false;
            FieldClass = FlowField;
        }
        field(13; "Total Failures"; Integer)
        {
            CalcFormula = count("GLC Test Result" where("Result Type" = const(Failure)));
            Caption = 'Total Failures';
            Editable = false;
            FieldClass = FlowField;
        }
        field(14; "Total Warnings"; Integer)
        {
            CalcFormula = count("GLC Test Result" where("Result Type" = const(Warning)));
            Caption = 'Total Warnings';
            Editable = false;
            FieldClass = FlowField;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}
