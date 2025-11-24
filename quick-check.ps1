# Quick Dashboard Data Check
Write-Host "`n=== DASHBOARD DATA CHECK ===" -ForegroundColor Cyan

$r1 = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=temporal_workflow_completed_total"
$j1 = $r1.Content | ConvertFrom-Json
Write-Host "Workflows completed: $($j1.data.result[0].value[1])" -ForegroundColor Green

$r2 = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=rate(temporal_workflow_completed_total[5m])"
$j2 = $r2.Content | ConvertFrom-Json
if ($j2.data.result.Count -gt 0) {
    $rate = [math]::Round([double]$j2.data.result[0].value[1] * 60, 2)
    Write-Host "Workflow rate: $rate per minute" -ForegroundColor Green
    Write-Host "`nDATA IS AVAILABLE!" -ForegroundColor Green
} else {
    Write-Host "Rate: No data yet" -ForegroundColor Yellow
}

Write-Host "`nDashboard: http://localhost:3001/d/temporal-observability/temporal-observability-dashboard?orgId=1&refresh=5s&from=now-15m&to=now" -ForegroundColor Cyan
Write-Host "`nIf dashboard shows 'No Data':" -ForegroundColor Yellow
Write-Host "1. Check time range (top right) - set to 'Last 15 minutes'" -ForegroundColor White
Write-Host "2. Click refresh button" -ForegroundColor White
Write-Host "3. Press Ctrl+F5 to hard refresh browser" -ForegroundColor White


