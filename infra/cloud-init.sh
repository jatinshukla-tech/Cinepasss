#!/bin/bash
set -euxo pipefail
dnf install -y nginx curl tar
systemctl enable --now nginx
mkdir -p /usr/share/nginx/html
cat > /usr/share/nginx/html/index.html <<'HTML'
<!doctype html><html lang="en"><head><meta charset="utf-8"><title>CinePass</title></head><body><h1>CinePass infrastructure ready</h1><p>Deploy the actual website using the approved GitHub Actions workflow.</p></body></html>
HTML
# Node Exporter: localhost only; access via approved SSH tunnel for local Prometheus.
useradd --system --no-create-home --shell /sbin/nologin node_exporter || true
ARCHIVE=/tmp/node_exporter.tar.gz
curl -fL --retry 3 -o "$ARCHIVE" https://github.com/prometheus/node_exporter/releases/download/v1.8.2/node_exporter-1.8.2.linux-amd64.tar.gz
tar -xzf "$ARCHIVE" -C /tmp
install -m 0755 /tmp/node_exporter-1.8.2.linux-amd64/node_exporter /usr/local/bin/node_exporter
cat > /etc/systemd/system/node_exporter.service <<'UNIT'
[Unit]
Description=Prometheus Node Exporter
After=network-online.target
[Service]
User=node_exporter
ExecStart=/usr/local/bin/node_exporter --web.listen-address=127.0.0.1:9100
Restart=always
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now node_exporter
