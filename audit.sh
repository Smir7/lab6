#!/bin/bash

set -e

echo "=== Лабораторная работа №6: Аудит безопасности Docker ==="
echo "Дата выполнения: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Создание директорий для отчетов
mkdir -p json text xlsx odt

echo "1. Проверка состояния Docker..."
echo "Docker версия: $(docker --version 2>/dev/null || echo 'Docker не установлен')"
echo ""

echo "2. Сбор информации о контейнерах..."
docker ps -a --format "table {{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}" > text/containers.txt 2>/dev/null || true
docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}" > text/images.txt 2>/dev/null || true

echo "3. Анализ конфигурационных файлов..."
{
    echo "=== АНАЛИЗ КОНФИГУРАЦИОННЫХ ФАЙЛОВ ==="
    echo ""
    echo "docker-compose.yml:"
    echo "------------------"
    if [ -f docker-compose.yml ]; then
        echo "Найденные проблемы:"
        echo "1. Хардкод секретов:"
        grep -n "PASSWORD\|SECRET\|KEY" docker-compose.yml 2>/dev/null || echo "   Не найдено"
        echo ""
    else
        echo "Файл не найден"
    fi
    
    echo ""
    echo "vulnerable-app.yml:"
    echo "-------------------"
    if [ -f vulnerable-app.yml ]; then
        echo "АНТИПАТТЕРНЫ БЕЗОПАСНОСТИ:"
        echo ""
        echo "1. Привилегированные контейнеры (CRITICAL):"
        grep -n "privileged:" vulnerable-app.yml 2>/dev/null || echo "   Не найдено"
        echo ""
        echo "2. Запуск от пользователя root (HIGH):"
        grep -n "user: root" vulnerable-app.yml 2>/dev/null || echo "   Не найдено"
        echo ""
        echo "3. Сеть хоста (HIGH):"
        grep -n "network_mode: host" vulnerable-app.yml 2>/dev/null || echo "   Не найдено"
        echo ""
        echo "4. Доступ к Docker socket (CRITICAL):"
        grep -n "docker.sock" vulnerable-app.yml 2>/dev/null || echo "   Не найдено"
        echo ""
        echo "5. Хардкод секретов (MEDIUM):"
        grep -n "PASSWORD\|SECRET\|KEY" vulnerable-app.yml 2>/dev/null || echo "   Не найдено"
        echo ""
        echo "6. Избыточные capabilities (HIGH):"
        grep -n "cap_add:" vulnerable-app.yml 2>/dev/null || echo "   Не найдено"
        echo ""
        echo "7. Отключенные security profiles (MEDIUM):"
        grep -n "seccomp\|apparmor" vulnerable-app.yml 2>/dev/null || echo "   Не найдено"
    else
        echo "Файл не найден"
    fi
} > text/config_analysis.txt

echo "4. Создание JSON отчета..."
cat > json/security_report.json << JSON_EOF
{
  "lab_number": 6,
  "title": "Аудит безопасности Docker",
  "audit_date": "$(date -I)",
  "author": "Ольга",
  "summary": {
    "files_analyzed": ["docker-compose.yml", "vulnerable-app.yml"],
    "vulnerabilities_found": 7,
    "risk_level": "HIGH",
    "recommendations_count": 8
  },
  "findings": [
    {
      "id": "VULN-001",
      "name": "Привилегированные контейнеры",
      "severity": "critical",
      "description": "Контейнеры запущены с полными привилегиями хоста",
      "location": "vulnerable-app.yml:9,21",
      "mitigation": "Удалить privileged: true"
    },
    {
      "id": "VULN-002",
      "name": "Запуск от пользователя root",
      "severity": "high",
      "description": "Контейнеры запускаются от суперпользователя",
      "location": "vulnerable-app.yml:10",
      "mitigation": "Использовать non-root пользователей"
    },
    {
      "id": "VULN-003",
      "name": "Хардкод секретов",
      "severity": "medium",
      "description": "Секреты хранятся в открытом виде в конфигурационных файлах",
      "location": "docker-compose.yml:20,30; vulnerable-app.yml:16-18,28",
      "mitigation": "Использовать Docker Secrets или внешние vault"
    }
  ],
  "recommendations": [
    "Использовать принцип минимальных привилегий",
    "Запускать контейнеры от non-root пользователей",
    "Не использовать privileged режим без крайней необходимости",
    "Ограничивать capabilities контейнеров",
    "Включать security profiles (AppArmor, Seccomp)",
    "Использовать secrets management",
    "Регулярно обновлять базовые образы",
    "Внедрять сканирование уязвимостей в CI/CD"
  ]
}
JSON_EOF

echo "5. Создание простых отчетов..."
python3 -c "
from datetime import datetime

# Создание простого текстового отчета
with open('text/simple_report.txt', 'w') as f:
    f.write('ОТЧЕТ ПО ЛАБОРАТОРНОЙ РАБОТЕ №6\\n')
    f.write('=' * 50 + '\\n')
    f.write(f'Дата: {datetime.now().strftime(\"%Y-%m-%d %H:%M:%S\")}\\n')
    f.write('Выполнил: Ольга\\n')
    f.write('\\nНАЙДЕННЫЕ УЯЗВИМОСТИ:\\n')
    f.write('1. Привилегированные контейнеры\\n')
    f.write('2. Запуск от пользователя root\\n')
    f.write('3. Хардкод секретов\\n')
    f.write('4. Доступ к Docker socket\\n')
    f.write('5. Использование сети хоста\\n')
    f.write('\\nРЕКОМЕНДАЦИИ:\\n')
    f.write('1. Удалить privileged режим\\n')
    f.write('2. Использовать non-root пользователей\\n')
    f.write('3. Внедрить управление секретами\\n')
    f.write('4. Ограничить capabilities\\n')

print('✓ Отчеты созданы')
"

echo ""
echo "=== АУДИТ ЗАВЕРШЕН ==="
echo ""
echo "Созданные файлы:"
echo "  text/containers.txt      - информация о контейнерах"
echo "  text/images.txt          - информация об образах"
echo "  text/config_analysis.txt - анализ конфигураций"
echo "  text/simple_report.txt   - сводный отчет"
echo "  json/security_report.json - JSON отчет"
echo ""
echo "Для просмотра результатов:"
echo "  cat text/config_analysis.txt"
echo "  cat text/simple_report.txt"
