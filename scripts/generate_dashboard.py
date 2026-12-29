import json
from pathlib import Path

panels = [
    (
        "CPU Utilization (%)",
        '100 - avg(rate(node_cpu_seconds_total{mode="idle"}[2m])) * 100',
        "percent",
    ),
    (
        "Memory Utilization (%)",
        "(1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes) * 100",
        "percent",
    ),
    (
        "System Load",
        "node_load1",
        "short",
    ),
    (
        "Node Availability",
        'up{job="hpc-node"}',
        "short",
    ),
    (
        "Network Receive Rate",
        "sum(rate(node_network_receive_bytes_total[2m]))",
        "Bps",
    ),
    (
        "Network Transmit Rate",
        "sum(rate(node_network_transmit_bytes_total[2m]))",
        "Bps",
    ),
]

dashboard = {
    "uid": "aws-hpc-overview",
    "title": "AWS HPC Cluster Overview",
    "schemaVersion": 39,
    "version": 1,
    "refresh": "15s",
    "tags": ["AWS", "HPC", "Infrastructure"],
    "time": {"from": "now-15m", "to": "now"},
    "panels": [],
}

for i, (title, query, unit) in enumerate(panels):
    dashboard["panels"].append({
        "id": i + 1,
        "title": title,
        "type": "timeseries",
        "datasource": {
            "type": "prometheus",
            "uid": "hpc-prometheus",
        },
        "gridPos": {
            "x": (i % 2) * 12,
            "y": (i // 2) * 8,
            "w": 12,
            "h": 8,
        },
        "targets": [
            {"expr": query, "refId": "A"}
        ],
        "fieldConfig": {
            "defaults": {"unit": unit},
            "overrides": [],
        },
    })

root = Path(__file__).resolve().parents[1]
output = root / "monitoring/grafana/dashboards/hpc-overview.json"

output.parent.mkdir(parents=True, exist_ok=True)
output.write_text(json.dumps(dashboard, indent=2))

print(f"Dashboard generated: {output}")
