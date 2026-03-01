/// <summary>
/// Validates that the number of blocked and unblocked customers matches
/// the expected counts from migration.
///
/// WHY THIS MATTERS AT GO-LIVE:
/// When migrating from a legacy system, you know exactly how many active customers
/// you should have. If the count is wrong, records were either over-migrated (inactive
/// customers brought across as active) or under-migrated (active customers missing or
/// incorrectly blocked). Both scenarios cause transactional problems after go-live.
///
/// PARAMETERS:
///   Decimal1 — Expected number of unblocked (active) customers
///   Decimal2 — Expected number of blocked customers
///
/// Set both parameters to 0 on first install. Update them to match your migration
/// spec before running the check.
/// </summary>
codeunit 76040 "GLC Customer Block Check" implements "IGLCCheck"
{
    procedure RunWithWrite(var Params: Record "GLC Check Parameters"): Boolean
    var
        Customer: Record Customer;
        ResultHandler: Codeunit "GLC Result Handler";
        ActualBlocked, ActualUnblocked : Integer;
        ExpectedBlocked, ExpectedUnblocked : Integer;
        ExpectedUnblockedCustomersLbl: Label 'Expected %1 unblocked customers, found %2.', Comment = '%1 = Expected count, %2 = Actual count';
        UnblockedCustomerCountCorrectLbl: Label 'Unblocked customer count correct: %1.', Comment = '%1 = Actual count';
        ExpectedBlockedCustomersLbl: Label 'Expected %1 blocked customers, found %2.', Comment = '%1 = Expected count, %2 = Actual count';
        BlockedCustomerCountCorrectLbl: Label 'Blocked customer count correct: %1.', Comment = '%1 = Actual count';
    begin
        ExpectedUnblocked := Round(Params.Decimal1, 1);
        ExpectedBlocked := Round(Params.Decimal2, 1);

        Customer.SetRange(Blocked, Customer.Blocked::" ");
        ActualUnblocked := Customer.Count();

        Customer.SetFilter(Blocked, '<>%1', Customer.Blocked::" ");
        ActualBlocked := Customer.Count();

        if ActualUnblocked <> ExpectedUnblocked then
            ResultHandler.CacheError(
                StrSubstNo(ExpectedUnblockedCustomersLbl, ExpectedUnblocked, ActualUnblocked))
        else
            ResultHandler.CacheResult(
                StrSubstNo(UnblockedCustomerCountCorrectLbl, ActualUnblocked));

        if ActualBlocked <> ExpectedBlocked then
            ResultHandler.CacheError(
                StrSubstNo(ExpectedBlockedCustomersLbl, ExpectedBlocked, ActualBlocked))
        else
            ResultHandler.CacheResult(
                StrSubstNo(BlockedCustomerCountCorrectLbl, ActualBlocked));

        exit(true);
    end;

    procedure RunRollback(var Params: Record "GLC Check Parameters"): Boolean
    var
        U: Codeunit "GLC Utilities";
    begin
        U.RunInIsolation("GLC Check Type"::CustomerBlockCount, Params);
        exit(true);
    end;

    procedure RequiresRollback(): Boolean
    begin
        exit(false);
    end;

    procedure GetDefaultParameters(var Params: Record "GLC Check Parameters")
    begin
        Params.Decimal1 := 0;
        Params.Decimal2 := 0;
    end;

    procedure GetArea(): Enum "GLC Check Area"
    begin
        exit("GLC Check Area"::Sales);
    end;

    procedure GetDescription(): Text[250]
    begin
        exit('Validates the number of blocked and unblocked customers matches the expected counts from migration. Set Decimal1 = expected unblocked, Decimal2 = expected blocked.');
    end;
}
