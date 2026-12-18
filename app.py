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
limiter = Limiter(
    key_func=get_remote_address,
    default_limits=["200 per day", "50 per hour"],
    storage_uri="memory://"
)


def create_app():
    from dotenv import load_dotenv
    load_dotenv()  # <-- первым делом
    print('Файл .env загружен, SECRET_KEY:', repr(os.environ.get('SECRET_KEY')))
                                                  
    app = flask.Flask(__name__)
    env = os.environ.get('FLASK_ENV', 'production')
    print('SECRET_KEY из окружения:', repr(os.environ.get('SECRET_KEY')))  # проверка

    app.config.from_mapping(
        SECRET_KEY=os.environ.get('SECRET_KEY') or secrets.token_urlsafe(32),
        ENV=env,
        DEBUG=(env == 'development'),
        PORT=int(os.environ.get('PORT', 8000)),
    )

    app.config.update(
    SESSION_COOKIE_SECURE=False,
    REMEMBER_COOKIE_SECURE=False,
    SESSION_COOKIE_HTTPONLY=True,
    SESSION_COOKIE_SAMESITE='Lax',
    )

    talisman.init_app(app, content_security_policy=None, force_https=False)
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
    PORT = int(os.environ.get('PORT', 8000))
    is_debug = app.config['DEBUG'] or os.environ.get('FLASK_ENV') != 'production'
    print(f"Запуск сервера на 0.0.0.0:{PORT} (режим разработки: {is_debug})...")
    app.run(host='0.0.0.0', port=PORT, debug=is_debug)