#!/bin/bash

echo "=== Fixing Nginx Configuration ==="

echo "=== Updating Nginx configuration to use correct container paths ==="
cat > /root/comm-platform/nginx/conf.d/comm-platform.conf << 'EOF'
server {
    listen 80;
    server_name localhost;

    root /usr/share/nginx/html;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://host.docker.internal:8000/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /devices/ {
        proxy_pass http://host.docker.internal:8001/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /calls/ {
        proxy_pass http://host.docker.internal:8002/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /records/ {
        proxy_pass http://host.docker.internal:8003/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /alarms/ {
        proxy_pass http://host.docker.internal:8004/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
EOF

echo "=== Restarting Nginx ==="
docker restart comm-nginx

echo "=== Waiting for Nginx to start ==="
sleep 3

echo "=== Testing frontend access ==="
curl -s http://127.0.0.1/ | head -5

echo ""
echo "=== Testing API proxy ==="
curl -s http://127.0.0.1/devices/ || echo "Device API not responding"

echo ""
echo "=== Nginx configuration fixed ==="