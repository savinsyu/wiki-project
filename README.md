# 📝 Wiki Project

![Python](https://img.shields.io/badge/Python-3.8%2B-3776AB?logo=python&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-3.x-000000?logo=flask&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.x-4479A1?logo=mysql&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Ubuntu-0078D6)

A simple and handy self-hosted **wiki / note-taking app** built with **Flask** and **MySQL**.
Keep your notes organized and available from anywhere.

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
- [Scripts Overview](#scripts-overview)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)

### About

This project is for everyone who needs a convenient wiki (notes) at hand.
The app runs as a local or network-accessible web service: the first launch sets up a
virtual environment, installs dependencies, applies database migrations and starts the
server — all in one script.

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
├── first_install.sh        # First-time install & launch (Ubuntu)
├── start_app.sh            # Regular launch (Ubuntu)
├── mysql_reset_pass.sh     # MySQL root password reset (Ubuntu)
├── kill_python.sh          # Stop all Python processes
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
4. Run the first-time setup script:

```powershell
.\first_run.ps1
```

5. Done — the app opens in your browser and is ready to use.

For subsequent launches, use:

```powershell
.\start.ps1
```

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

3. Make the scripts executable:

```bash
chmod +x *.sh
```

4. Reset the MySQL root password:

```bash
./mysql_reset_pass.sh
```

5. Set your MySQL password in `modules/connect.py` and `modules/migration.py`
   (replace the `'password'` placeholder).

6. Run the first-time installation:

```bash
./first_install.sh
```

The script creates the virtual environment, installs dependencies, runs database
migrations and starts the app. When the server is up, it prints the local and
public links to the console.

For subsequent launches, use:

```bash
./start_app.sh
```

### Scripts Overview

| Script                 | Purpose                                                                 |
|------------------------|-------------------------------------------------------------------------|
| `first_install.sh`     | Creates `venv`, installs dependencies, runs migrations, starts the app |
| `start_app.sh`         | Starts the app in production mode on port **8000**                     |
| `mysql_reset_pass.sh`  | Safely resets the MySQL root password (asks for it twice)              |
| `kill_python.sh`       | Stops all running Python processes                                     |

> ⚠️ **Note:** `kill_python.sh` terminates **every** `python` process on the machine,
> not only this app. Use it with care if other Python services are running.

### Configuration

| Setting       | Where to change                     | Default      |
|---------------|-------------------------------------|--------------|
| DB password   | `modules/connect.py`, `modules/migration.py` | `'password'` |
| Port          | `PORT` env var / scripts            | `8000`       |
| Public IP     | `PUBLIC_IP` in `first_install.sh`   | your server  |

The app runs in production mode (`FLASK_ENV=production`) and listens on `0.0.0.0`,
so it is reachable from other devices on the network. Logs are written to `app.log`.

### Troubleshooting

- **`pip` missing in venv** — install system packages and recreate the environment:
  ```bash
  sudo apt update && sudo apt install python3-venv python3-pip
  rm -rf venv && python3 -m venv --clear venv
  ```
- **Port not listening after 30 seconds** — check the first lines of `app.log`.
- **MySQL socket errors** — the reset script handles stale `mysqld.sock` and PID
  files automatically; make sure you run it with `sudo`.

---

## 🇷🇺 Русский

### 📋 Оглавление

- [О проекте](#о-проекте)
- [Технологии](#технологии)
- [Структура проекта](#структура-проекта)
- [Требования](#требования)
- [Установка и запуск в Windows](#установка-и-запуск-в-windows)
- [Установка и запуск в Ubuntu](#установка-и-запуск-в-ubuntu)
- [Описание скриптов](#описание-скриптов)
- [Настройка](#настройка)
- [Решение проблем](#решение-проблем)

### О проекте

Проект будет интересен тем, кому под рукой нужен удобный wiki (заметки).
Приложение работает как локальный или сетевой веб-сервис: первый запуск сам создаёт
виртуальное окружение, ставит зависимости, применяет миграции базы данных и стартует
сервер — всё в одном скрипте.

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
├── first_install.sh        # Первичная установка и запуск (Ubuntu)
├── start_app.sh            # Обычный запуск (Ubuntu)
├── mysql_reset_pass.sh     # Сброс пароля root в MySQL (Ubuntu)
├── kill_python.sh          # Остановка всех Python-процессов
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
4. Запускаем скрипт первичной установки:

```powershell
.\first_run.ps1
```

5. Готово — приложение открылось в браузере и готово к работе.

Для обычного запуска используйте:

```powershell
.\start.ps1
```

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

3. Делаем скрипты исполняемыми:

```bash
chmod +x *.sh
```

4. Выполняем сброс пароля root в MySQL:

```bash
./mysql_reset_pass.sh
```

5. В файлах `modules/connect.py` и `modules/migration.py` меняем пароль
   на свой от базы данных (`'password'`).

6. Выполняем первичную установку:

```bash
./first_install.sh
```

Скрипт создаст виртуальное окружение, установит зависимости, запустит миграции
и стартует приложение. Когда сервер поднимется, в консоли появятся локальная
и публичная ссылки.

Для обычного запуска используйте:

```bash
./start_app.sh
```

### Описание скриптов

| Скрипт                 | Назначение                                                                 |
|------------------------|----------------------------------------------------------------------------|
| `first_install.sh`     | Создаёт `venv`, ставит зависимости, запускает миграции и стартует приложение |
| `start_app.sh`         | Запускает приложение в production-режиме на порту **8000**                 |
| `mysql_reset_pass.sh`  | Безопасно сбрасывает пароль root в MySQL (запрашивает его дважды)          |
| `kill_python.sh`       | Останавливает все запущенные Python-процессы                               |

> ⚠️ **Внимание:** `kill_python.sh` завершает **все** процессы `python` на машине,
> а не только это приложение. Будьте осторожны, если на сервере работают другие
> Python-сервисы.

### Настройка

| Параметр         | Где изменить                                  | По умолчанию |
|------------------|-----------------------------------------------|--------------|
| Пароль от БД     | `modules/connect.py`, `modules/migration.py`  | `'password'` |
| Порт             | переменная `PORT` / скрипты                   | `8000`       |
| Публичный IP     | `PUBLIC_IP` в `first_install.sh`              | ваш сервер   |

Приложение работает в production-режиме (`FLASK_ENV=production`) и слушает `0.0.0.0`,
поэтому доступно с других устройств в сети. Логи пишутся в `app.log`.

### Решение проблем

- **В venv нет `pip`** — установите системные пакеты и пересоздайте окружение:
  ```bash
  sudo apt update && sudo apt install python3-venv python3-pip
  rm -rf venv && python3 -m venv --clear venv
  ```
- **Порт не слушается через 30 секунд** — посмотрите первые строки файла `app.log`.
- **Ошибки сокета MySQL** — скрипт сброса сам удаляет устаревшие `mysqld.sock`
  и PID-файлы; убедитесь, что запускаете его через `sudo`.

---

Made with ❤️ and Flask
