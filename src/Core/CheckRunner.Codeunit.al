/// <summary>
/// Main orchestrator. Iterates Category → Subcategory → Test Step,
/// dispatches each step to the correct IGLCCheck implementation,
/// and persists results to GLC Test Result.
///
/// Called from page actions (Run All / Run Selected).
/// SetCategoryFilter / SetSubcategoryFilter scope the run when triggered from a selection.
/// </summary>
codeunit 76001 "GLC Check Runner"
{
    var
        CategoryIdFilter: Text;
        SubcategoryIdFilter: Text;

    trigger OnRun()
    var
        GLCCategory: Record "GLC Category";
    begin
        DeletePriorResults(0, 0);

        if CategoryIdFilter <> '' then
            GLCCategory.SetFilter(Id, CategoryIdFilter);

        GLCCategory.SetLoadFields(Id);
        GLCCategory.ReadIsolation(IsolationLevel::ReadCommitted);
        if GLCCategory.FindSet() then
            repeat
                RunForCategory(GLCCategory);
            until GLCCategory.Next() < 1;
    end;

    procedure RunForCategory(GLCCategory: Record "GLC Category")
    var
        GLCSubcategory: Record "GLC Subcategory";
    begin
        GLCSubcategory.SetRange("Category Id", GLCCategory.Id);
        if SubcategoryIdFilter <> '' then
            GLCSubcategory.SetFilter(Id, SubcategoryIdFilter);

        GLCSubcategory.SetLoadFields(Id, "Category Id");
        GLCSubcategory.ReadIsolation(IsolationLevel::ReadCommitted);
        if GLCSubcategory.FindSet() then
            repeat
                RunForSubcategory(GLCSubcategory);
                UpdateSubcategoryRunDate(GLCSubcategory);
            until GLCSubcategory.Next() < 1;
    end;

    procedure RunForSubcategory(GLCSubcategory: Record "GLC Subcategory")
    var
        GLCTestStep: Record "GLC Test Step";
    begin
        GLCTestStep.SetRange("Category Id", GLCSubcategory."Category Id");
        GLCTestStep.SetRange("Subcategory Id", GLCSubcategory.Id);
        GLCTestStep.ReadIsolation(IsolationLevel::ReadCommitted);
        if GLCTestStep.FindSet() then
            repeat
                RunStep(GLCTestStep);
            until GLCTestStep.Next() < 1;
    end;

    local procedure RunStep(var GLCTestStep: Record "GLC Test Step")
    var
        Params: Record "GLC Check Parameters";
        ResultHandler: Codeunit "GLC Result Handler";
        Check: Interface "IGLCCheck";
    begin
        ResultHandler.ClearData();
        LoadParams(GLCTestStep, Params);

        Check := GLCTestStep."Check Type";

        if Check.RequiresRollback() then
            Check.RunRollback(Params)
        else
            Check.RunWithWrite(Params);

        PersistResults(GLCTestStep);
    end;

    local procedure LoadParams(var GLCTestStep: Record "GLC Test Step"; var Params: Record "GLC Check Parameters")
    begin
        if not Params.Get(GLCTestStep."Category Id", GLCTestStep."Subcategory Id", GLCTestStep.Id) then begin
            Params.Init();
            Params."Category Id" := GLCTestStep."Category Id";
            Params."Subcategory Id" := GLCTestStep."Subcategory Id";
            Params."Test Step Id" := GLCTestStep.Id;
        end;
    end;

    local procedure PersistResults(var GLCTestStep: Record "GLC Test Step")
    var
        ResultHandler: Codeunit "GLC Result Handler";
        NextId: Integer;
        ErrorList, ResultList, WarningList : List of [Text];
        ResultText: Text;
    begin
        ResultList := ResultHandler.GetResults();
        ErrorList := ResultHandler.GetErrors();
        WarningList := ResultHandler.GetWarnings();

        NextId := 1;
        foreach ResultText in ResultList do begin
            InsertResult(GLCTestStep, NextId, "GLC Result Type"::Success, ResultText);
            NextId += 1;
        end;
        foreach ResultText in WarningList do begin
            InsertResult(GLCTestStep, NextId, "GLC Result Type"::Warning, ResultText);
            NextId += 1;
        end;
        foreach ResultText in ErrorList do begin
            InsertResult(GLCTestStep, NextId, "GLC Result Type"::Failure, ResultText);
            NextId += 1;
        end;

        GLCTestStep.ReadIsolation(IsolationLevel::UpdLock);
        GLCTestStep.Get(GLCTestStep."Category Id", GLCTestStep."Subcategory Id", GLCTestStep.Id);
        GLCTestStep.Validate("Last Run Date", Today());
        GLCTestStep.Validate("Last Run Success", ErrorList.Count() = 0);
        GLCTestStep.Modify(true);
    end;

    local procedure InsertResult(var GLCTestStep: Record "GLC Test Step"; ResultId: Integer; ResultType: Enum "GLC Result Type"; ResultText: Text)
    var
        GLCTestResult: Record "GLC Test Result";
    begin
        GLCTestResult.Init();
        GLCTestResult."Category Id" := GLCTestStep."Category Id";
        GLCTestResult."Subcategory Id" := GLCTestStep."Subcategory Id";
        GLCTestResult."Test Step Id" := GLCTestStep.Id;
        GLCTestResult.Id := ResultId;
        GLCTestResult.Validate("Result Type", ResultType);
        GLCTestResult.Validate("Result Text", CopyStr(ResultText, 1, MaxStrLen(GLCTestResult."Result Text")));
        GLCTestResult.Insert(true);
    end;

    local procedure UpdateSubcategoryRunDate(var GLCSubcategory: Record "GLC Subcategory")
    var
        SubcatToUpdate: Record "GLC Subcategory";
    begin
        SubcatToUpdate.ReadIsolation(IsolationLevel::UpdLock);
        if SubcatToUpdate.Get(GLCSubcategory."Category Id", GLCSubcategory.Id) then begin
            SubcatToUpdate.Validate("Last Run Date", Today());
            SubcatToUpdate.Modify(true);
        end;
    end;

    procedure SetCategoryFilter(GLCCategory: Record "GLC Category")
    begin
        CategoryIdFilter := GLCCategory.GetFilter(Id);
    end;

    procedure SetSubcategoryFilter(GLCSubcategory: Record "GLC Subcategory")
    begin
        SubcategoryIdFilter := GLCSubcategory.GetFilter(Id);
    end;

    procedure DeletePriorResults(CategoryId: Integer; SubcategoryId: Integer)
    var
        GLCTestResult: Record "GLC Test Result";
    begin
        if CategoryId <> 0 then
            GLCTestResult.SetRange("Category Id", CategoryId);
        if SubcategoryId <> 0 then
            GLCTestResult.SetRange("Subcategory Id", SubcategoryId);

        GLCTestResult.ReadIsolation(IsolationLevel::UpdLock);
        if not GLCTestResult.IsEmpty() then
            GLCTestResult.DeleteAll(true);
    end;
}
