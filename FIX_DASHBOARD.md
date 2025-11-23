# Fix Grafana Dashboard "No Data" Issue

## The Problem

The dashboard is configured to use a Prometheus datasource with UID `prometheus`, but your manually added datasource might have a different UID.

## Solution 1: Set the Correct UID (Recommended)

### Step 1: Check Current Datasource UID

1. In Grafana, go to **Connections** → **Data sources**
2. Click on **Prometheus**
3. Look at the URL in your browser - it will be something like:
   ```
   http://localhost:3001/connections/datasources/edit/ddjp9abcd1234
   ```
   The part after `/edit/` is your datasource UID

### Step 2: Update the Datasource UID

1. Scroll down on the Prometheus datasource settings page
2. Look for the **UID** field (might be in an advanced section)
3. Change it to: `prometheus` (exactly this, lowercase)
4. Click **Save & test**

### Step 3: Refresh the Dashboard

1. Go back to your Temporal Observability Dashboard
2. Hit `Ctrl+R` or click the refresh button
3. The data should now appear! 🎉

## Solution 2: Re-import the Dashboard

If Solution 1 doesn't work, re-import the dashboard:

1. Delete the current dashboard (Dashboard settings → Delete)
2. Go to **Dashboards** → **New** → **Import**
3. Upload `grafana/dashboards/temporal-metrics.json`
4. In the import screen, **manually select your Prometheus datasource** from the dropdown
5. Click **Import**

The dashboard will now use whatever datasource you selected!

## Solution 3: Quick Test in Explore

To verify metrics are working:

1. Go to **Explore** (compass icon)
2. Select **Prometheus** from the dropdown
3. Enter this query:
   ```promql
   temporal_workflow_completed_total
   ```
4. Click **Run query**

You should see data! If you see data here but not in the dashboard, it's definitely a datasource UID mismatch.

## Verify Metrics Are Flowing

Run this in PowerShell to confirm:

```powershell
# Check OTel Collector has metrics
Invoke-WebRequest -Uri "http://localhost:9090/metrics" -UseBasicParsing | Select-Object -ExpandProperty Content | Select-String "temporal_workflow" | Select-Object -First 5

# Check Prometheus has scraped them
Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=temporal_workflow_completed_total" -UseBasicParsing | Select-Object -ExpandProperty Content | ConvertFrom-Json | Select-Object -ExpandProperty data
```

If both show results, your metrics pipeline is working perfectly!

## Alternative: Create Dashboard from Scratch

If you want to start fresh:

1. Create a new dashboard
2. Add a panel
3. Select **Prometheus** datasource
4. Use queries like:

```promql
# Workflow rate
rate(temporal_workflow_completed_total[5m])

# Workflow success rate
rate(temporal_workflow_completed_total[5m]) / (rate(temporal_workflow_completed_total[5m]) + rate(temporal_workflow_failed_total[5m]))

# Workflow duration p95
histogram_quantile(0.95, sum(rate(temporal_workflow_endtoend_latency_bucket[5m])) by (le))

# Worker task slots
temporal_worker_task_slots_available
temporal_worker_task_slots_used
```

## Quick Fix Script

Run this to check everything:

```powershell
Write-Host "Checking Temporal Observability Stack..." -ForegroundColor Cyan

# Check if metrics are in OTel Collector
Write-Host "`n1. OTel Collector Metrics:" -ForegroundColor Yellow
$otelMetrics = Invoke-WebRequest -Uri "http://localhost:9090/metrics" -UseBasicParsing
if ($otelMetrics.Content -match "temporal_workflow") {
    Write-Host "   ✅ Temporal metrics found in OTel Collector" -ForegroundColor Green
} else {
    Write-Host "   ❌ No Temporal metrics in OTel Collector" -ForegroundColor Red
    Write-Host "   → Is the worker running? Run: npm run worker" -ForegroundColor Yellow
}

# Check if Prometheus has scraped them
Write-Host "`n2. Prometheus Metrics:" -ForegroundColor Yellow
try {
    $promQuery = Invoke-WebRequest -Uri "http://localhost:9091/api/v1/query?query=temporal_workflow_completed_total" -UseBasicParsing
    $promData = ($promQuery.Content | ConvertFrom-Json).data.result
    
    if ($promData.Count -gt 0) {
        Write-Host "   ✅ Prometheus has Temporal metrics" -ForegroundColor Green
        Write-Host "   📊 Workflow count: $($promData[0].value[1])" -ForegroundColor White
    } else {
        Write-Host "   ⚠️ Prometheus has no data yet" -ForegroundColor Yellow
        Write-Host "   → Execute some workflows first" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   ❌ Cannot query Prometheus" -ForegroundColor Red
}

# Check Grafana
Write-Host "`n3. Grafana:" -ForegroundColor Yellow
try {
    $grafana = Invoke-WebRequest -Uri "http://localhost:3001/api/health" -UseBasicParsing
    Write-Host "   ✅ Grafana is running" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Grafana is not responding" -ForegroundColor Red
}

Write-Host "`n4. Solution:" -ForegroundColor Cyan
Write-Host "   If metrics are in Prometheus but dashboard shows 'No Data':" -ForegroundColor White
Write-Host "   → The datasource UID is mismatched" -ForegroundColor Yellow
Write-Host "`n   Fix: In Grafana > Connections > Data sources > Prometheus" -ForegroundColor White
Write-Host "   → Set UID field to: prometheus" -ForegroundColor Green
Write-Host "   → Click 'Save & test'" -ForegroundColor White
Write-Host "   → Refresh dashboard" -ForegroundColor White

Write-Host "`n📖 See FIX_DASHBOARD.md for detailed instructions" -ForegroundColor Cyan
```

Save this as `check-metrics.ps1` and run it!

## Expected Result

After fixing the UID, your dashboard should show:
- ✅ Workflow Execution Rate graph with lines
- ✅ Workflow Success Rate gauge (should show ~100% if no failures)
- ✅ Total Workflows counter
- ✅ Execution time graphs
- ✅ Worker capacity metrics
- ✅ Memory and CPU graphs

## Still Not Working?

If you still see "No Data" after setting the UID:

1. **Execute more workflows:**
   ```powershell
   for ($i = 1; $i -le 10; $i++) {
       Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" `
           -Method POST `
           -ContentType "application/json" `
           -Body "{`"postId`": $i, `"albumId`": $i}"
       Start-Sleep -Seconds 2
   }
   ```

2. **Check time range:** Click the time picker (top right) and select "Last 15 minutes"

3. **Check auto-refresh:** Set it to "5s" in the top right

4. **Verify datasource in panel:**
   - Edit any panel (click title → Edit)
   - Check that it's using your Prometheus datasource
   - If not, select it from the dropdown
   - Click Apply

## Contact Me

If none of this works, let me know and I'll help debug further!

