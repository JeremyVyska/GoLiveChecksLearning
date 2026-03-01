/// <summary>
/// For every unblocked item × every standard location (no WMS, no in-transit),
/// attempts to post a positive inventory adjustment of 1 unit.
/// This verifies that item/location combinations are fully configured for posting.
///
/// WHY THIS MATTERS AT GO-LIVE:
/// A common last-minute change before go-live is enabling "Bin Mandatory" on a location
/// after the opening balance item journals have already been prepared — this silently
/// breaks every item journal line that has no Bin Code. This check catches that and any
/// other posting configuration gap (missing inventory posting setup, costing issues, etc.)
/// by actually attempting the post, then rolling back so no real ledger entries are created.
///
/// REQUIRES ROLLBACK: true — this check posts real BC transactions which are rolled back.
///
/// PARAMETERS: none — all unblocked items and all standard locations are tested by default.
/// </summary>
codeunit 76051 "GLC Item Pos Adj Check" implements "IGLCCheck"
{
    procedure RunWithWrite(var Params: Record "GLC Check Parameters"): Boolean
    var
        Item: Record Item;
        ItemJournalLine: Record "Item Journal Line";
        Location: Record Location;
        ResultHandler: Codeunit "GLC Result Handler";
        NoUnblockedItemsLbl: Label 'No unblocked items found for location %1.', Comment = '%1 = Location Code';
        ItemLocationErrorLbl: Label 'Item %1 / Location %2: %3', Comment = '%1 = Item No., %2 = Location Code, %3 = Error message';
        ItemLocationOKLbl: Label 'Item %1 / Location %2: positive adjustment OK.', Comment = '%1 = Item No., %2 = Location Code';
    begin
        Location.SetRange("Directed Put-away and Pick", false);
        Location.SetRange("Use As In-Transit", false);

        if not Location.FindSet() then begin
            ResultHandler.CacheWarning('No standard locations found. If all locations use Directed Put-away and Pick or are in-transit, this check cannot run.');
            exit(true);
        end;

        repeat
            Item.Reset();
            Item.SetRange(Blocked, false);
            if not Item.FindSet() then
                ResultHandler.CacheWarning(StrSubstNo(NoUnblockedItemsLbl, Location.Code))
            else
                repeat
                    Clear(ItemJournalLine);
                    ItemJournalLine.Init();
                    ItemJournalLine.Validate("Entry Type", "Item Journal Entry Type"::"Positive Adjmt.");
                    ItemJournalLine.Validate("Posting Date", WorkDate());
                    ItemJournalLine.Validate("Item No.", Item."No.");
                    ItemJournalLine.Validate("Location Code", Location.Code);
                    ItemJournalLine.Validate(Quantity, 1);
                    ItemJournalLine."Document No." := 'GLC-TEST';

                    if not TryPostLine(ItemJournalLine) then
                        ResultHandler.CacheError(
                            StrSubstNo(ItemLocationErrorLbl, Item."No.", Location.Code, GetLastErrorText()))
                    else
                        ResultHandler.CacheResult(
                            StrSubstNo(ItemLocationOKLbl, Item."No.", Location.Code));
                until Item.Next() < 1;
        until Location.Next() < 1;

        exit(true);
    end;

    [TryFunction]
    local procedure TryPostLine(var ItemJournalLine: Record "Item Journal Line")
    var
        ItemJnlPostLine: Codeunit "Item Jnl.-Post Line";
    begin
        ItemJnlPostLine.RunWithCheck(ItemJournalLine);
    end;

    procedure RunRollback(var Params: Record "GLC Check Parameters"): Boolean
    var
        U: Codeunit "GLC Utilities";
    begin
        U.RunInIsolation("GLC Check Type"::ItemPosAdjustment, Params);
        exit(true);
    end;

    procedure RequiresRollback(): Boolean
    begin
        exit(true);
    end;

    procedure GetDefaultParameters(var Params: Record "GLC Check Parameters")
    begin
        // No parameters — tests all unblocked items in all standard locations.
    end;

    procedure GetArea(): Enum "GLC Check Area"
    begin
        exit("GLC Check Area"::Items);
    end;

    procedure GetDescription(): Text[250]
    begin
        exit('Attempts a positive inventory adjustment for every unblocked item in every standard location. Catches missing posting setups, bin mandatory misconfigurations, and similar blocking issues. Transaction is rolled back.');
    end;
}
