# ShopNest – Monitoring & Observability Architecture

## 1. Observability Strategy

The ShopNest observability framework integrates three key data streams:

1. **Metrics (Time-Series)**: Prometheus scrapes real-time application and infrastructure telemetry.
2. **Logs (Structured Events)**: JSON-formatted stdout logs emitted by containers and collected by CloudWatch Container Insights / Loki.
3. **Alarms & Alerts**: Automated threshold evaluation via Alertmanager and AWS CloudWatch Metric Alarms.

## 2. Telemetry Flow

```mermaid
flowchart LR
    App["FastAPI Pods (:8000/metrics)"] -->|Scrape 15s| Prom["Prometheus Server"]
    Nodes["Kubernetes Node Exporter"] -->|Scrape 15s| Prom
    Prom --> Grafana["Grafana Dashboards"]
    Prom --> Alertmanager["Prometheus Alertmanager"]
    Alertmanager --> Slack["Slack #shopnest-alerts"]
    Alertmanager --> Email["On-Call Email"]
    RDS["Amazon RDS PostgreSQL"] --> CloudWatch["AWS CloudWatch Metrics"]
    CloudWatch --> SNS["Amazon SNS Topic"]
```

## 3. Four Golden Signals Implementation

| Signal | Source / Metric | Prometheus Expression / CloudWatch Metric | Threshold |
| :--- | :--- | :--- | :--- |
| **Latency** | FastAPI `/metrics` | `histogram_quantile(0.95, sum(rate(shopnest_http_request_duration_seconds_bucket[5m])) by (le))` | Alert if > 500ms for 3m |
| **Traffic** | FastAPI `/metrics` | `sum(rate(shopnest_http_requests_total[1m])) by (endpoint)` | Monitored in Grafana APM |
| **Errors** | FastAPI `/metrics` | `sum(rate(shopnest_http_requests_total{status_code=~"5.."}[5m]))` | Alert if > 5% total requests |
| **Saturation** | Nodes & RDS | `node_cpu_seconds_total` & `AWS/RDS CPUUtilization` | Alert if > 80% for 5m |
