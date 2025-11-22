# Quick Fix Guide - Dashboard Not Showing Data

## ✅ What's Confirmed Working

- OTEL Collector receiving data: ✅
- Prometheus scraping: ✅  
- Metrics available: ✅ (`http_server_duration_milliseconds_count`)

## 🎯 Most Likely Issue: Time Range

Grafana dashboards need the correct time range to show data.

### Fix Steps:

1. **Open Grafana**: http://localhost:3001 (admin/admin)

2. **Go to Dashboard**:
   - Click "Dashboards" (left menu)
   - Click "Browse"
   - Find "Temporal Observability Dashboard"
   - Click to open it

3. **Fix Time Range**:
   - Look at top right corner
   - Click the time picker (shows current range)
   - Select **"Last 15 minutes"** or **"Last 1 hour"**
   - Click **"Apply"**

4. **Refresh**:
   - Click the refresh button (circular arrow, top right)
   - Or press `Ctrl+R`

5. **Generate Traffic** (if still no data):
   ```powershell
   .\test-metrics.ps1
   ```
   Wait 30 seconds, then refresh dashboard again.

## 🧪 Verify Data Exists First

Before checking Grafana, verify Prometheus has data:

1. Go to http://localhost:9090
2. In the query box, paste:
   ```
   http_server_duration_milliseconds_count
   ```
3. Click "Execute"
4. If you see results, data exists - Grafana should show it too

## 📝 Test Query in Prometheus

Try this exact query that the dashboard uses:
```
sum(rate(http_server_duration_milliseconds_count[5m])) by (http_route, http_method)
```

If this returns data in Prometheus, the dashboard should show it after:
- Setting correct time range
- Refreshing

## 🔍 Common Issues

### Issue: "No data" in all panels
**Solution**: 
- Check time range (must include when traffic was generated)
- Generate more traffic
- Wait 30 seconds for metrics to export

### Issue: Some panels show data, others don't
**Solution**:
- Rate queries need multiple data points
- Generate sustained traffic over 1-2 minutes
- Histogram queries need enough samples

### Issue: Dashboard not found
**Solution**:
- Check Grafana logs: `docker-compose logs grafana`
- Restart Grafana: `docker-compose restart grafana`
- Dashboard should auto-load from `grafana/dashboards/` folder

## ✅ Success Checklist

- [ ] Prometheus shows metrics when querying directly
- [ ] Grafana time range set to "Last 15 minutes" or "Last 1 hour"  
- [ ] Dashboard refreshed after setting time range
- [ ] Traffic generated within the time range
- [ ] Waited 30+ seconds after generating traffic

If all checked and still no data, share the link you mentioned and I'll follow those specific steps!

