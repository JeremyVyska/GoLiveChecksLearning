codeunit 76000 "GLC Installation"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    begin
        OnInstallGLCChecksPerCompany();
    end;

    /// <summary>
    /// Business event fired once per company on app install.
    /// Module installers subscribe to this to register their categories,
    /// subcategories, test steps, default parameters, and parameter labels.
    ///
    /// See GLC GL Module Installer, GLC Sales Module Installer, etc. for examples.
    /// </summary>
    [BusinessEvent(false)]
    local procedure OnInstallGLCChecksPerCompany()
    begin
    end;
}
