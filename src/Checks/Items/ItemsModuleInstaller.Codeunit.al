/// <summary>
/// Registers the Items and Inventory Readiness category, subcategories, and test steps.
/// Called once per company on app install via OnInstallGLCChecksPerCompany.
///
/// Real checks: Item Block Count, Item Positive Adjustment.
/// Placeholder steps: future assignment targets.
/// </summary>
codeunit 76052 "GLC Items Module Installer"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"GLC Installation", 'OnInstallGLCChecksPerCompany', '', false, false)]
    local procedure Register()
    var
        GLCCheckParams: Record "GLC Check Parameters";
        GLCUtilities: Codeunit "GLC Utilities";
        CategoryId, StepId, SubcategoryId : Integer;
        Check: Interface "IGLCCheck";
    begin
        CategoryId := GLCUtilities.UpsertCategory('Items and Inventory Readiness', 40);

        // --- Item counts ---
        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Item Counts (Blocked / Unblocked)');
        StepId := GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Validate Item Counts',
            "GLC Check Type"::ItemBlockCount, "GLC Filter Type"::AllInclusive);
        Check := "GLC Check Type"::ItemBlockCount;
        Clear(GLCCheckParams);
        Check.GetDefaultParameters(GLCCheckParams);
        GLCUtilities.UpsertCheckParameters(CategoryId, SubcategoryId, StepId, GLCCheckParams);
        GLCUtilities.UpsertParameterLabel("GLC Check Type"::ItemBlockCount, 'Decimal1',
            'Expected Unblocked',
            'Expected number of active (unblocked) items after migration. Set this before running.',
            true);
        GLCUtilities.UpsertParameterLabel("GLC Check Type"::ItemBlockCount, 'Decimal2',
            'Expected Blocked',
            'Expected number of blocked items after migration.',
            false);

        // --- Item positive adjustment (transactional) ---
        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Item Journal - Positive Adjustments');
        StepId := GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Positive Adjustment per Item / Location',
            "GLC Check Type"::ItemPosAdjustment, "GLC Filter Type"::AllInclusive);
        Check := "GLC Check Type"::ItemPosAdjustment;
        Clear(GLCCheckParams);
        Check.GetDefaultParameters(GLCCheckParams);
        GLCUtilities.UpsertCheckParameters(CategoryId, SubcategoryId, StepId, GLCCheckParams);

        // --- Placeholder subcategories (future checks) ---
        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Inventory Posting Groups');
        GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Validate Inventory Posting Setup',
            "GLC Check Type"::None, "GLC Filter Type"::AllInclusive);

        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Purchase Receipt');
        GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Post Purchase Receipt per Item',
            "GLC Check Type"::None, "GLC Filter Type"::AllInclusive);

        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Sales Shipment');
        GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Post Sales Shipment per Item',
            "GLC Check Type"::None, "GLC Filter Type"::AllInclusive);
    end;
}
