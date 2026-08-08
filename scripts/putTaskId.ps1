<#
Update a task by its ID.

Open a PowerShell terminal and run the following command to mark a task as completed:
.\putTaskId.ps1 -Id 5
#>

param(
    [Parameter(Mandatory=$true)]
    [int]$Id
)

$body = @{
    completed = $true
} | ConvertTo-Json

Invoke-RestMethod `
    -Uri "http://localhost:3000/tasks/$Id" `
    -Method Put `
    -ContentType "application/json" `
    -Body $body

    --