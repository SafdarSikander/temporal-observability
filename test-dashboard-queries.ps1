# Test Dashboard Queries Directly in Prometheus
Write-Host "=== Testing Dashboard Queries in Prometheus ===" -ForegroundColor Green

$baseUrl = "http://localhost:9090/api/v1/query"

# Test 1: HTTP Request Rate
Write-Host "`n1. Testing HTTP Request Rate Query..." -ForegroundColor Yellow
$query1 = "sum(rate(http_server_duration_milliseconds_count[5m])) by (http_route, http_method)"
$url1 = "$baseUrl?query=$([System.Web.HttpUtility]::UrlEncode($query1))"
try {
    $result1 = Invoke-WebRequest -Uri $url1 -UseBasicParsing | ConvertFrom-Json
    if ($result1.data.result.Count -gt 0) {
        Write-Host "   ✓ Query returns data:" -ForegroundColor Green
        $result1.data.result | ForEach-Object {
            $route = $_.metric.http_route
            $method = $_.metric.http_method
            $value = [math]::Round([double]$_.value[1], 4)
            Write-Host "     - $method $route : $value req/sec" -ForegroundColor Cyan
        }
    } else {
        Write-Host "   ✗ No data returned" -ForegroundColor Red
        Write-Host "     Try generating more traffic first" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   ✗ Query failed: $_" -ForegroundColor Red
}

# Test 2: HTTP Latency P95
Write-Host "`n2. Testing HTTP Latency P95 Query..." -ForegroundColor Yellow
$query2 = 'histogram_quantile(0.95, sum(rate(http_server_duration_milliseconds_bucket[5m])) by (le, http_route)) / 1000'
$url2 = "$baseUrl" + "?query=" + [System.Web.HttpUtility]::UrlEncode($query2)
try {
    $result2 = Invoke-WebRequest -Uri $url2 -UseBasicParsing | ConvertFrom-Json
    if ($result2.data.result.Count -gt 0) {
        Write-Host "   ✓ Query returns data:" -ForegroundColor Green
        $result2.data.result | ForEach-Object {
            $route = $_.metric.http_route
            $value = [math]::Round([double]$_.value[1], 4)
            Write-Host "     - $route : P95 = ${value}s" -ForegroundColor Cyan
        }
    } else {
        Write-Host "   ⚠ No data (need more requests for histogram)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   ✗ Query failed: $_" -ForegroundColor Red
}

# Test 3: Total Request Count
Write-Host "`n3. Testing Total Request Count..." -ForegroundColor Yellow
$query3 = "sum(http_server_duration_milliseconds_count)"
$url3 = "$baseUrl?query=$([System.Web.HttpUtility]::UrlEncode($query3))"
try {
    $result3 = Invoke-WebRequest -Uri $url3 -UseBasicParsing | ConvertFrom-Json
    if ($result3.data.result.Count -gt 0) {
        $total = [int]$result3.data.result[0].value[1]
        Write-Host "   ✓ Total requests: $total" -ForegroundColor Green
        if ($total -lt 10) {
            Write-Host "     ⚠ Low request count - generate more traffic for better visualization" -ForegroundColor Yellow
        }
    } else {
        Write-Host "   ✗ No data" -ForegroundColor Red
    }
} catch {
    Write-Host "   ✗ Query failed: $_" -ForegroundColor Red
}

# Test 4: Check if metrics exist
Write-Host "`n4. Checking available HTTP metrics..." -ForegroundColor Yellow
$query4 = "{__name__=~'http_server.*'}"
$url4 = "$baseUrl?query=$([System.Web.HttpUtility]::UrlEncode($query4))"
try {
    $result4 = Invoke-WebRequest -Uri $url4 -UseBasicParsing | ConvertFrom-Json
    $metricNames = $result4.data.result | ForEach-Object { $_.metric.__name__ } | Sort-Object -Unique
    Write-Host "   ✓ Found $($metricNames.Count) unique HTTP metrics:" -ForegroundColor Green
    $metricNames | ForEach-Object { Write-Host "     - $_" -ForegroundColor Cyan }
} catch {
    Write-Host "   ✗ Failed to list metrics: $_" -ForegroundColor Red
}

Write-Host "`n=== Summary ===" -ForegroundColor Green
Write-Host "If queries return data above, Grafana should show it too." -ForegroundColor Cyan
Write-Host "If not, check:" -ForegroundColor Yellow
Write-Host "  1. Time range in Grafana (should be 'Last 15 minutes')" -ForegroundColor White
Write-Host "  2. Generate more traffic: .\test-metrics.ps1" -ForegroundColor White
Write-Host "  3. Wait 30 seconds after generating traffic" -ForegroundColor White

