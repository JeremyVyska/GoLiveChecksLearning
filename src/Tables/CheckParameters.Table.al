/// <summary>
/// Stores the typed parameters for a specific test step instance.
/// One record per test step, created at install time with defaults from
/// IGLCCheck.GetDefaultParameters() and editable by the consultant before running.
///
/// PARAMETER SLOTS — what each slot means is registered in GLC Parameter Label
/// by each check's module installer. Slot names: Decimal1..Decimal10, Code1..Code4,
/// Boolean1..Boolean5, Date1..Date2, Filter Type, Filter Text.
///
/// FILTER FIELDS — Filter Type controls how Filter Text is applied.
///   AllInclusive : no filter, process all records
///   PKFilter     : filter by primary key value(s) using standard BC filter syntax
///   ComplexFilter: arbitrary BC filter expression
/// </summary>
table 76004 "GLC Check Parameters"
{
    Caption = 'GLC Check Parameters';
    DataClassification = SystemMetadata;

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
        }
        field(3; "Test Step Id"; Integer)
        {
            Caption = 'Test Step Id';
        }

        // --- Numeric parameters ---
        field(100; Decimal1; Decimal) { Caption = 'Decimal 1'; }
        field(101; Decimal2; Decimal) { Caption = 'Decimal 2'; }
        field(102; Decimal3; Decimal) { Caption = 'Decimal 3'; }
        field(103; Decimal4; Decimal) { Caption = 'Decimal 4'; }
        field(104; Decimal5; Decimal) { Caption = 'Decimal 5'; }
        field(105; Decimal6; Decimal) { Caption = 'Decimal 6'; }
        field(106; Decimal7; Decimal) { Caption = 'Decimal 7'; }
        field(107; Decimal8; Decimal) { Caption = 'Decimal 8'; }
        field(108; Decimal9; Decimal) { Caption = 'Decimal 9'; }
        field(109; Decimal10; Decimal) { Caption = 'Decimal 10'; }

        // --- Code parameters ---
        field(200; Code1; Code[20]) { Caption = 'Code 1'; }
        field(201; Code2; Code[20]) { Caption = 'Code 2'; }
        field(202; Code3; Code[20]) { Caption = 'Code 3'; }
        field(203; Code4; Code[20]) { Caption = 'Code 4'; }

        // --- Boolean parameters ---
        field(300; Boolean1; Boolean) { Caption = 'Boolean 1'; }
        field(301; Boolean2; Boolean) { Caption = 'Boolean 2'; }
        field(302; Boolean3; Boolean) { Caption = 'Boolean 3'; }
        field(303; Boolean4; Boolean) { Caption = 'Boolean 4'; }
        field(304; Boolean5; Boolean) { Caption = 'Boolean 5'; }

        // --- Date parameters ---
        field(400; Date1; Date) { Caption = 'Date 1'; }
        field(401; Date2; Date) { Caption = 'Date 2'; }

        // --- Filter ---
        field(500; "Filter Type"; Enum "GLC Filter Type")
        {
            Caption = 'Filter Type';
        }
        field(501; "Filter Text"; Text[2048])
        {
            Caption = 'Filter Text';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Category Id", "Subcategory Id", "Test Step Id")
        {
            Clustered = true;
        }
    }
}
