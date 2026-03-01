/// <summary>
/// Registers the General Ledger category, subcategories, and test steps.
/// Called once per company on app install via OnInstallGLCChecksPerCompany.
///
/// Real checks: G/L Account Type Validation.
/// Placeholder steps (Check Type::None): future assignment targets.
/// </summary>
codeunit 76031 "GLC GL Module Installer"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"GLC Installation", 'OnInstallGLCChecksPerCompany', '', false, false)]
    local procedure Register()
    var
        GLCCheckParams: Record "GLC Check Parameters";
        GLCUtilities: Codeunit "GLC Utilities";
        CategoryId, StepId, SubcategoryId : Integer;
        Check: Interface "IGLCCheck";
    begin
        CategoryId := GLCUtilities.UpsertCategory('General Ledger and Posting Setups', 10);

        // --- Income / Balance Sheet boundary ---
        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Income / Balance Sheet Settings');
        StepId := GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId,
            'Validate Account Types', "GLC Check Type"::GLAccTypeValidation, "GLC Filter Type"::AllInclusive);
        Check := "GLC Check Type"::GLAccTypeValidation;
        Clear(GLCCheckParams);
        Check.GetDefaultParameters(GLCCheckParams);
        GLCUtilities.UpsertCheckParameters(CategoryId, SubcategoryId, StepId, GLCCheckParams);
        GLCUtilities.UpsertParameterLabel("GLC Check Type"::GLAccTypeValidation, 'Code1',
            'Last Balance Sheet No.',
            'The last G/L account number classified as Balance Sheet (e.g. 5999). Accounts at or before this number must be Balance Sheet type.',
            true);
        GLCUtilities.UpsertParameterLabel("GLC Check Type"::GLAccTypeValidation, 'Code2',
            'First Income Statement No.',
            'The first G/L account number classified as Income Statement (e.g. 6000). Accounts at or after this number must be Income Statement type.',
            true);

        // --- Placeholder subcategories (future checks) ---
        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Sales Accounts Posting Settings');
        GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Validate Sales Posting Groups',
            "GLC Check Type"::None, "GLC Filter Type"::AllInclusive);

        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Purchase Accounts Posting Settings');
        GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Validate Purchase Posting Groups',
            "GLC Check Type"::None, "GLC Filter Type"::AllInclusive);

        SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'VAT Posting Groups and Setup');
        GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId, 'Validate VAT Posting Setup',
            "GLC Check Type"::None, "GLC Filter Type"::AllInclusive);
    end;
}
