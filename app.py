import os
from flask import Flask, request, jsonify
from flask_cors import CORS
import mysql.connector
from transformers import pipeline

app = Flask(__name__)
CORS(app)

def get_db():
    return mysql.connector.connect(
        host=os.getenv("DB_HOST", "localhost"),
        user=os.environ["DB_USER"],
        password=os.getenv("DB_PASSWORD", ""),
        database=os.getenv("DB_NAME", "mood_app"),
    )

print("Loading emotion model...")
emotion_model = pipeline(
    "text-classification",
    model="j-hartmann/emotion-english-distilroberta-base",
    top_k=1
)
print("Model ready!")

MOOD_MAP = {
    "joy":      "happy",
    "sadness":  "sad",
    "anger":    "angry",
    "fear":     "stressed",
    "surprise": "surprised",
    "disgust":  "angry",
    "neutral":  "neutral"
}

MOTIVATED_KEYWORDS = [
    "motivated", "energized", "inspired", "pumped",
    "excited", "ready", "determined", "productive",
    "focused", "driven", "unstoppable", "lets go",
    "let's go", "i can do this", "i am ready",
    "i feel motivated", "i am motivated", "so motivated",
    "feeling motivated", "ready to work", "ready to go"
]

def detect_mood(text):
    text_lower = text.lower()
    # Check motivated keywords first
    for keyword in MOTIVATED_KEYWORDS:
        if keyword in text_lower:
            return "motivated", 0.95

    result = emotion_model(text)
    raw_emotion = result[0][0]["label"].lower()
    confidence = result[0][0]["score"]
    detected_mood = MOOD_MAP.get(raw_emotion, "neutral")
    return detected_mood, confidence

@app.route("/")
def index():
    return "Mood Detection API is running!"

@app.route("/create-user", methods=["POST"])
def create_user():
    data = request.get_json()
    username = data.get("username", "Guest")

    db = get_db()
    cursor = db.cursor()
    cursor.execute(
        "INSERT INTO users (username) VALUES (%s)", (username,)
    )
    db.commit()
    user_id = cursor.lastrowid
    cursor.close()
    db.close()

    return jsonify({"user_id": user_id, "username": username})

@app.route("/send-message", methods=["POST"])
def send_message():
    data = request.get_json()
    user_id = data.get("user_id")
    message_text = data.get("message")

    db = get_db()
    cursor = db.cursor()

    cursor.execute(
        "INSERT INTO chat_sessions (user_id) VALUES (%s)", (user_id,)
    )
    db.commit()
    session_id = cursor.lastrowid

    cursor.execute(
        "INSERT INTO chat_messages (session_id, sender, message_text) VALUES (%s, %s, %s)",
        (session_id, "user", message_text)
    )
    db.commit()
    user_message_id = cursor.lastrowid

    detected_mood, confidence = detect_mood(message_text)

    cursor.execute(
        "INSERT INTO mood_detections (session_id, message_id, detected_mood, confidence) VALUES (%s, %s, %s, %s)",
        (session_id, user_message_id, detected_mood, confidence)
    )
    db.commit()
    mood_detection_id = cursor.lastrowid

    cursor.execute(
        "SELECT activity FROM activities WHERE mood = %s ORDER BY RAND() LIMIT 1",
        (detected_mood,)
    )
    row = cursor.fetchone()
    activity = row[0] if row else "Take a moment to breathe and relax."

    cursor.execute(
        "INSERT INTO recommendations (mood_detection_id, recommended_activity) VALUES (%s, %s)",
        (mood_detection_id, activity)
    )
    db.commit()

    bot_reply = f"I sense you're feeling {detected_mood}. {activity}"
    cursor.execute(
        "INSERT INTO chat_messages (session_id, sender, message_text) VALUES (%s, %s, %s)",
        (session_id, "bot", bot_reply)
    )
    db.commit()

    cursor.execute(
        "SELECT sender, message_text FROM chat_messages WHERE session_id = %s ORDER BY sent_at ASC",
        (session_id,)
    )
    history_rows = cursor.fetchall()
    history_text = " | ".join([f"{row[0]}: {row[1]}" for row in history_rows])

    cursor.close()
    db.close()

    return jsonify({
        "session_id": session_id,
        "mood": detected_mood,
        "confidence": round(confidence * 100, 2),
        "activity": activity,
        "bot_reply": bot_reply,
        "history": history_text
    })

@app.route("/get-history/<int:session_id>", methods=["GET"])
def get_history(session_id):
    db = get_db()
    cursor = db.cursor(dictionary=True)
    cursor.execute(
        "SELECT sender, message_text, sent_at FROM chat_messages WHERE session_id = %s ORDER BY sent_at ASC",
        (session_id,)
    )
    messages = cursor.fetchall()
    cursor.close()
    db.close()

    for m in messages:
        m["sent_at"] = str(m["sent_at"])

    return jsonify({"messages": messages})

@app.route("/get-sessions/<int:user_id>", methods=["GET"])
def get_sessions(user_id):
    db = get_db()
    cursor = db.cursor(dictionary=True)
    cursor.execute(
        "SELECT id, started_at FROM chat_sessions WHERE user_id = %s ORDER BY started_at DESC",
        (user_id,)
    )
    sessions = cursor.fetchall()
    cursor.close()
    db.close()

    for s in sessions:
        s["started_at"] = str(s["started_at"])

    return jsonify({"sessions": sessions})

if __name__ == "__main__":
    app.run(debug=False, port=5000)
