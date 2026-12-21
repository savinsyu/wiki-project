import os
import pymysql

# Параметры подключения к MySQL — берутся из окружения (docker run --env-file .env)
DB_CONFIG = {
    'host': os.environ.get('DB_HOST', 'host.docker.internal'),
    'port': int(os.environ.get('DB_PORT', 3306)),
    'user': os.environ.get('DB_USER', 'root'),
    'password': os.environ.get('DB_PASSWORD', ''),
    'database': os.environ.get('DB_NAME', 'wiki-project'),
    'charset': 'utf8mb4',
    'cursorclass': pymysql.cursors.DictCursor,
    'connect_timeout': 30,
}


def get_db_connection():
    """
    Создает и возвращает подключение к базе данных MySQL.
    При ошибке выводит сообщение и пробрасывает исключение выше.
    """
    try:
        conn = pymysql.connect(**DB_CONFIG)
        return conn
    except pymysql.MySQLError as e:
        print(f"Критическая ошибка подключения к БД: {e}")
        raise


def close_db_connection(conn):
    """
    Корректно закрывает подключение к базе данных.
    """
    if conn:
        conn.close()
