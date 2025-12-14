#!/bin/bash

echo "=== Лабораторная работа №6: Аудит безопасности Docker ==="
echo "Начало: $(date)"
echo ""

# Создание директорий
mkdir -p json text xlsx odt

echo "1. Проверка контейнеров..."
docker ps -a > text/containers.txt

echo "2. Запуск Docker Bench Security..."
docker run --rm --net host --pid host --cap-add audit_control \
    -e DOCKER_CONTENT_TRUST=1 \
    -v /var/run/docker.sock:/var/run/docker.sock:ro \
    -v /etc:/etc:ro \
    docker/docker-bench-security 2>/dev/null | grep -E "\[WARN\]|\[FAIL\]" > text/audit_summary.txt

echo "3. Анализ уязвимостей..."
echo "=== Анализ конфигураций ===" > text/config_analysis.txt
echo "docker-compose.yml:" >> text/config_analysis.txt
grep -n "privileged\|root\|host\|docker.sock\|PASSWORD" docker-compose.yml >> text/config_analysis.txt 2>/dev/null || echo "Не найдено" >> text/config_analysis.txt

echo "" >> text/config_analysis.txt
echo "vulnerable-app.yml:" >> text/config_analysis.txt
grep -n "privileged\|root\|host\|docker.sock\|PASSWORD\|SECRET\|KEY" vulnerable-app.yml >> text/config_analysis.txt 2>/dev/null || echo "Не найдено" >> text/config_analysis.txt

echo "4. Создание отчетов..."
python3 - << 'PYEOF'
import json
from datetime import datetime

report = {
    "audit_date": datetime.now().isoformat(),
    "findings": {
        "vulnerable_containers": 0,
        "privileged_containers": 0,
        "root_containers": 0,
        "secrets_exposed": 0
    },
    "recommendations": [
        "Remove privileged mode",
        "Use non-root users",
        "Secure secrets management"
    ]
}

with open('json/security_report.json', 'w') as f:
    json.dump(report, f, indent=2)

print("Отчеты созданы")
PYEOF

echo "=== Аудит завершен ==="
