# Test Grafana Dashboard Data
Write-Host "=== Testing Grafana Dashboard Data ===" -ForegroundColor Cyan

# Test 1: Check if Prometheus has data
Write-Host "`n1. Checking Prometheus for metrics..." -ForegroundColor Yellow
$response = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=temporal_workflow_completed_total"
$json = $response.Content | ConvertFrom-Json
Write-Host "   Workflows completed: $($json.data.result[0].value[1])" -ForegroundColor Green

# Test 2: Test rate query
Write-Host "`n2. Testing rate query (used in dashboard)..." -ForegroundColor Yellow
$response = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=rate(temporal_workflow_completed_total[5m])"
$json = $response.Content | ConvertFrom-Json
if ($json.data.result.Count -gt 0) {
    Write-Host "   [OK] Rate query works: $($json.data.result[0].value[1])" -ForegroundColor Green
} else {
    Write-Host "   [WARN] No rate data (need data over 5 min window)" -ForegroundColor Yellow
}

# Test 3: Check worker metrics
Write-Host "`n3. Checking worker metrics..." -ForegroundColor Yellow
$response = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=temporal_worker_task_slots_used"
$json = $response.Content | ConvertFrom-Json
if ($json.data.result.Count -gt 0) {
    Write-Host "   [OK] Worker slots used: $($json.data.result[0].value[1])" -ForegroundColor Green
} else {
    Write-Host "   [WARN] No worker metrics" -ForegroundColor Yellow
}

# Test 4: Check pollers
Write-Host "`n4. Checking poller metrics..." -ForegroundColor Yellow
$response = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=temporal_num_pollers"
$json = $response.Content | ConvertFrom-Json
if ($json.data.result.Count -gt 0) {
    Write-Host "   [OK] Active pollers: $($json.data.result.Count)" -ForegroundColor Green
} else {
    Write-Host "   [WARN] No poller metrics" -ForegroundColor Yellow
}

# Test 5: Get dashboard URL
Write-Host "`n5. Dashboard Information:" -ForegroundColor Yellow
$auth = "Basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("admin:admin"))
$response = Invoke-WebRequest -Uri "http://localhost:3001/api/search?type=dash-db" -Headers @{Authorization=$auth}
$dashboards = $response.Content | ConvertFrom-Json
Write-Host "   Dashboard: $($dashboards[0].title)" -ForegroundColor Green
Write-Host "   URL: http://localhost:3001$($dashboards[0].url)" -ForegroundColor Cyan
Write-Host "   Direct Link: http://localhost:3001$($dashboards[0].url)?orgId=1&refresh=5s" -ForegroundColor Cyan

Write-Host "`n=== Instructions ===" -ForegroundColor Cyan
Write-Host "1. Open: http://localhost:3001$($dashboards[0].url)?orgId=1&refresh=5s" -ForegroundColor White
Write-Host "2. Login: admin / admin" -ForegroundColor White
Write-Host "3. Set time range to: Last 15 minutes" -ForegroundColor White
Write-Host "4. Click the refresh button or wait for auto-refresh" -ForegroundColor White
Write-Host "5. If no data, generate more workflows by running:" -ForegroundColor White
Write-Host "   Invoke-WebRequest -Uri http://localhost:3000/api/workflow -Method POST -Body '{`"userId`": 1}' -ContentType 'application/json'" -ForegroundColor Gray


