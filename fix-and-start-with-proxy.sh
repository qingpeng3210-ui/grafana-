#!/bin/bash

echo "=== Setting Go proxy for China ==="
export GOPROXY=https://goproxy.cn,direct
export GO111MODULE=on

echo "=== Fixing go.sum and starting all services ==="

cd /root/comm-platform/services

echo "=== Fixing and starting device-service ==="
cd device-service
rm -f go.sum
go mod tidy
nohup go run main.go > device-service.log 2>&1 &
echo "device-service started with PID: $!"
cd ..

echo "=== Fixing and starting call-service ==="
cd call-service
rm -f go.sum
go mod tidy
nohup go run main.go > call-service.log 2>&1 &
echo "call-service started with PID: $!"
cd ..

echo "=== Fixing and starting record-service ==="
cd record-service
rm -f go.sum
go mod tidy
nohup go run main.go > record-service.log 2>&1 &
echo "record-service started with PID: $!"
cd ..

echo "=== Fixing and starting alarm-service ==="
cd alarm-service
rm -f go.sum
go mod tidy
nohup go run main.go > alarm-service.log 2>&1 &
echo "alarm-service started with PID: $!"
cd ..

echo "=== All services started ==="
sleep 10
ps aux | grep "go run main.go" | grep -v grep