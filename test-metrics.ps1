# Test script to generate traffic and check metrics
Write-Host "Testing Temporal Observability Setup..." -ForegroundColor Green

# Test 1: Check if application is running
Write-Host "`n1. Checking if Express server is running..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000/health" -UseBasicParsing -TimeoutSec 2
    Write-Host "   ✓ Express server is running" -ForegroundColor Green
} catch {
    Write-Host "   ✗ Express server is NOT running. Please start it with: npm run dev" -ForegroundColor Red
    exit 1
}

# Test 2: Generate some traffic
Write-Host "`n2. Generating traffic..." -ForegroundColor Yellow
for ($i = 1; $i -le 5; $i++) {
    try {
        $body = @{ postId = $i; albumId = $i } | ConvertTo-Json
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" `
            -Method POST `
            -ContentType "application/json" `
            -Body $body `
            -UseBasicParsing `
            -TimeoutSec 30
        Write-Host "   ✓ Request $i completed" -ForegroundColor Green
        Start-Sleep -Seconds 2
    } catch {
        Write-Host "   ✗ Request $i failed: $_" -ForegroundColor Red
    }
}

# Test 3: Check metrics endpoint
Write-Host "`n3. Checking metrics endpoint..." -ForegroundColor Yellow
Start-Sleep -Seconds 5
try {
    $metrics = Invoke-WebRequest -Uri "http://localhost:8889/metrics" -UseBasicParsing
    $httpMetrics = $metrics.Content | Select-String -Pattern "http" | Select-Object -First 5
    if ($httpMetrics) {
        Write-Host "   ✓ Found HTTP metrics:" -ForegroundColor Green
        $httpMetrics | ForEach-Object { Write-Host "     $_" -ForegroundColor Cyan }
    } else {
        Write-Host "   ⚠ No HTTP metrics found yet. Wait a few seconds and check again." -ForegroundColor Yellow
    }
} catch {
    Write-Host "   ✗ Could not fetch metrics: $_" -ForegroundColor Red
}

Write-Host "`n✓ Test complete! Check Grafana dashboard at http://localhost:3001" -ForegroundColor Green

