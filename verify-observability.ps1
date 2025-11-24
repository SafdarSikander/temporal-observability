# Observability Stack Verification Script
# This script verifies that all components of the observability stack are working

Write-Host "=== Temporal Observability Stack Verification ===" -ForegroundColor Cyan

# Check Docker containers
Write-Host "`n1. Checking Docker Containers..." -ForegroundColor Yellow
$containers = docker ps --format "{{.Names}}: {{.Status}}" | Where-Object { $_ -match "grafana|prometheus|tempo|otel-collector" }
$containers | ForEach-Object { Write-Host "  $_" -ForegroundColor Green }

# Check Prometheus targets
Write-Host "`n2. Checking Prometheus Targets..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/targets" | ConvertFrom-Json
    $response.data.activeTargets | ForEach-Object {
        $status = if ($_.health -eq "up") { "[OK]" } else { "[FAIL]" }
        Write-Host "  $status $($_.scrapePool): $($_.health)" -ForegroundColor $(if ($_.health -eq "up") { "Green" } else { "Red" })
    }
} catch {
    Write-Host "  ✗ Failed to connect to Prometheus" -ForegroundColor Red
}

# Check Temporal metrics
Write-Host "`n3. Checking Temporal Metrics..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=temporal_workflow_completed_total"
    $json = $response.Content | ConvertFrom-Json
    if ($json.status -eq "success" -and $json.data.result.Count -gt 0) {
        Write-Host "  [OK] Workflow metrics available: $($json.data.result[0].value[1]) workflows completed" -ForegroundColor Green
    } else {
        Write-Host "  [WARN] No workflow metrics yet (run some workflows)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  [FAIL] Failed to query metrics" -ForegroundColor Red
}

# Check Grafana datasources
Write-Host "`n4. Checking Grafana Datasources..." -ForegroundColor Yellow
try {
    $auth = "Basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("admin:admin"))
    
    $promResponse = Invoke-WebRequest -Uri "http://localhost:3001/api/datasources/uid/prometheus/health" -Headers @{Authorization=$auth}
    $promJson = $promResponse.Content | ConvertFrom-Json
    Write-Host "  [OK] Prometheus: $($promJson.status)" -ForegroundColor Green
    
    $tempoResponse = Invoke-WebRequest -Uri "http://localhost:3001/api/datasources/uid/tempo/health" -Headers @{Authorization=$auth}
    $tempoJson = $tempoResponse.Content | ConvertFrom-Json
    Write-Host "  [OK] Tempo: $($tempoJson.status)" -ForegroundColor Green
} catch {
    Write-Host "  [FAIL] Failed to check datasources" -ForegroundColor Red
}

# Check Grafana dashboards
Write-Host "`n5. Checking Grafana Dashboards..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3001/api/search?type=dash-db" -Headers @{Authorization=$auth}
    $dashboards = $response.Content | ConvertFrom-Json
    Write-Host "  [OK] Found $($dashboards.Count) dashboard(s):" -ForegroundColor Green
    $dashboards | ForEach-Object {
        Write-Host "    - $($_.title)" -ForegroundColor Cyan
        Write-Host "      URL: http://localhost:3001$($_.url)" -ForegroundColor Gray
    }
} catch {
    Write-Host "  [FAIL] Failed to check dashboards" -ForegroundColor Red
}

Write-Host "`n=== Summary ===" -ForegroundColor Cyan
Write-Host "Grafana Dashboard: http://localhost:3001" -ForegroundColor Green
Write-Host "  Username: admin" -ForegroundColor Gray
Write-Host "  Password: admin" -ForegroundColor Gray
Write-Host "`nPrometheus: http://localhost:9091" -ForegroundColor Green
Write-Host "Tempo: http://localhost:3200" -ForegroundColor Green
Write-Host "Temporal UI: http://localhost:8080" -ForegroundColor Green
Write-Host "`nTo generate test data, run workflows via:" -ForegroundColor Yellow
Write-Host "  POST http://localhost:3000/api/workflow" -ForegroundColor Gray
Write-Host "  Body: { `"userId`": 1 }" -ForegroundColor Gray

