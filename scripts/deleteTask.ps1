<#
Delete a task by its ID.

Open a PowerShell terminal and run the following command to delete a task:
.\deleteTask.ps1 -Id 5
#>

param(
    [Parameter(Mandatory=$true)]
    [int]$Id
)

try {
    Invoke-RestMethod `
        -Uri "http://localhost:3000/tasks/$Id" `
        -Method Delete

    Write-Host "Task with ID $Id deleted successfully."
}
catch {
    Write-Host "Could not delete task with ID $Id."
    Write-Host $_.Exception.Message
}