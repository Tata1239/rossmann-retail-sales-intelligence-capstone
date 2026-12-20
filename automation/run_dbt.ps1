
$ErrorActionPreference = "Stop"

$Project = "$HOME\Documents\Cap_Project_Rossmann_store"
$DbtProject = "$Project\dbt\rossmann_dbt"
$LogFolder = "$Project\automation\logs"
$LogFile = "$LogFolder\dbt_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"

New-Item -ItemType Directory -Force $LogFolder | Out-Null

Start-Transcript -Path $LogFile

try {
    Write-Host "Starting Rossmann dbt automation..."

    Set-Location $DbtProject

    dbt debug

    if ($LASTEXITCODE -ne 0) {
        throw "dbt debug failed"
    }

    dbt build

    if ($LASTEXITCODE -ne 0) {
        throw "dbt build or tests failed"
    }

    Write-Host "SUCCESS: dbt transformations and tests completed."
}
catch {
    Write-Host "FAILED: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
finally {
    Stop-Transcript
}
