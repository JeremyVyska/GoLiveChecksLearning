/// <summary>
/// Validates that every G/L account is classified on the correct side of the
/// Income Statement / Balance Sheet boundary.
///
/// A common go-live data quality issue: accounts added mid-chart without flipping
/// the Income/Balance field produce incorrect financial statements.
///
/// PARAMETERS:
///   Code1 — Last account number classified as Balance Sheet (e.g. '5999')
///   Code2 — First account number classified as Income Statement (e.g. '6000')
///
/// LOGIC:
///   Balance Sheet accounts must be numbered less than or equal to Code1.
///   Income Statement accounts must be numbered greater than or equal to Code2.
///   Anything violating this boundary is reported as a failure.
/// </summary>
codeunit 76030 "GLC GL Acc Type Check" implements "IGLCCheck"
{
    procedure RunWithWrite(var Params: Record "GLC Check Parameters"): Boolean
    var
        GLAccount: Record "G/L Account";
        ResultHandler: Codeunit "GLC Result Handler";
        FirstIncomeStmtNo: Code[20];
        LastBalanceSheetNo: Code[20];
        AccountClassificationCorrectLbl: Label 'Account %1 (%2): classification correct.', Comment = '%1 = G/L Account No., %2 = Income/Balance';
    begin
        LastBalanceSheetNo := Params.Code1;
        FirstIncomeStmtNo := Params.Code2;

        if (LastBalanceSheetNo = '') or (FirstIncomeStmtNo = '') then begin
            ResultHandler.CacheError(
                'Code1 (Last Balance Sheet No.) and Code2 (First Income Statement No.) must be set in parameters before running this check.');
            exit(false);
        end;

        if not GLAccount.FindSet() then begin
            ResultHandler.CacheWarning('No G/L accounts found.');
            exit(true);
        end;

        repeat
            if not CheckAccountBoundary(GLAccount, LastBalanceSheetNo, FirstIncomeStmtNo) then
                ResultHandler.CacheError(GetLastErrorText())
            else
                ResultHandler.CacheResult(
                    StrSubstNo(AccountClassificationCorrectLbl, GLAccount."No.", GLAccount."Income/Balance"));
        until GLAccount.Next() < 1;

        exit(true);
    end;

    [TryFunction]
    local procedure CheckAccountBoundary(var GLAccount: Record "G/L Account"; LastBalanceSheetNo: Code[20]; FirstIncomeStmtNo: Code[20])
    var
        Check: Record "G/L Account";
    begin
        if GLAccount."Income/Balance" = GLAccount."Income/Balance"::"Balance Sheet" then begin
            Check.FilterGroup(10);
            Check.SetFilter("No.", '..%1', LastBalanceSheetNo);
            Check.FilterGroup(0);
            Check.SetFilter("No.", '%1', GLAccount."No.");
            if Check.IsEmpty() then
                Error('Account %1 is marked Balance Sheet but is numbered after %2 (the balance sheet boundary).',
                    GLAccount."No.", LastBalanceSheetNo);
        end else begin
            Check.FilterGroup(10);
            Check.SetFilter("No.", '%1..', FirstIncomeStmtNo);
            Check.FilterGroup(0);
            Check.SetFilter("No.", '%1', GLAccount."No.");
            if Check.IsEmpty() then
                Error('Account %1 is marked Income Statement but is numbered before %2 (the income statement boundary).',
                    GLAccount."No.", FirstIncomeStmtNo);
        end;
    end;

    procedure RunRollback(var Params: Record "GLC Check Parameters"): Boolean
    var
        U: Codeunit "GLC Utilities";
    begin
        U.RunInIsolation("GLC Check Type"::GLAccTypeValidation, Params);
        exit(true);
    end;

    procedure RequiresRollback(): Boolean
    begin
        exit(false);
    end;

    procedure GetDefaultParameters(var Params: Record "GLC Check Parameters")
    begin
        // Set these to match your customer's chart of accounts boundary.
        Params.Code1 := '5999';  // Last Balance Sheet account
        Params.Code2 := '6000';  // First Income Statement account
    end;

    procedure GetArea(): Enum "GLC Check Area"
    begin
        exit("GLC Check Area"::GeneralLedger);
    end;

    procedure GetDescription(): Text[250]
    begin
        exit('Validates every G/L account is classified on the correct side of the Income Statement / Balance Sheet boundary defined by Code1 and Code2.');
    end;
}
