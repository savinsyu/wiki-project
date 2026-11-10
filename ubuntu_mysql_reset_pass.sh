#!/usr/bin/env bash
set -euo pipefail

# Запрашиваем новый пароль скрытым вводом (символы не отображаются)
echo "Введите новый пароль для MySQL root:"
read -s NEW_PASSWORD
echo

# Проверяем, что пароль не пустой
if [[ -z "$NEW_PASSWORD" ]]; then
  echo "Ошибка: пароль не может быть пустым." >&2
  exit 1
fi

# Повторный ввод для подтверждения
echo "Повторите пароль:"
read -s NEW_PASSWORD_CONFIRM
echo

if [[ "$NEW_PASSWORD" != "$NEW_PASSWORD_CONFIRM" ]]; then
  echo "Ошибка: пароли не совпадают." >&2
  exit 1
fi

# 1. Останавливаем MySQL
sudo systemctl stop mysql

# 2. Запускаем сервер без проверки привилегий и без сети
sudo mysqld_safe --skip-grant-tables --skip-networking &
sleep 5   # даём серверу время подняться

# 3. Смена пароля (MySQL 8.0+)
sudo mysql -u root <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${NEW_PASSWORD}';
FLUSH PRIVILEGES;
EXIT;
SQL

# 4. Останавливаем сервер в небезопасном режиме
sudo pkill mysqld || true
sleep 3

# 5. Запускаем MySQL штатно
sudo systemctl start mysql

# 6. Проверяем вход с новым паролем — пароль вводится интерактивно
mysql -u root -p -e "SELECT 'Пароль изменён, вход работает';"

# 7. Очищаем переменные с паролем из памяти
unset NEW_PASSWORD NEW_PASSWORD_CONFIRM
