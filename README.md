# Лабораторная работа №6: Аудит безопасности Docker

## Описание
Лабораторная работа посвящена изучению практик аудита безопасности Docker контейнеров с использованием Docker Bench Security и анализу уязвимых конфигураций.

## Структура репозитория
lab06/
├── audit.sh # Скрипт аудита безопасности
├── docker-compose.yml # Основное приложение (небезопасная конфигурация)
├── vulnerable-app.yml # Уязвимое приложение (антипаттерны)
├── config/
│ └── nginx.conf # Конфигурация Nginx
├── secure-docker-compose.yml # Исправленная безопасная конфигурация
├── secure-vulnerable-app.yml # Исправленная безопасная конфигурация
├── lab6-report.md # Полный отчет по лабораторной работе
├── json/ # JSON отчеты
├── text/ # Текстовые отчеты
├── xlsx/ # Excel отчеты
└── odt/ # OpenDocument отчеты

text

## Задание
1. Установка Docker Engine
2. Настройка Docker Bench Security
3. Развертывание уязвимых приложений
4. Проведение аудита безопасности
5. Анализ найденных уязвимостей
6. Разработка рекомендаций по исправлению

## Найденные уязвимости
- Привилегированные контейнеры (privileged: true)
- Запуск от пользователя root
- Хардкод секретов в environment variables
- Монтирование docker.sock внутрь контейнера
- Использование сети хоста
- Отключенные security profiles
- Избыточные capabilities

## Запуск
```bash
# Установите зависимости
python3 -m venv venv
source venv/bin/activate
pip install openpyxl odfpy

# Запустите приложения
docker-compose up -d
docker-compose -f vulnerable-app.yml up -d

# Выполните аудит
./audit.sh

# Остановите приложения
docker-compose down
docker-compose -f vulnerable-app.yml down