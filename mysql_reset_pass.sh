#!/usr/bin/env bash
set -euo pipefail

echo "Введите новый пароль для MySQL root:"
read -s NEW_PASSWORD
echo

if [[ -z "$NEW_PASSWORD" ]]; then
  echo "Ошибка: пароль не может быть пустым." >&2
  exit 1
fi

echo "Повторите пароль:"
read -s NEW_PASSWORD_CONFIRM
echo

if [[ "$NEW_PASSWORD" != "$NEW_PASSWORD_CONFIRM" ]]; then
  echo "Ошибка: пароли не совпадают." >&2
  exit 1
fi

# 0. Сброс предупреждения systemd
sudo systemctl daemon-reload

# 1. Жёсткая остановка всех процессов MySQL (убирает «process already exists»)
sudo systemctl stop mysql 2>/dev/null || true
sudo pkill -9 mysqld || true
sudo pkill -9 mysqld_safe || true
sleep 2
sudo rm -f /var/run/mysqld/mysqld.sock /var/lib/mysql/*.pid

# 2. Каталог сокета — владелец mysql, рекурсивно
sudo mkdir -p /var/run/mysqld
sudo chown -R mysql:mysql /var/run/mysqld
sudo chmod -R 755 /var/run/mysqld

# 3. Запуск без проверки привилегий и без сети
sudo mysqld_safe --skip-grant-tables --skip-networking &
sleep 2

# 4. Ждём, пока сокет И процесс реально живы (не только сокет)
for i in {1..30}; do
  if [[ -S /var/run/mysqld/mysqld.sock ]] && pgrep -x mysqld >/dev/null; then
    break
  fi
  sleep 1
done

if [[ ! -S /var/run/mysqld/mysqld.sock ]] || ! pgrep -x mysqld >/dev/null; then
  echo "Ошибка: mysqld не поднялся. Последние строки лога:" >&2
  tail -20 /var/log/mysql/error.log >&2
  exit 1
fi

# 5. Сброс в safe-режиме: обнуляем пароль и переключаем плагин.
#    EXIT убран — heredoc сам закрывает сессию (1064 была из-за EXIT).
sudo mysql -u root <<SQL
FLUSH PRIVILEGES;
USE mysql;
UPDATE user SET authentication_string='' WHERE User='root';
UPDATE user SET plugin='mysql_native_password' WHERE User='root';
FLUSH PRIVILEGES;
SQL

# 6. Останавливаем safe-режим
sudo pkill mysqld || true
sudo pkill mysqld_safe || true
sleep 3

# 7. Штатный запуск
sudo systemctl start mysql

# 8. Ждём живой сервер
for i in {1..30}; do
  if [[ -S /var/run/mysqld/mysqld.sock ]] && pgrep -x mysqld >/dev/null; then
    break
  fi
  sleep 1
done

# 9. ЗАДАЁМ пароль на живом сервере — единственное, что реально его пишет.
#    (UPDATE в safe-режиме пароль не устанавливает, а обнуляет.)
sudo mysql -u root -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '${NEW_PASSWORD}';"

# 10. Проверяем вход С ПАРОЛЕМ, а не с пустым
if mysql -u root -p"${NEW_PASSWORD}" -e "SELECT 'Пароль изменён, вход работает';" 2>/dev/null; then
  echo "OK: пароль установлен, вход работает"
else
  echo "Ошибка: вход с новым паролем не прошёл" >&2
  exit 1
fi

unset NEW_PASSWORD NEW_PASSWORD_CONFIRM