param(
    [string]$BaseUrl = "http://localhost:3000"
)

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "=== Docker Task API Smoke Test ==="
Write-Host "API: $BaseUrl"
Write-Host ""

try {

    # ---------------------------------------------------------
    # 1. Check API
    # ---------------------------------------------------------

    Write-Host "[1/6] Checking API..."

    $health = Invoke-RestMethod `
        -Uri "$BaseUrl/" `
        -Method Get

    if ($health.message -ne "Docker Task API") {
        throw "Unexpected API response."
    }

    Write-Host "OK - API is running"


    # ---------------------------------------------------------
    # 2. GET tasks
    # ---------------------------------------------------------

    Write-Host "[2/6] Getting tasks..."

    $tasks = Invoke-RestMethod `
        -Uri "$BaseUrl/tasks" `
        -Method Get

    Write-Host "OK - GET /tasks"


    # ---------------------------------------------------------
    # 3. POST task
    # ---------------------------------------------------------

    Write-Host "[3/6] Creating task..."

    $taskTitle = "Smoke Test $(Get-Date -Format 'yyyyMMdd-HHmmss')"

    $createBody = @{
        title = $taskTitle
    } | ConvertTo-Json

    $createdTask = Invoke-RestMethod `
        -Uri "$BaseUrl/tasks" `
        -Method Post `
        -ContentType "application/json" `
        -Body $createBody

    if (-not $createdTask.id) {
        throw "Task was created without an ID."
    }

    $taskId = $createdTask.id

    Write-Host "OK - Task created with ID $taskId"


    # ---------------------------------------------------------
    # 4. GET created task
    # ---------------------------------------------------------

    Write-Host "[4/6] Reading created task..."

    $task = Invoke-RestMethod `
        -Uri "$BaseUrl/tasks/$taskId" `
        -Method Get

    if ($task.title -ne $taskTitle) {
        throw "Created task title does not match."
    }

    Write-Host "OK - GET /tasks/$taskId"


    # ---------------------------------------------------------
    # 5. PUT task
    # ---------------------------------------------------------

    Write-Host "[5/6] Updating task..."

    $updateBody = @{
        completed = $true
    } | ConvertTo-Json

    $updatedTask = Invoke-RestMethod `
        -Uri "$BaseUrl/tasks/$taskId" `
        -Method Put `
        -ContentType "application/json" `
        -Body $updateBody

    if ($updatedTask.completed -ne $true) {
        throw "Task was not marked as completed."
    }

    Write-Host "OK - Task updated"


    # ---------------------------------------------------------
    # 6. DELETE task
    # ---------------------------------------------------------

    Write-Host "[6/6] Deleting task..."

    $deleteResponse = Invoke-WebRequest `
        -Uri "$BaseUrl/tasks/$taskId" `
        -Method Delete

    if ($deleteResponse.StatusCode -ne 204) {
        throw "Expected HTTP 204 but received $($deleteResponse.StatusCode)."
    }

    Write-Host "OK - Task deleted"


    # ---------------------------------------------------------
    # SUCCESS
    # ---------------------------------------------------------

    Write-Host ""
    Write-Host "================================="
    Write-Host "ALL SMOKE TESTS PASSED"
    Write-Host "================================="
    Write-Host ""

    exit 0

}
catch {

    Write-Host ""
    Write-Host "================================="
    Write-Host "SMOKE TEST FAILED"
    Write-Host "================================="
    Write-Host ""
    Write-Host $_.Exception.Message
    Write-Host ""

    exit 1
}