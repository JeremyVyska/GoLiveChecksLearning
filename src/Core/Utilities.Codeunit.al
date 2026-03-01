codeunit 76002 "GLC Utilities"
{
    // -------------------------------------------------------------------------
    // Upsert helpers — called by module installers during OnInstallGLCChecksPerCompany
    // -------------------------------------------------------------------------

    procedure UpsertCategory(NewDescription: Text[100]; Order: Integer): Integer
    var
        GLCCategory: Record "GLC Category";
    begin
        GLCCategory.SetRange(Description, NewDescription);
        GLCCategory.ReadIsolation(IsolationLevel::ReadCommitted);
        GLCCategory.SetLoadFields(Id, Description);
        if GLCCategory.FindFirst() then
            exit(GLCCategory.Id);

        GLCCategory.Init();
        GLCCategory.Validate(Id, Order);
        GLCCategory.Validate(Description, NewDescription);
        GLCCategory.Insert(true);
        exit(GLCCategory.Id);
    end;

    procedure UpsertSubcategory(CategoryId: Integer; NewDescription: Text[100]): Integer
    var
        GLCSubcategory: Record "GLC Subcategory";
    begin
        GLCSubcategory.SetRange("Category Id", CategoryId);
        GLCSubcategory.SetRange(Description, NewDescription);
        GLCSubcategory.ReadIsolation(IsolationLevel::ReadCommitted);
        GLCSubcategory.SetLoadFields(Id, Description);
        if GLCSubcategory.FindFirst() then
            exit(GLCSubcategory.Id);

        GLCSubcategory.Init();
        GLCSubcategory.Validate("Category Id", CategoryId);
        GLCSubcategory.Validate(Description, NewDescription);
        GLCSubcategory.Insert(true);
        exit(GLCSubcategory.Id);
    end;

    procedure UpsertTestStep(CategoryId: Integer; SubcategoryId: Integer; NewDescription: Text[100]; CheckType: Enum "GLC Check Type"; FilterType: Enum "GLC Filter Type"): Integer
    var
        GLCTestStep: Record "GLC Test Step";
    begin
        GLCTestStep.SetRange("Category Id", CategoryId);
        GLCTestStep.SetRange("Subcategory Id", SubcategoryId);
        GLCTestStep.SetRange(Description, NewDescription);
        GLCTestStep.ReadIsolation(IsolationLevel::ReadCommitted);
        if GLCTestStep.FindFirst() then
            exit(GLCTestStep.Id);

        GLCTestStep.Init();
        GLCTestStep.Validate("Category Id", CategoryId);
        GLCTestStep.Validate("Subcategory Id", SubcategoryId);
        GLCTestStep.Validate(Description, NewDescription);
        GLCTestStep.Validate("Check Type", CheckType);
        GLCTestStep.Insert(true);
        exit(GLCTestStep.Id);
    end;

    /// <summary>
    /// Seeds default parameters for a test step on first install.
    /// If parameters already exist (e.g. consultant has customised them), this is a no-op.
    /// DefaultParams should be populated by calling Check.GetDefaultParameters() beforehand.
    /// </summary>
    procedure UpsertCheckParameters(CategoryId: Integer; SubcategoryId: Integer; StepId: Integer; var DefaultParams: Record "GLC Check Parameters")
    var
        GLCCheckParameters: Record "GLC Check Parameters";
    begin
        if GLCCheckParameters.Get(CategoryId, SubcategoryId, StepId) then
            exit;

        GLCCheckParameters := DefaultParams;
        GLCCheckParameters."Category Id" := CategoryId;
        GLCCheckParameters."Subcategory Id" := SubcategoryId;
        GLCCheckParameters."Test Step Id" := StepId;
        GLCCheckParameters.Insert(true);
    end;

    procedure UpsertParameterLabel(CheckType: Enum "GLC Check Type"; ParameterSlot: Text[30]; LabelText: Text[100]; DescriptionText: Text[250]; IsRequired: Boolean)
    var
        GLCParameterLabel: Record "GLC Parameter Label";
    begin
        if not GLCParameterLabel.Get(CheckType, ParameterSlot) then begin
            GLCParameterLabel.Init();
            GLCParameterLabel.Validate("Check Type", CheckType);
            GLCParameterLabel.Validate("Parameter Slot", ParameterSlot);
            GLCParameterLabel.Validate(Label, LabelText);
            GLCParameterLabel.Validate(Description, DescriptionText);
            GLCParameterLabel.Validate(Required, IsRequired);
            GLCParameterLabel.Insert(true);
        end else begin
            GLCParameterLabel.Validate(Label, LabelText);
            GLCParameterLabel.Validate(Description, DescriptionText);
            GLCParameterLabel.Validate(Required, IsRequired);
            GLCParameterLabel.Modify(true);
        end;
    end;

    // -------------------------------------------------------------------------
    // Rollback isolation — called by IGLCCheck.RunRollback() implementations
    // -------------------------------------------------------------------------

    /// <summary>
    /// Runs a check inside an isolated transaction that is rolled back after execution.
    /// Results are captured in GLC Result Handler (SingleInstance) and survive the rollback.
    ///
    /// Pattern for transactional check implementations:
    ///   procedure RunRollback(var Params: Record "GLC Check Parameters"): Boolean
    ///   var U: Codeunit "GLC Utilities";
    ///   begin
    ///       U.RunInIsolation("GLC Check Type"::MyCheckType, Params);
    ///       exit(true);
    ///   end;
    /// </summary>
    procedure RunInIsolation(CheckType: Enum "GLC Check Type"; var Params: Record "GLC Check Parameters")
    var
        ParamProvider: Codeunit "GLC Parameter Provider";
        TransRunner: Codeunit "GLC Transactional Runner";
    begin
        ParamProvider.SetCheckAndParams(CheckType, Params);
        TransRunner.Run();
        ParamProvider.ClearData();
    end;

    // -------------------------------------------------------------------------
    // UI helpers
    // -------------------------------------------------------------------------

    procedure GetStyleText(SuccessCount: Integer; FailureCount: Integer): Text
    begin
        if (SuccessCount = 0) and (FailureCount = 0) then
            exit('Standard');
        if FailureCount = 0 then
            exit('Favorable');
        if SuccessCount = 0 then
            exit('Unfavorable');
        exit('Ambiguous');
    end;
}
