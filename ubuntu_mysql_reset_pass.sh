#!/usr/bin/env bash
set -euo pipefail

# Запрашиваем новый пароль скрытым вводом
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

# 0. Сбрасываем предупреждение systemd об изменившихся unit-файлах
sudo systemctl daemon-reload

# 1. Останавливаем MySQL
sudo systemctl stop mysql 2>/dev/null || true

# 2. Создаём каталог для сокета (при ручном запуске systemd его не создаёт)
sudo mkdir -p /var/run/mysqld
sudo chown mysql:mysql /var/run/mysqld
sudo chmod 755 /var/run/mysqld

# 3. Запускаем сервер без проверки привилегий и без сети
sudo mysqld_safe --skip-grant-tables --skip-networking &
sleep 2

# 4. Ждём, пока сокет реально появится (вместо фиксированной паузы)
for i in {1..30}; do
  if [[ -S /var/run/mysqld/mysqld.sock ]]; then
    break
  fi
  sleep 1
done

if [[ ! -S /var/run/mysqld/mysqld.sock ]]; then
  echo "Ошибка: сервер не поднялся. Смотрите /var/log/mysql/error.log" >&2
  exit 1
fi

# 5. Смена пароля (MySQL 8.0+)
sudo mysql -u root <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${NEW_PASSWORD}';
FLUSH PRIVILEGES;
EXIT;
SQL

# 6. Останавливаем сервер в небезопасном режиме
sudo pkill mysqld || true
sleep 3

# 7. Запускаем MySQL штатно (systemd сам пересоздаст /var/run/mysqld)
sudo systemctl start mysql

# 8. Проверяем вход с новым паролем — пароль вводится интерактивно
mysql -u root -p -e "SELECT 'Пароль изменён, вход работает';"

# 9. Очищаем переменные с паролем
unset NEW_PASSWORD NEW_PASSWORD_CONFIRM
