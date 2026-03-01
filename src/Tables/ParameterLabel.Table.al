/// <summary>
/// Stores human-readable labels for each GLC Check Parameters slot, per check type.
/// Populated by module installers via GLCUtilities.UpsertParameterLabel().
///
/// Valid slot names: Decimal1..Decimal10, Code1..Code4, Boolean1..Boolean5,
///                   Date1, Date2, FilterType, FilterText
///
/// Used by GLC Check Parameters Card to help consultants understand what to enter.
/// </summary>
table 76005 "GLC Parameter Label"
{
    Caption = 'GLC Parameter Label';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Check Type"; Enum "GLC Check Type")
        {
            Caption = 'Check Type';
        }
        field(2; "Parameter Slot"; Text[30])
        {
            Caption = 'Parameter Slot';
        }
        field(10; "Label"; Text[100])
        {
            Caption = 'Label';
        }
        field(11; Description; Text[250])
        {
            Caption = 'Description';
        }
        field(12; Required; Boolean)
        {
            Caption = 'Required';
        }
    }

    keys
    {
        key(PK; "Check Type", "Parameter Slot")
        {
            Clustered = true;
        }
    }
}
