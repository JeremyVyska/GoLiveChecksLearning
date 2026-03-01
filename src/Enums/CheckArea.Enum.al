/// <summary>
/// Functional area that a check belongs to. Used for display grouping.
/// Extensible = true so module authors can add their own areas without modifying this file.
/// </summary>
enum 76003 "GLC Check Area"
{
    Extensible = true;

    value(0; Unspecified) { Caption = 'Unspecified'; }
    value(10; GeneralLedger) { Caption = 'General Ledger'; }
    value(20; Sales) { Caption = 'Sales'; }
    value(30; Purchasing) { Caption = 'Purchasing'; }
    value(40; Items) { Caption = 'Items'; }
    value(50; Inventory) { Caption = 'Inventory'; }
    value(60; Warehouse) { Caption = 'Warehouse'; }
    value(70; Finance) { Caption = 'Finance'; }
    value(80; HR) { Caption = 'Human Resources'; }
}
