# Show What Data Should Appear in Dashboard Panels
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  GRAFANA DASHBOARD DATA VERIFICATION" -ForegroundColor Cyan
Write-Host "============================================`n" -ForegroundColor Cyan

Write-Host "Dashboard URL: http://localhost:3001/d/temporal-observability/temporal-observability-dashboard" -ForegroundColor Green
Write-Host "Login: admin / admin`n" -ForegroundColor Yellow

# Panel 1: Workflow Execution Rate
Write-Host "[Panel 1] Workflow Execution Rate" -ForegroundColor White
Write-Host "  Query: rate(temporal_workflow_completed_total[5m])" -ForegroundColor Gray
$r = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=rate(temporal_workflow_completed_total[5m])"
$j = $r.Content | ConvertFrom-Json
if ($j.data.result.Count -gt 0) {
    $value = [math]::Round([double]$j.data.result[0].value[1], 4)
    Write-Host "  Expected Value: $value workflows/sec" -ForegroundColor Green
    Write-Host "  Status: DATA AVAILABLE ✓" -ForegroundColor Green
} else {
    Write-Host "  Status: NO DATA - Need workflows over 5min window" -ForegroundColor Red
}

# Panel 2: Total Workflows
Write-Host "`n[Panel 2] Total Workflows (24h)" -ForegroundColor White
Write-Host "  Query: sum(increase(temporal_workflow_completed_total[24h]))" -ForegroundColor Gray
$r = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=sum(increase(temporal_workflow_completed_total[24h]))"
$j = $r.Content | ConvertFrom-Json
if ($j.data.result.Count -gt 0) {
    $value = [math]::Round([double]$j.data.result[0].value[1], 0)
    Write-Host "  Expected Value: $value workflows" -ForegroundColor Green
    Write-Host "  Status: DATA AVAILABLE ✓" -ForegroundColor Green
} else {
    Write-Host "  Status: NO DATA" -ForegroundColor Red
}

# Panel 3: Worker Task Slots
Write-Host "`n[Panel 3] Worker Task Slots" -ForegroundColor White
Write-Host "  Query: temporal_worker_task_slots_used" -ForegroundColor Gray
$r = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=temporal_worker_task_slots_used"
$j = $r.Content | ConvertFrom-Json
if ($j.data.result.Count -gt 0) {
    $used = $j.data.result[0].value[1]
    Write-Host "  Expected Value: $used slots used" -ForegroundColor Green
    Write-Host "  Status: DATA AVAILABLE ✓" -ForegroundColor Green
} else {
    Write-Host "  Status: NO DATA" -ForegroundColor Red
}

# Panel 4: Active Pollers
Write-Host "`n[Panel 4] Active Pollers" -ForegroundColor White
Write-Host "  Query: temporal_num_pollers" -ForegroundColor Gray
$r = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=temporal_num_pollers"
$j = $r.Content | ConvertFrom-Json
if ($j.data.result.Count -gt 0) {
    Write-Host "  Expected Value: $($j.data.result.Count) pollers" -ForegroundColor Green
    Write-Host "  Status: DATA AVAILABLE ✓" -ForegroundColor Green
} else {
    Write-Host "  Status: NO DATA" -ForegroundColor Red
}

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  TROUBLESHOOTING STEPS" -ForegroundColor Cyan
Write-Host "============================================`n" -ForegroundColor Cyan

Write-Host "If you still don't see data in Grafana:" -ForegroundColor Yellow
Write-Host "  1. Make sure time range is set to 'Last 15 minutes' or 'Last 30 minutes'" -ForegroundColor White
Write-Host "  2. Click the refresh icon (circular arrow) in top right" -ForegroundColor White
Write-Host "  3. Check browser console for errors (F12)" -ForegroundColor White
Write-Host "  4. Clear browser cache and reload (Ctrl+F5)" -ForegroundColor White
Write-Host "  5. Verify datasource connection:" -ForegroundColor White
Write-Host "     - Go to: http://localhost:3001/connections/datasources" -ForegroundColor Gray
Write-Host "     - Click 'Prometheus' and scroll down" -ForegroundColor Gray
Write-Host "     - Click 'Save & Test' - should show 'Successfully queried...'" -ForegroundColor Gray

Write-Host "`n  6. Generate more data by running workflows:" -ForegroundColor White
Write-Host "     for (`$i=1; `$i -le 5; `$i++) {" -ForegroundColor Gray
Write-Host "       Invoke-WebRequest -Uri http://localhost:3000/api/workflow ``" -ForegroundColor Gray
Write-Host "         -Method POST ``" -ForegroundColor Gray
Write-Host "         -Body '{`"userId`": 1}' ``" -ForegroundColor Gray
Write-Host "         -ContentType 'application/json'" -ForegroundColor Gray
Write-Host "       Start-Sleep -Seconds 1" -ForegroundColor Gray
Write-Host "     }" -ForegroundColor Gray

Write-Host "`n============================================`n" -ForegroundColor Cyan


