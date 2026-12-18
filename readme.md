# Проект Wiki на фреймворке Flask(установка и запуск в Windows)

## Описание приложения

Этот проект будет интересен тем кому под рукой нужен удобный wiki(заметки).

# Установка и запуск в Windows

## Требования к программному обеспечению

* Python (для работы приложения)
* MySQL- сервер https://dev.mysql.com/downloads/installer/ (MySQL Community, для работы с базой данных MySQL)
* Git (для скачивания репозитория)
* ОС Windows 10

## Установка и запуск приложения

1. Открываем консоль Powershell в Windows
2. Вводим последовательно команды

```
git clone https://github.com/savinsyu/wiki-project.git
```

```
cd wiki-project/
```
3. В файле скрипта запуска миграции и файле скрипта подключения к базе данных modules/connect.py, modules/migration.py меняем пароль на свой от базы данных ('password')
4. Запускаем в консоли Powershell команду:

```
.\first_run.ps1
```

5. Приложение запущено в браузере и готово к работе

Для обычного запуска можно использовать скрипт:

```
.\start.ps1
```

# Установка и запуск в Ubuntu

## Требования к программному обеспечению

* Python (для работы приложения)
* Git (для скачивания репозитория)
* ОС Ubuntu

## Установка и запуск приложения

Открываем консоль и вводим последовательно команды выполняя описанные шаги:

```
sudo apt update
sudo apt install mysql-server
sudo apt install python3-venv python3-pip
```

```
git clone https://github.com/savinsyu/wiki-project.git
```

```
cd wiki-project/
```

Делаем файлы исполняемыми одной командой

```
chmod +x *.sh
```

Выполняем сброс пароля от root в mysql следующей командой:

```
./ubuntu_mysql_reset_pass.sh
```

В файле скрипта запуска миграции и файле скрипта подключения к базе данных modules/connect.py, modules/migration.py меняем пароль на свой от базы данных ('password')

Выполняем первичную установку и запуск приложения:

```
./ubuntu_first_install_app.sh
```

Приложение запущено в браузере и готово к работе

Для обычного запуска можно использовать скрипт:

```
./ubuntu_start_app
```

