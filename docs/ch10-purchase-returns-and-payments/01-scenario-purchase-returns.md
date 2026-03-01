# 01 — Scenario: Closing the Purchase Cycle

## The Three Reverse Flows

**Purchase returns.** A vendor ships incorrect or damaged goods. A `Purchase Return Order`
is created, the goods are shipped back (`Return Shipment`), and a `Purchase Credit Memo`
is posted. This requires `Return Reason Codes` if that option is enabled in
`Purchase & Payables Setup` — the same dependency as the sales return flow.

**Purchase credit memos.** Used for price disputes, overcharges, and rebates. Posted via
`Purch.-Post` with `Document Type = Credit Memo`. Uses the purchase-side posting groups
in reverse. The `Vendor Posting Group`.`Payables Account` is debited, the purchase G/L
account is credited. If either is wrong, the credit memo posts to the wrong accounts.

**Vendor payments.** Posted as `Gen. Journal Line` with `Account Type = Vendor`,
`Document Type = Payment`. The balancing entry hits a bank account. The bank account
must be configured (posting group → G/L account). The payment journal template must
exist and have a `No. Series` and correct `Bal. Account Type`.

## The Applies-To Pattern

Vendor payments at go-live often need to apply to opening balance entries — the vendor
ledger entries created when opening balances were migrated (Chapter 5). If the
`Applies-to Doc. Type` / `Applies-to Doc. No.` mechanism is used, the test needs to
either supply a valid open entry or bypass the apply-to logic.

For this check, the simpler approach is correct: post a standalone payment (no apply-to)
to verify the payment posting infrastructure works. Whether the apply-to logic functions
correctly is a separate consulting validation that requires real data.

## The Debit/Credit Reversal

The double-entry for a vendor payment is worth understanding explicitly:

```
Debit:  Accounts Payable (Vendor Posting Group → Payables Account)
Credit: Bank Account     (Bank Account Posting Group → G/L Account)
```

In the `Gen. Journal Line`, `Amount` for a vendor payment is **negative** (it reduces
the vendor balance — a debit to payables). The balancing bank account entry is
**positive** (a credit to the bank G/L account).

Getting the sign wrong produces a journal that posts but creates an additional vendor
balance instead of reducing it. Your check should use the correct sign and verify in
the success message that a payment — not a charge — was simulated.
