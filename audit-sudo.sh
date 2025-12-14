#!/bin/bash

echo "=== Запуск аудита с sudo ==="

# Запуск Docker Bench Security с sudo
sudo docker run --rm --net host --pid host --cap-add audit_control \
    -e DOCKER_CONTENT_TRUST=1 \
    -v /var/run/docker.sock:/var/run/docker.sock:ro \
    -v /etc:/etc:ro \
    --label docker_bench_security \
    docker/docker-bench-security 2>&1 | grep -E "\[WARN\]|\[FAIL\]" | head -20

echo ""
echo "=== Запущенные контейнеры ==="
sudo docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"

echo ""
echo "=== Анализ уязвимостей ==="
echo "1. Проверка привилегированных контейнеров:"
sudo docker ps --format "{{.Names}}" | while read name; do
    if sudo docker inspect $name | grep -q '"Privileged": true'; then
        echo "   ✓ $name - PRIVILEGED CONTAINER"
    fi
done

echo ""
echo "2. Проверка root пользователей:"
sudo docker ps --format "{{.Names}}" | while read name; do
    user=$(sudo docker inspect $name | grep -o '"User":"[^"]*"' | cut -d'"' -f4)
    if [ "$user" == "root" ] || [ -z "$user" ]; then
        echo "   ✓ $name - RUNS AS ROOT"
    fi
done
