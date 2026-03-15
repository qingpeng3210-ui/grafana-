#!/bin/bash

echo "=== Recreating Nginx with host network ==="

echo "=== Stopping and removing existing Nginx ==="
docker stop comm-nginx
docker rm comm-nginx

echo "=== Starting Nginx with host network ==="
docker run -d \
  --name comm-nginx \
  --network host \
  -v /root/comm-platform/nginx/nginx.conf:/etc/nginx/nginx.conf:ro \
  -v /root/comm-platform/nginx/conf.d:/etc/nginx/conf.d:ro \
  -v /root/comm-platform/frontend/dist:/usr/share/nginx/html:ro \
  nginx:latest

echo "=== Waiting for Nginx to start ==="
sleep 3

echo "=== Testing frontend access ==="
curl -s http://127.0.0.1/ | head -5

echo ""
echo "=== Testing API proxy ==="
curl -s http://127.0.0.1/devices/ || echo "Device API not responding"

echo ""
echo "=== Checking Nginx status ==="
docker ps | grep comm-nginx

echo ""
echo "=== Nginx recreated with host network ==="