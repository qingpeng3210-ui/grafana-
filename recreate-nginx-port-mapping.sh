#!/bin/bash

echo "=== Recreating Nginx with explicit port mapping ==="

echo "=== Stopping and removing existing Nginx ==="
docker stop comm-nginx
docker rm comm-nginx

echo "=== Checking if port 80 is in use ==="
netstat -tlnp | grep :80 || echo "Port 80 is free"

echo "=== Starting Nginx with explicit port mapping ==="
docker run -d \
  --name comm-nginx \
  -p 80:80 \
  -v /root/comm-platform/nginx/nginx.conf:/etc/nginx/nginx.conf:ro \
  -v /root/comm-platform/nginx/conf.d:/etc/nginx/conf.d:ro \
  -v /root/comm-platform/frontend/dist:/usr/share/nginx/html:ro \
  nginx:latest

echo "=== Waiting for Nginx to start ==="
sleep 5

echo "=== Checking if Nginx is listening on port 80 ==="
netstat -tlnp | grep :80

echo ""
echo "=== Checking Nginx logs ==="
docker logs comm-nginx | tail -20

echo ""
echo "=== Testing frontend access ==="
curl -I http://127.0.0.1/ 2>&1 || echo "Frontend not accessible"

echo ""
echo "=== Testing API endpoints ==="
echo "Testing devices:"
curl -s http://127.0.0.1/devices 2>&1 || echo "Devices API not accessible"
echo ""
echo "Testing calls:"
curl -s http://127.0.0.1/calls 2>&1 || echo "Calls API not accessible"

echo ""
echo "=== Nginx recreation complete ==="