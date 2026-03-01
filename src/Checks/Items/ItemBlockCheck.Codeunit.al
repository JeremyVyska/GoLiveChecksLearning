/// <summary>
/// Validates that the number of blocked and unblocked items matches
/// the expected counts from migration.
///
/// WHY THIS MATTERS AT GO-LIVE:
/// Same principle as the customer block check — if your item count doesn't match
/// your migration spec, records are either missing, duplicated, or incorrectly
/// blocked/unblocked. A wrong item count means your inventory opening balances
/// will also be wrong.
///
/// PARAMETERS:
///   Decimal1 — Expected number of unblocked (active) items
///   Decimal2 — Expected number of blocked items
/// </summary>
codeunit 76050 "GLC Item Block Check" implements "IGLCCheck"
{
    procedure RunWithWrite(var Params: Record "GLC Check Parameters"): Boolean
    var
        Item: Record Item;
        ResultHandler: Codeunit "GLC Result Handler";
        ActualBlocked, ActualUnblocked : Integer;
        ExpectedBlocked, ExpectedUnblocked : Integer;
        ExpectedUnblockedItemsLbl: Label 'Expected %1 unblocked items, found %2.', Comment = '%1 = Expected count, %2 = Actual count';
        UnblockedItemCountCorrectLbl: Label 'Unblocked item count correct: %1.', Comment = '%1 = Actual count';
        ExpectedBlockedItemsLbl: Label 'Expected %1 blocked items, found %2.', Comment = '%1 = Expected count, %2 = Actual count';
        BlockedItemCountCorrectLbl: Label 'Blocked item count correct: %1.', Comment = '%1 = Actual count';
    begin
        ExpectedUnblocked := Round(Params.Decimal1, 1);
        ExpectedBlocked := Round(Params.Decimal2, 1);

        Item.SetRange(Blocked, false);
        ActualUnblocked := Item.Count();

        Item.SetRange(Blocked, true);
        ActualBlocked := Item.Count();

        if ActualUnblocked <> ExpectedUnblocked then
            ResultHandler.CacheError(
                StrSubstNo(ExpectedUnblockedItemsLbl, ExpectedUnblocked, ActualUnblocked))
        else
            ResultHandler.CacheResult(
                StrSubstNo(UnblockedItemCountCorrectLbl, ActualUnblocked));

        if ActualBlocked <> ExpectedBlocked then
            ResultHandler.CacheError(
                StrSubstNo(ExpectedBlockedItemsLbl, ExpectedBlocked, ActualBlocked))
        else
            ResultHandler.CacheResult(
                StrSubstNo(BlockedItemCountCorrectLbl, ActualBlocked));

        exit(true);
    end;

    procedure RunRollback(var Params: Record "GLC Check Parameters"): Boolean
    var
        U: Codeunit "GLC Utilities";
    begin
        U.RunInIsolation("GLC Check Type"::ItemBlockCount, Params);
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
        exit("GLC Check Area"::Items);
    end;

    procedure GetDescription(): Text[250]
    begin
        exit('Validates the number of blocked and unblocked items matches the expected counts from migration. Set Decimal1 = expected unblocked, Decimal2 = expected blocked.');
    end;
}
