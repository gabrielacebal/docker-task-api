<#
Get all tasks based on their completion status.

Open a PowerShell terminal and run the following command to create a new task with a title:
.\postTaskWithTitleParameter.ps1 -Title "Create Dockerfile"
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$Title
)

$body = @{
    title = $Title
} | ConvertTo-Json

Invoke-RestMethod `
    -Uri "http://localhost:3000/tasks" `
    -Method Post `
    -ContentType "application/json" `
    -Body $body