<#
Get all tasks based on their completion status.

Open a PowerShell terminal and run the following command to get all completed tasks:
.\getTasksCompleted.ps1 -Completed $true
#>

param(
    [Parameter(Mandatory=$true)]
    [bool]$Completed
)

Invoke-RestMethod `
    -Uri "http://localhost:3000/tasks?completed=$Completed" `
    -Method Get