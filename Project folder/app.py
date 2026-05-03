from flask import Flask, request, jsonify, session, send_file
from flask_cors import CORS
import mysql.connector

app = Flask(__name__)
app.secret_key = "secret"
CORS(app, supports_credentials=True)

# ================= DATABASE =================
db = mysql.connector.connect(
    host="localhost",
    user="root",
    password="kirthi123",
    database="online_course_system"
)
cursor = db.cursor(dictionary=True)

# ================= HELPERS =================
def require_login():
    return 'user' in session

def require_role(role):
    return session.get('user', {}).get('role') == role

# ================= STATIC =================
@app.route('/')
def home():
    return send_file('index.html')

@app.route('/style.css')
def style():
    return send_file('style.css')

# ================= AUTH =================
@app.route('/register', methods=['POST'])
def register():
    data = request.json
    name = data.get('name','').strip()
    email = data.get('email','').strip().lower()
    password = data.get('password','')
    role = data.get('role','Student')

    if role not in ["Student", "Instructor", "Admin"]:
        role = "Student"

    try:
        cursor.execute("""
            INSERT INTO users(name,email,password,role)
            VALUES(%s,%s,%s,%s)
        """, (name, email, password, role))
        db.commit()
        return jsonify({"msg": "Registered successfully"}), 200

    except mysql.connector.IntegrityError:
        return jsonify({"error": "Email already exists"}), 400

@app.route('/login', methods=['POST'])
def login():
    data = request.json
    email = data.get('email','').strip().lower()
    password = data.get('password','')

    cursor.execute("""
        SELECT id, name, email, role
        FROM users
        WHERE email=%s AND password=%s
    """, (email, password))

    user = cursor.fetchone()

    if not user:
        return jsonify({"error": "Invalid credentials"}), 401

    session['user'] = user
    return jsonify(user), 200

@app.route('/logout')
def logout():
    session.clear()
    return jsonify({"msg": "Logged out"})

# ================= COURSES =================
@app.route('/courses')
def courses():
    cursor.execute("SELECT * FROM courses")
    return jsonify(cursor.fetchall())

# ================= ENROLL =================
@app.route('/enroll/<course_id>', methods=['POST'])
def enroll(course_id):
    if not require_login():
        return jsonify({"error": "Login required"}), 401

    user_id = session['user']['id']

    cursor.execute("SELECT * FROM enrollments WHERE user_id=%s AND course_id=%s",
                   (user_id, course_id))

    if cursor.fetchone():
        return jsonify({"msg": "Already enrolled"})

    cursor.execute("INSERT INTO enrollments(user_id, course_id) VALUES(%s,%s)",
                   (user_id, course_id))

    cursor.execute("""
        INSERT IGNORE INTO progress(user_id, course_id)
        VALUES(%s,%s)
    """, (user_id, course_id))

    db.commit()
    return jsonify({"msg": "Enrolled successfully"})

# ================= MODULES =================
@app.route('/modules/<course_id>')
def modules(course_id):
    if not require_login():
        return jsonify([])

    user_id = session['user']['id']

    cursor.execute("""
        SELECT m.*, COALESCE(v.progress,0) as progress
        FROM modules m
        LEFT JOIN video_progress v
        ON m.id = v.module_id AND v.user_id=%s
        WHERE m.course_id=%s
    """, (user_id, course_id))

    return jsonify(cursor.fetchall())

# ================= QUIZ =================
@app.route('/quiz/<module_id>')
def quiz(module_id):
    cursor.execute("SELECT * FROM module_quiz WHERE module_id=%s", (module_id,))
    return jsonify(cursor.fetchall())

@app.route('/submit_quiz', methods=['POST'])
def submit_quiz():
    if not require_login():
        return jsonify({"error": "Login required"}), 401

    data = request.json
    answers = data.get("answers", {})
    module_id = data.get("module_id")
    course_id = data.get("course_id")

    cursor.execute("SELECT * FROM module_quiz WHERE module_id=%s", (module_id,))
    questions = cursor.fetchall()

    score = 0
    for q in questions:
        if str(q['id']) in answers and int(answers[str(q['id'])]) == q['answer']:
            score += 1

    if course_id:
        cursor.execute("""
            INSERT INTO scores(user_id, course_id, score)
            VALUES(%s,%s,%s)
            ON DUPLICATE KEY UPDATE score = score + %s
        """, (session['user']['id'], course_id, score, score))

    db.commit()
    return jsonify({"score": score, "total": len(questions)})

# ================= VIDEO =================
@app.route('/get_resume/<module_id>')
def get_resume(module_id):
    if not require_login():
        return jsonify({"time": 0})

    user_id = session['user']['id']

    cursor.execute("""
        SELECT MAX(current_time) as last_time
        FROM video_watch_log
        WHERE user_id=%s AND module_id=%s
    """, (user_id, module_id))

    data = cursor.fetchone()
    return jsonify({"time": data['last_time'] or 0})

@app.route('/video_event', methods=['POST'])
def video_event():
    if not require_login():
        return jsonify({"error": "Login required"}), 401

    data = request.json
    cursor.execute("""
        INSERT INTO video_watch_log(user_id, module_id, current_time, event_type)
        VALUES(%s,%s,%s,%s)
    """, (session['user']['id'], data['module_id'], data['current_time'], data['event']))

    db.commit()
    return jsonify({"msg": "logged"})

# ================= PROGRESS (FIXED SINGLE ROUTE) =================
@app.route('/update_progress', methods=['POST'])
def update_progress():
    if not require_login():
        return jsonify({"error": "Login required"}), 401

    data = request.json
    cursor.execute("""
        INSERT INTO progress (user_id, module_id, progress)
        VALUES (%s, %s, %s)
        ON DUPLICATE KEY UPDATE progress=%s
    """, (session['user']['id'], data['module_id'], data['progress'], data['progress']))

    db.commit()
    return jsonify({"message": "Progress updated"})

# ================= DASHBOARD =================
@app.route('/dashboard')
def dashboard():
    if not require_login():
        return jsonify([])

    cursor.execute("""
        SELECT c.title, p.progress
        FROM progress p
        JOIN courses c ON p.course_id = c.id
        WHERE p.user_id=%s
    """, (session['user']['id'],))

    return jsonify(cursor.fetchall())

# ================= ANALYTICS (FIXED) =================
@app.route('/analytics')
def analytics():
    if not require_login():
        return jsonify({})

    cursor.execute("""
        SELECT progress FROM progress WHERE user_id=%s
    """, (session['user']['id'],))

    rows = cursor.fetchall()
    values = [r['progress'] for r in rows]

    avg = sum(values)/len(values) if values else 0

    return jsonify({
        "engagement": int(avg),
        "weakTopics": ["Joins"] if avg < 50 else [],
        "days": ["Mon","Tue","Wed","Thu","Fri"],
        "studyTime": [20, 40, 30, 50, 60]
    })

# ================= TASKS (MERGED) =================
@app.route('/all_tasks')
def all_tasks():
    cursor.execute("SELECT * FROM tasks")
    return jsonify(cursor.fetchall())

@app.route('/instructor_tasks')
def instructor_tasks():
    if not require_login():
        return jsonify([])

    cursor.execute("SELECT * FROM tasks WHERE assigned_to=%s",
                   (session['user']['id'],))
    return jsonify(cursor.fetchall())

# ================= LEADERBOARD =================
@app.route('/leaderboard/<course_id>')
def leaderboard(course_id):
    cursor.execute("""
        SELECT u.name, SUM(s.score) as total_score
        FROM scores s
        JOIN users u ON s.user_id = u.id
        WHERE s.course_id=%s
        GROUP BY u.id
        ORDER BY total_score DESC
        LIMIT 10
    """, (course_id,))
    return jsonify(cursor.fetchall())

# ================= INSTRUCTOR =================
@app.route('/instructor_dashboard')
def instructor_dashboard():
    if not require_login() or not require_role("Instructor"):
        return jsonify({"error": "Unauthorized"}), 403

    cursor.execute("""
        SELECT c.title, COUNT(e.user_id) as students
        FROM courses c
        LEFT JOIN enrollments e ON c.id = e.course_id
        WHERE c.instructor_id=%s
        GROUP BY c.id
    """, (session['user']['id'],))

    return jsonify(cursor.fetchall())

# ================= ADMIN =================
@app.route('/admin_analytics')
def admin_analytics():
    if not require_login() or not require_role("Admin"):
        return jsonify({"error": "Unauthorized"}), 403

    cursor.execute("SELECT COUNT(*) as users FROM users")
    users = cursor.fetchone()

    cursor.execute("SELECT COUNT(*) as courses FROM courses")
    courses = cursor.fetchone()

    cursor.execute("""
        SELECT c.title, COUNT(e.user_id) as enrollments
        FROM courses c
        LEFT JOIN enrollments e ON c.id=e.course_id
        GROUP BY c.title
    """)

    return jsonify({
        "users": users['users'],
        "courses": courses['courses'],
        "enrollments": cursor.fetchall()
    })

# ================= RUN =================
if __name__ == '__main__':
    app.run(debug=True)