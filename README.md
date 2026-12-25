# 📝 Wiki Project

![Python](https://img.shields.io/badge/Python-3.8%2B-3776AB?logo=python&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-3.x-000000?logo=flask&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.x-4479A1?logo=mysql&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Ubuntu-0078D6)

A simple and handy self-hosted **wiki / note-taking app** built with **Flask** and **MySQL**.
Keep your notes organized and available from anywhere.

## Архитектура
## Architecture

```mermaid
graph TD
    Client["Клиент / Браузер"] -->|HTTP| Nginx["Nginx (в Docker)"]
    Nginx -->|"HTTP proxy_pass"| FlaskApp["Flask-приложение<br/>(в Docker-контейнере)"]
    FlaskApp -->|SQL| MySQLDB[("MySQL<br/>на хосте Ubuntu")]

    subgraph Docker["Docker-окружение"]
        direction TB
        Nginx
        FlaskApp
    end

    subgraph Host["Хост Ubuntu"]
        direction TB
        MySQLDB
        Cron["cron<br/>(ночной бэкап)"]
        Archive[("Каталог бэкапов<br/>/opt/backups")]
    end

    Cron -->|"mysqldump"| MySQLDB
    Cron -->|"архив *.sql.gz"| Archive
    Archive -->|"загрузка rclone (WebDAV)"| MailCloud[("Облако Mail.ru")]
```

> 🌐 [English](#-english) · [Русский](#-русский)

---

## 🇬🇧 English

### 📋 Table of Contents

- [About](#about)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Requirements](#requirements)
- [Installation on Windows](#installation-on-windows)
- [Installation on Ubuntu](#installation-on-ubuntu)
- [Running with Docker](#running-with-docker)
- [Resetting the MySQL root password](#resetting-the-mysql-root-password)
- [Useful commands](#useful-commands)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)
- [DevOps practices](#devops-practices)

### About

This project is for everyone who needs a convenient wiki (notes) at hand.
The app runs as a local or network-accessible web service.

The repository **does not contain ready-made launch scripts** — all setup and
launch steps are described below as plain commands. Run them one by one and
the app will be up and running.

### Tech Stack

| Component  | Purpose                  |
|------------|--------------------------|
| Python 3   | Application runtime      |
| Flask      | Web framework            |
| MySQL      | Database                 |
| venv       | Isolated environment     |

### Project Structure

```
wiki-project/
├── app.py                  # Application entry point
├── requirements.txt        # Python dependencies
├── modules/
│   ├── connect.py          # Database connection settings
│   └── migration.py        # Database migration script
└── app.log                 # Application log (created at runtime)
```

### Requirements

- Python 3 (check: `python3 --version`)
- MySQL server (on Windows: [MySQL Community Installer](https://dev.mysql.com/downloads/installer/))
- Git (to clone the repository)
- Windows 10 or Ubuntu

### Installation on Windows

1. Open **PowerShell**.
2. Clone the repository and enter the project folder:

```bash
git clone https://github.com/savinsyu/wiki-project.git
cd wiki-project/
```

3. Set your MySQL password in `modules/connect.py` and `modules/migration.py`
   (replace the `'password'` placeholder).
4. Create the virtual environment and install dependencies:

```powershell
python -m venv venv
.\venv\Scripts\python -m pip install --upgrade pip
.\venv\Scripts\pip install -r requirements.txt
```

5. Apply database migrations:

```powershell
.\venv\Scripts\python modules\migration.py
```

6. Start the app in production mode:

```powershell
$env:PORT = 8000
$env:FLASK_ENV = "production"
.\venv\Scripts\python app.py
```

7. Done — the app is available at `http://127.0.0.1:8000/`.

### Installation on Ubuntu

1. Install the required packages:

```bash
sudo apt update
sudo apt install mysql-server python3-venv python3-pip
```

2. Clone the repository and enter the project folder:

```bash
git clone https://github.com/savinsyu/wiki-project.git
cd wiki-project/
```

3. Create the virtual environment and install dependencies:

```bash
python3 -m venv venv
./venv/bin/python -m pip install --upgrade pip
./venv/bin/pip install -r requirements.txt
```

4. Apply database migrations:

```bash
./venv/bin/python modules/migration.py
```

5. Set your MySQL password in `modules/connect.py` and `modules/migration.py`
   (replace the `'password'` placeholder).

6. Start the app (production mode, port 8000):

```bash
export PYTHONIOENCODING=utf-8
export PYTHONUNBUFFERED=1
export PORT=8000
export FLASK_ENV=production
./venv/bin/python -u app.py > app.log 2>&1 &
```

7. Make sure the port is listening and the process is alive:

```bash
ss -tln | grep 8000
tail -20 app.log
```

8. Done — the app is available at `http://127.0.0.1:8000/`
   (from other devices: `http://<your-server-ip>:8000/`).

### Running with Docker

Instead of `venv`, the app can run in a Docker container. MySQL stays on the
host, and the container connects to it via `host.docker.internal`.

1. Create a `Dockerfile` in the project root:

```dockerfile
FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000

ENV PYTHONUNBUFFERED=1 \
    PYTHONIOENCODING=utf-8 \
    PORT=8000 \
    FLASK_ENV=production

CMD ["python", "-u", "app.py"]
```

2. Add a `.dockerignore` so that `venv`, logs and Git service files
   do not get into the image:

```
venv/
app.log
__pycache__/
.git/
.gitignore
```

3. Build the image:

```bash
sudo docker build -t wiki-app .
```

4. Run the container (MySQL stays on the host, the app reaches it
   through `host.docker.internal`):

```bash
sudo docker run -d \
    --name wiki-app \
    --restart unless-stopped \
    -p 127.0.0.1:8000:8000 \
    --add-host host.docker.internal:host-gateway \
    -e FLASK_ENV=production \
    -e SECRET_KEY="SECRET_KEY" \
    -e DB_HOST=host.docker.internal \
    -e DB_USER=wiki_user \
    -e DB_PASSWORD="DB_PASSWORD" \
    -e DB_NAME=wiki-project \
    wiki-app
```

5. Make sure the container is running and the app responds:

```bash
sudo docker ps
sudo docker logs -f wiki-app
```

Then open `http://127.0.0.1:8000/`.

6. Apply database migrations (once, on the first run):

```bash
sudo docker exec -it wiki-app python modules/migration.py
```

### Managing the container

```bash
sudo docker stop wiki-app       # stop
sudo docker start wiki-app      # start again
sudo docker restart wiki-app    # restart
sudo docker logs -f wiki-app    # follow logs
sudo docker rm -f wiki-app      # remove the container
```

### Notes

- The container takes the database settings from environment variables
  (`DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`), so `modules/connect.py`
  should read them via `os.environ.get(...)` instead of hardcoding.
  Replace `SECRET_KEY` and `DB_PASSWORD` with real values.
- MySQL must accept connections from the Docker network: in
  `/etc/mysql/mysql.conf.d/mysqld.cnf` set `bind-address = 0.0.0.0` and grant
  access to `wiki_user` from the Docker subnet, for example:

```sql
CREATE USER 'wiki_user'@'%' IDENTIFIED BY 'DB_PASSWORD';
GRANT ALL PRIVILEGES ON `wiki-project`.* TO 'wiki_user'@'%';
FLUSH PRIVILEGES;
```

- It is safer not to keep real secrets in the command line — pass them
  via an env file instead:

```bash
sudo docker run -d --name wiki-app --restart unless-stopped \
    -p 127.0.0.1:8000:8000 \
    --add-host host.docker.internal:host-gateway \
    --env-file .env \
    wiki-app
```

with `.env`:

```
FLASK_ENV=production
SECRET_KEY=<your-secret-key>
DB_HOST=host.docker.internal
DB_USER=wiki_user
DB_PASSWORD=<your-db-password>
DB_NAME=wiki-project
```

### Resetting the MySQL root password

If you forgot or broke the MySQL root password, reset it step by step
(replace `NEW_PASSWORD` with your own value):

1. Stop MySQL and clean up stale socket and PID files:

```bash
sudo systemctl stop mysql
sudo pkill -9 mysqld; sudo pkill -9 mysqld_safe
sleep 2
sudo rm -f /var/run/mysqld/mysqld.sock /var/lib/mysql/*.pid
```

2. Recreate the socket directory with correct ownership:

```bash
sudo mkdir -p /var/run/mysqld
sudo chown -R mysql:mysql /var/run/mysqld
sudo chmod -R 755 /var/run/mysqld
```

3. Start MySQL in safe mode (no privileges check, no networking):

```bash
sudo mysqld_safe --skip-grant-tables --skip-networking &
sleep 2
```

Wait until the socket and the process are alive:

```bash
ls /var/run/mysqld/mysqld.sock && pgrep -x mysqld
```

4. Open the MySQL console and reset the password to empty:

```bash
sudo mysql -u root
```

```sql
FLUSH PRIVILEGES;
USE mysql;
UPDATE user SET authentication_string='' WHERE User='root';
UPDATE user SET plugin='mysql_native_password' WHERE User='root';
FLUSH PRIVILEGES;
```

Exit with `quit;`.

5. Stop the safe-mode server and start it normally:

```bash
sudo pkill mysqld; sudo pkill mysqld_safe
sleep 3
sudo systemctl start mysql
```

Wait until the server is up:

```bash
ls /var/run/mysqld/mysqld.sock && pgrep -x mysqld
```

6. Now set the real password on the running server:

```bash
sudo mysql -u root -e "ALTER USER 'root'@'localhost' IDENTIFIED BY 'NEW_PASSWORD';"
```

7. Check that the login works:

```bash
mysql -u root -p"NEW_PASSWORD" -e "SELECT 'Пароль изменён, вход работает';"
```

### Useful commands

Start the app again after reboot or stop (production mode, port 8000):

```bash
export SECRET_KEY='<your-secret-key>'
export PORT=8000
export FLASK_ENV=production
./venv/bin/python app.py
```

Stop the app — terminate all running Python processes:

```bash
pgrep -f python     # see what is running
pkill -f python     # stop everything
```

> ⚠️ **Note:** `pkill -f python` terminates **every** `python` process on the
> machine, not only this app. Use it with care if other Python services are
> running. To stop only this app, kill its PID:
> `pkill -f 'venv/bin/python.*app.py'`

### Configuration

| Setting       | Where to change                                | Default      |
|---------------|------------------------------------------------|--------------|
| DB password   | `modules/connect.py`, `modules/migration.py`   | `'password'` |
| Port          | `PORT` environment variable                    | `8000`       |
| SECRET_KEY    | `SECRET_KEY` environment variable              | set your own |
| Public IP     | shown in the console on first run              | your server  |

The app runs in production mode (`FLASK_ENV=production`) and listens on `0.0.0.0`,
so it is reachable from other devices on the network. Logs are written to `app.log`.

### Troubleshooting

- **`pip` missing in venv** — install system packages and recreate the environment:
  ```bash
  sudo apt update && sudo apt install python3-venv python3-pip
  rm -rf venv && python3 -m venv --clear venv
  ```
- **Port not listening** — check the first lines of `app.log`:
  ```bash
  tail -20 app.log
  ```
- **MySQL socket errors** — during a password reset, remove stale `mysqld.sock`
  and PID files first (see step 1 of the reset procedure) and run the commands
  with `sudo`.
- **Port is busy (`Address already in use`)** — find and stop the old process:
  ```bash
  ss -tlnp | grep 8000
  pkill -f 'venv/bin/python.*app.py'
  ```


### DevOps practices

- Automated MySQL backup: bash script with dump integrity checks (`gzip -t`, `CREATE TABLE` presence)
- Backup rotation by age (7 days) with storage in a remote location
- Watchdog script: monitors backup freshness (last 24 hours)
- Logging: `/var/log/db-backup.log`, `/var/log/backup-watchdog.log`
- Docker, Nginx as a reverse proxy
- Auto-install scripts: `first_install.sh`, `start_app.sh` (Ubuntu), `start.ps1` (Windows)

---

## 🇷🇺 Русский

### 📋 Оглавление

- [О проекте](#о-проекте)
- [Технологии](#технологии)
- [Структура проекта](#структура-проекта)
- [Требования](#требования)
- [Установка и запуск в Windows](#установка-и-запуск-в-windows)
- [Установка и запуск в Ubuntu](#установка-и-запуск-в-ubuntu)
- [Запуск в Docker](#запуск-в-docker)
- [Сброс пароля root в MySQL](#сброс-пароля-root-в-mysql)
- [Полезные команды](#полезные-команды)
- [Настройка](#настройка)
- [Решение проблем](#решение-проблем)
- [DevOps-составляющая](#devops-составляющая)

### О проекте

Проект будет интересен тем, кому под рукой нужен удобный wiki (заметки).
Приложение работает как локальный или сетевой веб-сервис.

В репозитории **нет готовых скриптов запуска** — все шаги установки и запуска
описаны ниже обычными командами. Выполняйте их по порядку, и приложение
поднимется.

### Технологии

| Компонент | Назначение            |
|-----------|-----------------------|
| Python 3  | Среда исполнения      |
| Flask     | Веб-фреймворк         |
| MySQL     | База данных           |
| venv      | Изолированное окружение |

### Структура проекта

```
wiki-project/
├── app.py                  # Точка входа приложения
├── requirements.txt        # Python-зависимости
├── modules/
│   ├── connect.py          # Настройки подключения к БД
│   └── migration.py        # Скрипт миграции базы данных
└── app.log                 # Лог приложения (создаётся при запуске)
```

### Требования

- Python 3 (проверка: `python3 --version`)
- MySQL-сервер (в Windows: [MySQL Community, installer](https://dev.mysql.com/downloads/installer/))
- Git (для скачивания репозитория)
- ОС Windows 10 или Ubuntu

### Установка и запуск в Windows

1. Открываем консоль **PowerShell**.
2. Клонируем репозиторий и переходим в папку проекта:

```bash
git clone https://github.com/savinsyu/wiki-project.git
cd wiki-project/
```

3. В файлах `modules/connect.py` и `modules/migration.py` меняем пароль
   на свой от базы данных (`'password'`).
4. Создаём виртуальное окружение и ставим зависимости:

```powershell
python -m venv venv
.\venv\Scripts\python -m pip install --upgrade pip
.\venv\Scripts\pip install -r requirements.txt
```

5. Запускаем миграции базы данных:

```powershell
.\venv\Scripts\python modules\migration.py
```

6. Запускаем приложение в production-режиме:

```powershell
$env:PORT = 8000
$env:FLASK_ENV = "production"
.\venv\Scripts\python app.py
```

7. Готово — приложение доступно по адресу `http://127.0.0.1:8000/`.

### Установка и запуск в Ubuntu

1. Устанавливаем нужные пакеты:

```bash
sudo apt update
sudo apt install mysql-server python3-venv python3-pip
```

2. Клонируем репозиторий и переходим в папку проекта:

```bash
git clone https://github.com/savinsyu/wiki-project.git
cd wiki-project/
```

3. Создаём виртуальное окружение и ставим зависимости:

```bash
python3 -m venv venv
./venv/bin/python -m pip install --upgrade pip
./venv/bin/pip install -r requirements.txt
```

4. Запускаем миграции базы данных:

```bash
./venv/bin/python modules/migration.py
```

5. В файлах `modules/connect.py` и `modules/migration.py` меняем пароль
   на свой от базы данных (`'password'`).

6. Запускаем приложение (production-режим, порт 8000):

```bash
export PYTHONIOENCODING=utf-8
export PYTHONUNBUFFERED=1
export PORT=8000
export FLASK_ENV=production
./venv/bin/python -u app.py > app.log 2>&1 &
```

7. Убеждаемся, что порт слушается и процесс жив:

```bash
ss -tln | grep 8000
tail -20 app.log
```

8. Готово — приложение доступно по адресу `http://127.0.0.1:8000/`
   (с других устройств: `http://<ip-вашего-сервера>:8000/`).

### Запуск в Docker

Вместо `venv` приложение можно поднять в Docker-контейнере. MySQL остаётся на
хосте, а контейнер подключается к нему через `host.docker.internal`.

1. Создайте в корне проекта `Dockerfile`:

```dockerfile
FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000

ENV PYTHONUNBUFFERED=1 \
    PYTHONIOENCODING=utf-8 \
    PORT=8000 \
    FLASK_ENV=production

CMD ["python", "-u", "app.py"]
```

2. Добавьте `.dockerignore`, чтобы в образ не попали `venv`, логи и служебные
   файлы Git:

```
venv/
app.log
__pycache__/
.git/
.gitignore
```

3. Соберите образ:

```bash
sudo docker build -t wiki-app .
```

4. Запустите контейнер (MySQL остаётся на хосте, приложение подключается
   к нему через `host.docker.internal`):

```bash
sudo docker run -d \
    --name wiki-app \
    --restart unless-stopped \
    -p 127.0.0.1:8000:8000 \
    --add-host host.docker.internal:host-gateway \
    -e FLASK_ENV=production \
    -e SECRET_KEY="SECRET_KEY" \
    -e DB_HOST=host.docker.internal \
    -e DB_USER=wiki_user \
    -e DB_PASSWORD="DB_PASSWORD" \
    -e DB_NAME=wiki-project \
    wiki-app
```

5. Убедитесь, что контейнер работает и приложение отвечает:

```bash
sudo docker ps
sudo docker logs -f wiki-app
```

После этого откройте `http://127.0.0.1:8000/`.

6. Примените миграции базы данных (один раз, при первом запуске):

```bash
sudo docker exec -it wiki-app python modules/migration.py
```

### Управление контейнером

```bash
sudo docker stop wiki-app       # остановить
sudo docker start wiki-app      # запустить снова
sudo docker restart wiki-app    # перезапустить
sudo docker logs -f wiki-app    # следить за логами
sudo docker rm -f wiki-app      # удалить контейнер
```

### Нюансы

- Настройки базы данных контейнер берёт из переменных окружения
  (`DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`), поэтому `modules/connect.py`
  должен читать их через `os.environ.get(...)`, а не хранить жёстко.
  Замените `SECRET_KEY` и `DB_PASSWORD` на реальные значения.
- MySQL должен принимать подключения из Docker-сети: в
  `/etc/mysql/mysql.conf.d/mysqld.cnf` укажите `bind-address = 0.0.0.0`
  и дайте пользователю `wiki_user` доступ с Docker-подсети, например:

```sql
CREATE USER 'wiki_user'@'%' IDENTIFIED BY 'DB_PASSWORD';
GRANT ALL PRIVILEGES ON `wiki-project`.* TO 'wiki_user'@'%';
FLUSH PRIVILEGES;
```

- Реальные секреты лучше не держать в командной строке — удобнее и безопаснее
  передавать их через env-файл:

```bash
sudo docker run -d --name wiki-app --restart unless-stopped \
    -p 127.0.0.1:8000:8000 \
    --add-host host.docker.internal:host-gateway \
    --env-file .env \
    wiki-app
```

содержимое `.env`:

```
FLASK_ENV=production
SECRET_KEY=<ваш-секретный-ключ>
DB_HOST=host.docker.internal
DB_USER=wiki_user
DB_PASSWORD=<пароль-от-бд>
DB_NAME=wiki-project
```

### Сброс пароля root в MySQL

Если пароль root от MySQL забыт или сломан, сбросьте его по шагам
(подставьте вместо `NEW_PASSWORD` свой пароль):

1. Останавливаем MySQL и убираем устаревшие сокет и PID-файлы:

```bash
sudo systemctl stop mysql
sudo pkill -9 mysqld; sudo pkill -9 mysqld_safe
sleep 2
sudo rm -f /var/run/mysqld/mysqld.sock /var/lib/mysql/*.pid
```

2. Пересоздаём каталог сокета с правильными правами:

```bash
sudo mkdir -p /var/run/mysqld
sudo chown -R mysql:mysql /var/run/mysqld
sudo chmod -R 755 /var/run/mysqld
```

3. Запускаем MySQL в safe-режиме (без проверки привилегий и без сети):

```bash
sudo mysqld_safe --skip-grant-tables --skip-networking &
sleep 2
```

Ждём, пока сокет и процесс реально живы:

```bash
ls /var/run/mysqld/mysqld.sock && pgrep -x mysqld
```

4. Открываем консоль MySQL и обнуляем пароль:

```bash
sudo mysql -u root
```

```sql
FLUSH PRIVILEGES;
USE mysql;
UPDATE user SET authentication_string='' WHERE User='root';
UPDATE user SET plugin='mysql_native_password' WHERE User='root';
FLUSH PRIVILEGES;
```

Выходим командой `quit;`.

5. Останавливаем safe-режим и запускаем сервер штатно:

```bash
sudo pkill mysqld; sudo pkill mysqld_safe
sleep 3
sudo systemctl start mysql
```

Ждём, пока сервер поднимется:

```bash
ls /var/run/mysqld/mysqld.sock && pgrep -x mysqld
```

6. Теперь задаём реальный пароль на живом сервере:

```bash
sudo mysql -u root -e "ALTER USER 'root'@'localhost' IDENTIFIED BY 'NEW_PASSWORD';"
```

7. Проверяем, что вход работает:

```bash
mysql -u root -p"NEW_PASSWORD" -e "SELECT 'Пароль изменён, вход работает';"
```

### Полезные команды

Повторный запуск приложения после перезагрузки или остановки
(production-режим, порт 8000):

```bash
export SECRET_KEY='<ваш-секретный-ключ>'
export PORT=8000
export FLASK_ENV=production
./venv/bin/python app.py
```

Остановка приложения — завершение всех Python-процессов:

```bash
pgrep -f python     # посмотреть, что запущено
pkill -f python     # остановить всё
```

> ⚠️ **Внимание:** `pkill -f python` завершает **все** процессы `python` на
> машине, а не только это приложение. Будьте осторожны, если на сервере
> работают другие Python-сервисы. Чтобы остановить только это приложение:
> `pkill -f 'venv/bin/python.*app.py'`

### Настройка

| Параметр         | Где изменить                                  | По умолчанию |
|------------------|-----------------------------------------------|--------------|
| Пароль от БД     | `modules/connect.py`, `modules/migration.py`  | `'password'` |
| Порт             | переменная окружения `PORT`                   | `8000`       |
| SECRET_KEY       | переменная окружения `SECRET_KEY`             | задайте свой |
| Публичный IP     | выводится в консоли при первом запуске        | ваш сервер   |

Приложение работает в production-режиме (`FLASK_ENV=production`) и слушает `0.0.0.0`,
поэтому доступно с других устройств в сети. Логи пишутся в `app.log`.

### Решение проблем

- **В venv нет `pip`** — установите системные пакеты и пересоздайте окружение:
  ```bash
  sudo apt update && sudo apt install python3-venv python3-pip
  rm -rf venv && python3 -m venv --clear venv
  ```
- **Порт не слушается** — посмотрите первые строки файла `app.log`:
  ```bash
  tail -20 app.log
  ```
- **Ошибки сокета MySQL** — при сбросе пароля сначала удалите устаревшие
  `mysqld.sock` и PID-файлы (шаг 1 процедуры сброса), а команды выполняйте
  через `sudo`.
- **Порт занят (`Address already in use`)** — найдите и остановите старый процесс:
  ```bash
  ss -tlnp | grep 8000
  pkill -f 'venv/bin/python.*app.py'
  ```


### DevOps-составляющая

- Бэкап MySQL: bash-скрипт с проверкой целостности дампа (`gzip -t`, проверка `CREATE TABLE`)
- Ротация бэкапов по возрасту (7 дней) и хранение в удалённом хранилище
- Watchdog-скрипт: контроль свежести бэкапов (последние 24 часа)
- Логирование: `/var/log/db-backup.log`, `/var/log/backup-watchdog.log`
- Docker, Nginx как обратный прокси
- Скрипты автоустановки: `first_install.sh`, `start_app.sh` (Ubuntu), `start.ps1` (Windows)

---

Made with ❤️ and Flask
