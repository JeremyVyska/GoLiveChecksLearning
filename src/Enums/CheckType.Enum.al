/// <summary>
/// The central dispatch enum for go-live checks. Each value maps to one implementing codeunit.
///
/// HOW TO ADD A NEW CHECK (assignment pattern):
///   1. Create your implementing codeunit (see docs/Chapter02 or Chapter03 for the template).
///   2. Add a new enum value here pointing to your codeunit.
///   3. Create a module installer that registers the check and its default parameters.
///   4. That's it — the framework handles the rest.
///
/// Value spacing: use multiples of 10 for framework values. Partners/juniors use 1000+
/// to avoid collisions. If this is a fork, feel free to use any available value.
///
/// Extensible = true — module authors can add values via enum extension objects.
/// </summary>
enum 76000 "GLC Check Type" implements "IGLCCheck"
{
    Extensible = true;

    value(0; None)
    {
        Caption = 'None';
        Implementation = "IGLCCheck" = "GLC No Check";
    }
    value(10; GLAccTypeValidation)
    {
        Caption = 'G/L Account Type Validation';
        Implementation = "IGLCCheck" = "GLC GL Acc Type Check";
    }
    value(20; CustomerBlockCount)
    {
        Caption = 'Customer Block Count';
        Implementation = "IGLCCheck" = "GLC Customer Block Check";
    }
    value(30; ItemBlockCount)
    {
        Caption = 'Item Block Count';
        Implementation = "IGLCCheck" = "GLC Item Block Check";
    }
    value(40; ItemPosAdjustment)
    {
        Caption = 'Item Positive Adjustment';
        Implementation = "IGLCCheck" = "GLC Item Pos Adj Check";
    }
}
