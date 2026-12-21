import os
import secrets
import sys
import flask
from flask_talisman import Talisman
from flask_limiter import Limiter
from flask_limiter.util import get_remote_address
from flask import session

from modules.index import index_bp
from modules.search import search_bp
from modules.posts import posts_bp
from modules.categories import categories_bp
from modules.auth import auth_bp, login_manager


sys.stdout.reconfigure(line_buffering=True)

talisman = Talisman()
# FIX: storage_uri из окружения, чтобы при workers > 1 не терять счётчики.
# Для production задайте RATELIMIT_STORAGE_URI=redis://redis:6379
limiter = Limiter(
    key_func=get_remote_address,
    default_limits=["200 per day", "50 per hour"],
    storage_uri=os.environ.get('RATELIMIT_STORAGE_URI', 'memory://'),
)


def create_app():
    env = os.environ.get('FLASK_ENV', 'production')
    is_dev = env == 'development'

    # FIX: .env загружаем только в development, в production — только env.
    if is_dev:
        from dotenv import load_dotenv
        load_dotenv()

    # FIX: SECRET_KEY обязателен в production, без fallback на случайный ключ.
    # Раньше при отсутствии env ключ генерировался заново в каждом worker
    # и при каждом рестарте — сессии инвалидировались.
    secret_key = os.environ.get('SECRET_KEY')
    if not secret_key:
        if is_dev:
            secret_key = secrets.token_urlsafe(32)
        else:
            raise RuntimeError('SECRET_KEY must be set in production')

    app = flask.Flask(__name__)
    app.config.from_mapping(
        SECRET_KEY=secret_key,
        ENV=env,
        DEBUG=is_dev,
        PORT=int(os.environ.get('PORT', 8000)),
    )

    # FIX: Secure-флаги cookie и force_https включаются в production.
    app.config.update(
        SESSION_COOKIE_SECURE=True,
        REMEMBER_COOKIE_SECURE=True,
        SESSION_COOKIE_HTTPONLY=True,
        SESSION_COOKIE_SAMESITE='Lax',
    )

    # FIX: ProxyFix — чтобы за Nginx/прокси Flask видел реальный IP клиента
    # и корректный протокол (https). x_for=1 — доверяем одному уровню прокси.
    from werkzeug.middleware.proxy_fix import ProxyFix
    app.wsgi_app = ProxyFix(app.wsgi_app, x_for=1, x_proto=1)

    talisman.init_app(app, content_security_policy=None, force_https=True)
    limiter.init_app(app)

    login_manager.init_app(app)

    app.register_blueprint(index_bp)
    app.register_blueprint(search_bp)
    app.register_blueprint(posts_bp, url_prefix='/posts')
    app.register_blueprint(categories_bp)
    app.register_blueprint(auth_bp)

    @app.errorhandler(404)
    def page_not_found(e):
        return flask.render_template('404.html'), 404

    @app.errorhandler(403)
    def forbidden(e):
        return flask.render_template('403.html'), 403

    return app


app = create_app()


if __name__ == "__main__":
    # Только для локальной разработки. В Docker запускается Gunicorn: app:app
    PORT = int(os.environ.get('PORT', 8000))
    is_debug = app.config['DEBUG']
    print(f"Запуск сервера на 0.0.0.0:{PORT} (режим разработки: {is_debug})...")
    app.run(host='0.0.0.0', port=PORT, debug=is_debug)