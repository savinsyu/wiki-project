#!/bin/bash

# ================= НАСТРОЙКИ И ЦВЕТА =================
export PYTHONIOENCODING="utf-8"
export PYTHONUNBUFFERED="1"

# Фиксируем порт и отключаем debug (production-режим)
export PORT="${PORT:-8000}"
export FLASK_ENV="production"

PUBLIC_IP="46.253.132.7"

RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
GRAY='\033[0;37m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PYTHON_BIN="python3"
VENV_DIR="$SCRIPT_DIR/venv"
PYTHON_VENV="$VENV_DIR/bin/python"

# ================= 1. ВИРТУАЛЬНОЕ ОКРУЖЕНИЕ =================
echo -e "${CYAN}1. Проверка виртуального окружения...${NC}"

if [ ! -d "$VENV_DIR" ]; then
    echo -e "${CYAN}Виртуальное окружение не найдено. Создаем новое...${NC}"
    $PYTHON_BIN -m venv "$VENV_DIR"
    if [ $? -ne 0 ]; then
        echo -e "${RED}Ошибка создания venv. Убедитесь, что установлен пакет python3-venv:${NC}"
        echo -e "${YELLOW}sudo apt update && sudo apt install python3-venv${NC}"
        exit 1
    fi
    echo -e "${GREEN}Виртуальное окружение успешно создано.${NC}"
fi

if ! "$PYTHON_VENV" -m pip --version &>/dev/null; then
    echo -e "${RED}pip отсутствует в виртуальном окружении.${NC}"
    echo -e "${YELLOW}Выполните один раз:${NC}"
    echo -e "${YELLOW}  sudo apt update && sudo apt install python3-venv python3-pip${NC}"
    echo -e "${YELLOW}  rm -rf $VENV_DIR${NC}"
    echo -e "${YELLOW}  $PYTHON_BIN -m venv --clear $VENV_DIR${NC}"
    exit 1
fi

# ================= 2. ЗАВИСИМОСТИ =================
echo -e "${CYAN}2. Установка зависимостей...${NC}"
"$PYTHON_VENV" -m pip install --upgrade pip > /dev/null

REQ_PATH="$SCRIPT_DIR/requirements.txt"
if [ -f "$REQ_PATH" ]; then
    "$PYTHON_VENV" -m pip install -r "$REQ_PATH"
    if [ $? -ne 0 ]; then
        echo -e "${RED}Ошибка установки зависимостей из requirements.txt.${NC}"
        echo -e "${YELLOW}Проверьте, что в файле есть mysql-connector-python.${NC}"
        exit 1
    fi
    echo -e "${GREEN}Зависимости из requirements.txt установлены.${NC}"
else
    echo -e "${CYAN}requirements.txt не найден. Пропускаем установку.${NC}"
fi

# ================= 2.5. МИГРАЦИИ =================
echo -e "${CYAN}2.5. Запуск файла миграции базы данных...${NC}"
MIGRATION_SCRIPT="$SCRIPT_DIR/modules/migration.py"

if [ -f "$MIGRATION_SCRIPT" ]; then
    "$PYTHON_VENV" "$MIGRATION_SCRIPT"
    if [ $? -ne 0 ]; then
        echo -e "${RED}Ошибка при выполнении миграции базы данных.${NC}"
        exit 1
    fi
    echo -e "${GREEN}Миграция базы данных успешно завершена.${NC}"
else
    echo -e "${RED}Файл миграции не найден по пути: $MIGRATION_SCRIPT${NC}"
    exit 1
fi

# ================= 3. ЗАПУСК ПРИЛОЖЕНИЯ =================
echo -e "${CYAN}3. Запуск приложения на 0.0.0.0:${PORT} (production)...${NC}"

LOG_FILE="$SCRIPT_DIR/app.log"
"$PYTHON_VENV" -u "$SCRIPT_DIR/app.py" > "$LOG_FILE" 2>&1 &
APP_PID=$!

# Ждём, пока порт реально начнёт слушаться (до 30 секунд)
LISTENING=0
for i in {1..30}; do
    if ss -tln 2>/dev/null | grep -qE "[:.]${PORT}[[:space:]]"; then
        LISTENING=1
        break
    fi
    if ! kill -0 "$APP_PID" 2>/dev/null; then
        break
    fi
    sleep 1
done

if ! kill -0 "$APP_PID" 2>/dev/null; then
    echo -e "${RED}Приложение завершилось с ошибкой. Лог:${NC}"
    cat "$LOG_FILE"
    exit 1
fi

if [ "$LISTENING" -eq 1 ]; then
    APP_URL="http://${PUBLIC_IP}:${PORT}/"
    echo -e "\n${GREEN}=========================================${NC}"
    echo -e "${GREEN} APPLICATION STARTED SUCCESSFULLY${NC}"
    echo -e "${CYAN} Public Link:      ${YELLOW}$APP_URL${NC}"
    echo -e "${CYAN} Local Link:       ${YELLOW}http://127.0.0.1:${PORT}/${NC}"
    echo -e "${CYAN} Application Port: ${YELLOW}$PORT${NC}"
    echo -e "${GREEN}=========================================${NC}\n"

    # Проверяем, что слушается именно 0.0.0.0, а не 127.0.0.1
    if ss -tln 2>/dev/null | grep -qE "0\.0\.0\.0:${PORT}[[:space:]]"; then
        echo -e "${GREEN}Приложение слушает 0.0.0.0:${PORT} — доступ по публичному IP возможен.${NC}"
    else
        echo -e "${YELLOW}ВНИМАНИЕ: порт ${PORT} слушается не на 0.0.0.0. Проверьте host в app.py.${NC}"
    fi

    # xdg-open на сервере без GUI бесполезен; открываем только если есть DISPLAY
    if [ -n "$DISPLAY" ] && command -v xdg-open &> /dev/null; then
        echo -e "${CYAN}Открываем браузер...${NC}"
        xdg-open "$APP_URL" &> /dev/null &
    else
        echo -e "${YELLOW}Графическая среда не обнаружена. Откройте ссылку вручную: $APP_URL${NC}"
    fi
else
    echo -e "${YELLOW}Порт ${PORT} не начал слушаться за 30 секунд. Проверьте $LOG_FILE${NC}"
    echo -e "${YELLOW}Первые строки лога:${NC}"
    head -20 "$LOG_FILE"
fi

# Держим скрипт живым, пока работает приложение
wait "$APP_PID"
echo -e "${YELLOW}Процесс приложения завершен. Скрипт останавливается.${NC}"