/// <summary>
/// Registers the Sales and Customer Readiness category, subcategories, and test steps.
/// Called once per company on app install via OnInstallGLCChecksPerCompany.
///
/// Real checks: Customer Block Count.
/// Placeholder steps: future assignment targets for the junior.
/// </summary>
codeunit 76041 "GLC Sales Module Installer"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"GLC Installation", 'OnInstallGLCChecksPerCompany', '', false, false)]
    local procedure Register()
    var
        GLCCheckParameters: Record "GLC Check Parameters";
        GLCUtilities: Codeunit "GLC Utilities";
        CategoryId, StepId, SubcategoryId : Integer;
        Check: Interface "IGLCCheck";
    begin
        CategoryId := GLCUtilities.UpsertCategory('Sales and Customer Readiness', 20);

        // --- Customer counts ---
        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Customer Counts (Blocked / Unblocked)');
        StepId := GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Validate Customer Counts',
            "GLC Check Type"::CustomerBlockCount, "GLC Filter Type"::AllInclusive);
        Check := "GLC Check Type"::CustomerBlockCount;
        Clear(GLCCheckParameters);
        Check.GetDefaultParameters(GLCCheckParameters);
        GLCUtilities.UpsertCheckParameters(CategoryId, SubcategoryId, StepId, GLCCheckParameters);
        GLCUtilities.UpsertParameterLabel("GLC Check Type"::CustomerBlockCount, 'Decimal1',
            'Expected Unblocked',
            'Expected number of active (unblocked) customers after migration. Set this before running.',
            true);
        GLCUtilities.UpsertParameterLabel("GLC Check Type"::CustomerBlockCount, 'Decimal2',
            'Expected Blocked',
            'Expected number of blocked customers after migration.',
            false);

        // --- Placeholder subcategories (future checks) ---
        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Customer Posting Groups');
        GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Validate Customer Posting Groups',
            "GLC Check Type"::None, "GLC Filter Type"::AllInclusive);

        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Customers - G/L Invoicing');
        GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Post G/L Invoice per Customer',
            "GLC Check Type"::None, "GLC Filter Type"::AllInclusive);

        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Customers - Item Orders');
        GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Post Sales Order per Customer',
            "GLC Check Type"::None, "GLC Filter Type"::AllInclusive);

        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Customers - Payment Receipt');
        GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Post Cash Receipt per Customer',
            "GLC Check Type"::None, "GLC Filter Type"::AllInclusive);

        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Customers - Credits');
        GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Post Credit Memo per Customer',
            "GLC Check Type"::None, "GLC Filter Type"::AllInclusive);
    end;
}
