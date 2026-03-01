/// <summary>
/// SingleInstance in-memory accumulator for check results within a single execution.
///
/// Check implementations call CacheResult / CacheError / CacheWarning.
/// GLC Check Runner reads the lists after each step and persists them to GLC Test Result.
///
/// IMPORTANT — rollback safety:
/// Being SingleInstance (in-memory), this object is NOT affected by BC transaction rollbacks.
/// This is the key mechanism that allows transactional checks to survive the test runner's
/// rollback: the check writes results here during Run(), the rollback discards the test data,
/// and the runner still finds the results in this object afterward.
///
/// ClearData() is called by the runner after each step's results are persisted.
/// </summary>
codeunit 76003 "GLC Result Handler"
{
    SingleInstance = true;

    var
        ErrorList: List of [Text];
        ResultList: List of [Text];
        WarningList: List of [Text];

    procedure CacheResult(ResultText: Text)
    begin
        ResultList.Add(ResultText);
    end;

    procedure CacheError(ErrorText: Text)
    begin
        ErrorList.Add(ErrorText);
    end;

    procedure CacheWarning(WarningText: Text)
    begin
        WarningList.Add(WarningText);
    end;

    procedure GetResults(): List of [Text]
    begin
        exit(ResultList);
    end;

    procedure GetErrors(): List of [Text]
    begin
        exit(ErrorList);
    end;

    procedure GetWarnings(): List of [Text]
    begin
        exit(WarningList);
    end;

    internal procedure ClearData()
    begin
        Clear(ResultList);
        Clear(ErrorList);
        Clear(WarningList);
    end;
}
