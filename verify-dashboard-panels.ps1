# Verify Dashboard Panels Are Working
Write-Host "`n================================================" -ForegroundColor Cyan
Write-Host "  DASHBOARD PANELS DATA VERIFICATION" -ForegroundColor Cyan
Write-Host "================================================`n" -ForegroundColor Cyan

$auth = "Basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("admin:admin"))

# Get dashboard
$dash = Invoke-WebRequest -Uri "http://localhost:3001/api/dashboards/uid/temporal-observability" -Headers @{Authorization=$auth} | ConvertFrom-Json

Write-Host "Dashboard: $($dash.dashboard.title)" -ForegroundColor Green
Write-Host "Panels to verify: $($dash.dashboard.panels.Count)`n" -ForegroundColor Green

$panelsWithData = 0
$panelsWithoutData = 0

foreach ($panel in $dash.dashboard.panels) {
    if ($panel.targets -and $panel.targets.Count -gt 0) {
        $query = $panel.targets[0].expr
        if ($query) {
            try {
                $response = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=$([System.Uri]::EscapeDataString($query))" -ErrorAction SilentlyContinue
                $json = $response.Content | ConvertFrom-Json
                
                if ($json.data.result.Count -gt 0) {
                    Write-Host "  [OK] $($panel.title)" -ForegroundColor Green
                    $panelsWithData++
                } else {
                    Write-Host "  [NO DATA] $($panel.title)" -ForegroundColor Yellow
                    Write-Host "    Query: $query" -ForegroundColor Gray
                    $panelsWithoutData++
                }
            } catch {
                Write-Host "  [ERROR] $($panel.title)" -ForegroundColor Red
                Write-Host "    Query: $query" -ForegroundColor Gray
                $panelsWithoutData++
            }
        }
    }
}

Write-Host "`n================================================" -ForegroundColor Cyan
Write-Host "  RESULTS SUMMARY" -ForegroundColor Cyan
Write-Host "================================================`n" -ForegroundColor Cyan
Write-Host "Panels with data: $panelsWithData" -ForegroundColor Green
Write-Host "Panels without data: $panelsWithoutData" -ForegroundColor $(if ($panelsWithoutData -gt 0) { "Yellow" } else { "Green" })

if ($panelsWithData -gt 0) {
    Write-Host "`nSUCCESS! The provisioned dashboard is working!" -ForegroundColor Green
    Write-Host "`nDashboard URL:" -ForegroundColor Cyan
    Write-Host "http://localhost:3001/d/temporal-observability/temporal-observability-dashboard?orgId=1&refresh=5s" -ForegroundColor White
} else {
    Write-Host "`nWARNING: No panels have data yet." -ForegroundColor Yellow
    Write-Host "Generate data by running workflows." -ForegroundColor Yellow
}

Write-Host "`n================================================`n" -ForegroundColor Cyan


