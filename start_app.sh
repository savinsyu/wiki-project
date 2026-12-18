#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Фиксируем порт и отключаем debug (production-режим)
export SECRET_KEY='REDACTED_KEY_3'
export PORT=8000
export FLASK_ENV=production

exec "$SCRIPT_DIR/venv/bin/python" "$SCRIPT_DIR/app.py"