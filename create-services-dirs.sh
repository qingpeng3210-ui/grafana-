#!/bin/bash

echo "=== Creating services directory ==="
mkdir -p /root/comm-platform/services

echo "=== Transferring service directories ==="
cd /root/comm-platform/services

echo "=== Creating device-service ==="
mkdir -p device-service/{controller,model,router}
echo "Creating device-service files..."

echo "=== Creating call-service ==="
mkdir -p call-service/{controller,model,router}
echo "Creating call-service files..."

echo "=== Creating record-service ==="
mkdir -p record-service/{controller,model,router}
echo "Creating record-service files..."

echo "=== Creating alarm-service ==="
mkdir -p alarm-service/{controller,model,router}
echo "Creating alarm-service files..."

echo "=== Directory structure created ==="
ls -la /root/comm-platform/services/