#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Фиксируем порт и отключаем debug (production-режим)
export SECRET_KEY='KxfaWYjHLe8JB_kOGm2Tl2CY5BXspPtJY5tEGUkrPg0'
export PORT=8000
export FLASK_ENV=production

exec "$SCRIPT_DIR/venv/bin/python" "$SCRIPT_DIR/app.py"