# Dashboard Fix Applied

## Issue Identified

The dashboard was using hardcoded datasource UIDs (`"uid": "prometheus"`) that didn't match Grafana's auto-generated UIDs.

## Fix Applied

1. **Updated dashboard to use default datasource**: Changed `"uid": "prometheus"` to `"uid": "-- Grafana --"` which tells Grafana to use the default datasource (Prometheus is set as default)

2. **Removed UID from datasource provisioning**: Let Grafana auto-assign UIDs to avoid conflicts

## How to Verify

1. **Wait for Grafana to restart** (about 10 seconds)

2. **Open Grafana**: http://localhost:3001

3. **Go to Dashboard**:
   - Dashboards → Browse
   - Open "Temporal Observability Dashboard"

4. **Set Time Range**:
   - Click time picker (top right)
   - Select "Last 15 minutes"
   - Click "Apply"

5. **Generate Fresh Traffic**:
   ```powershell
   .\test-metrics.ps1
   ```

6. **Wait 30 seconds, then refresh dashboard**

## Expected Result

You should now see:
- HTTP Request Rate panel showing data
- HTTP Latency panels showing P95/P99
- Status Codes panel showing distribution
- Total Requests stat showing current rate

## If Still No Data

1. **Check if datasource is default**:
   - Configuration → Data Sources
   - Prometheus should have "Default" badge
   - If not, click "Set as default"

2. **Test query in Explore**:
   - Go to Explore
   - Select Prometheus
   - Query: `sum(rate(http_server_duration_milliseconds_count[5m])) by (http_route, http_method)`
   - If this works, dashboard should too

3. **Check panel queries**:
   - Edit a panel
   - Check "Query inspector"
   - See if query executes successfully

The main fix was changing the datasource UID reference to use the default datasource instead of a hardcoded UID.



