from flask import Blueprint, render_template, request, redirect, url_for, flash, abort
from flask_login import LoginManager, UserMixin, login_user, logout_user, login_required, current_user
from werkzeug.security import generate_password_hash, check_password_hash
from functools import wraps
from pymysql.cursors import DictCursor
from modules import connect

auth_bp = Blueprint('auth', __name__)

login_manager = LoginManager()
login_manager.login_view = 'auth.login'
login_manager.login_message = 'Войдите, чтобы получить доступ.'

class User(UserMixin):
    def __init__(self, id_user, username, role):
        self.id = str(id_user)
        self.username = username
        self.role = role

@login_manager.user_loader
def load_user(user_id):
    conn = connect.get_db_connection()
    cursor = conn.cursor(DictCursor)
    cursor.execute("SELECT id_user, username, role FROM users WHERE id_user = %s", (user_id,))
    row = cursor.fetchone()
    cursor.close()
    conn.close()
    if row:
        return User(row['id_user'], row['username'], row['role'])
    return None
    
def role_required(*roles):
    def decorator(f):
        @wraps(f)
        def wrapper(*args, **kwargs):
            if not current_user.is_authenticated:
                return login_manager.unauthorized()
            if current_user.role not in roles:
                abort(403)
            return f(*args, **kwargs)
        return wrapper
    return decorator

@auth_bp.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        username = request.form['username'].strip()
        password = request.form['password']
        conn = connect.get_db_connection()
        cursor = conn.cursor(DictCursor)
        cursor.execute("SELECT id_user, username, password_hash, role FROM users WHERE username = %s", (username,))
        row = cursor.fetchone()
        print('LOGIN ROLE:', repr(row['role']))
        cursor.close()
        conn.close()
        if row and check_password_hash(row['password_hash'], password):
            login_user(User(row['id_user'], row['username'], row['role']))
            flash('Вы вошли в систему.', category='success')
            return redirect(request.args.get('next') or url_for('index.home'))
        flash('Неверный логин или пароль.', category='danger')
    return render_template('auth/login.html')

@auth_bp.route('/logout')
@login_required
def logout():
    logout_user()
    flash('Вы вышли из системы.', category='success')
    return redirect(url_for('index.home'))
