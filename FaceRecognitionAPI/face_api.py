from flask import Flask, request, jsonify
from flask_cors import CORS
import os, base64, cv2, numpy as np, face_recognition, time, psycopg2

app = Flask(__name__)
CORS(app)  # Allow CORS for JSP requests

# ✅ MEMORY CACHE (stores all user encodings in RAM for instant recognition)
known_faces = {}


# 🧠 Load all encodings from disk into memory (once)
def load_all_encodings():
    """Loads all user encodings (.npy files) into memory at Flask startup."""
    global known_faces
    known_faces.clear()

    encoding_dir = "face_encodings"
    if not os.path.exists(encoding_dir):
        os.makedirs(encoding_dir)
        print("📁 Created face_encodings folder")
        
    print("🚀 Loading all user encodings into memory...")
    for file in os.listdir(encoding_dir):
        if file.endswith(".npy"):
            user_id = file.split("_")[0]
            known_faces[user_id] = np.load(os.path.join(encoding_dir, file), allow_pickle=True)
    print(f"✅ Loaded {len(known_faces)} users into memory.")


# 1️⃣ SAVE FACE
@app.route("/save_face", methods=["POST"])
def save_face():
    try:
        data = request.get_json()
        user_id = data.get("userId")
        name = data.get("name")
        role = data.get("role")
        angle = data.get("angle")
        image_data = data.get("imageData")

        if not all([user_id, angle, image_data]):
            return jsonify({"success": False, "message": "Missing parameters"})

        # ✅ Decode and save image
        image_bytes = base64.b64decode(image_data.split(',')[1])
        np_arr = np.frombuffer(image_bytes, np.uint8)
        img = cv2.imdecode(np_arr, cv2.IMREAD_COLOR)

        save_path = os.path.join("faces", user_id)
        os.makedirs(save_path, exist_ok=True)
        cv2.imwrite(os.path.join(save_path, f"{angle}.jpg"), img)
        print(f"✅ Saved {angle}.jpg for user {user_id}")

        # ✅ When last image ("down") captured → start encoding
        if angle.lower() == "down":
            print(f"🧠 Starting automatic encoding for {user_id}")
            from face_encoding import encode_user_faces
            result = encode_user_faces(user_id)

            if result["success"]:
                encoding_path = f"face_encodings/{user_id}_encodings.npy"

                # ✅ Save encoding info to PostgreSQL
                conn = get_connection()
                cur = conn.cursor()
                cur.execute("""
                    INSERT INTO users (user_id, name, role, encoding_path)
                    VALUES (%s, %s, %s, %s)
                    ON CONFLICT (user_id)
                    DO UPDATE SET
                        name = EXCLUDED.name,
                        role = EXCLUDED.role,
                        encoding_path = EXCLUDED.encoding_path;
                """, (user_id, name, role, encoding_path))
                conn.commit()
                cur.close()
                conn.close()
                print(f"✅ User {user_id} saved successfully to DB.")

                # ✅ Update in-memory cache for instant recognition
                global known_faces
                known_faces[user_id] = np.load(encoding_path, allow_pickle=True)
                print(f"🧠 Cache updated for {user_id}")

                return jsonify({"success": True, "message": "Encoding complete and saved."})
            else:
                print("⚠️ Encoding failed:", result["message"])
                return jsonify({"success": False, "message": "Encoding failed."})

        return jsonify({"success": True})
    except Exception as e:
        print("❌ Error in /save_face:", e)
        return jsonify({"success": False, "message": str(e)})


# 2️⃣ MANUAL ENCODE (optional)
@app.route("/encode_faces", methods=["POST"])
def encode_faces():
    try:
        data = request.get_json()
        user_id = data.get("userId")
        name = data.get("name")
        role = data.get("role")

        from face_encoding import encode_user_faces
        result = encode_user_faces(user_id)
        if not result["success"]:
            return jsonify(result)

        encoding_path = result["path"]

        # ✅ Save to DB
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("""
            INSERT INTO users (user_id, name, role, encoding_path)
            VALUES (%s, %s, %s, %s)
            ON CONFLICT (user_id)
            DO UPDATE SET
                name = EXCLUDED.name,
                role = EXCLUDED.role,
                encoding_path = EXCLUDED.encoding_path;
        """, (user_id, name, role, encoding_path))
        conn.commit()
        cur.close()
        conn.close()

        # ✅ Update memory
        known_faces[user_id] = np.load(encoding_path, allow_pickle=True)
        print(f"🧠 Cache updated for {user_id}")
        return jsonify({"success": True, "message": "User encoded and saved in DB."})

    except Exception as e:
        print("❌ Database error:", e)
        return jsonify({"success": False, "message": str(e)})


# 3️⃣ VERIFY FACE
@app.route("/verify_face", methods=["POST"])
def verify_face():
    try:
        data = request.get_json()
        image_data = data.get('imageData')

        if "," in image_data:
            image_data = image_data.split(",")[1]

        img_bytes = base64.b64decode(image_data)
        np_arr = np.frombuffer(img_bytes, np.uint8)
        img = cv2.imdecode(np_arr, cv2.IMREAD_COLOR)
        rgb_img = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
        rgb_img = cv2.resize(rgb_img, (0, 0), fx=0.5, fy=0.5)

        faces = face_recognition.face_locations(rgb_img)
        if len(faces) == 0:
            print("⚫ No face detected.")
            return jsonify({"match": False, "error": "No face detected"})

        # ✅ Get encoding for the detected face
        unknown_encoding = face_recognition.face_encodings(rgb_img, [faces[0]])[0]

        best_match = None
        best_confidence = 0

        # ✅ Compare with memory cache (FAST)
        for user_id, encodings in known_faces.items():
            results = face_recognition.compare_faces(encodings, unknown_encoding, tolerance=0.45)
            distances = face_recognition.face_distance(encodings, unknown_encoding)

            if len(distances) > 0:
                confidence = round((1 - min(distances)) * 100, 2)
                if True in results and confidence > best_confidence:
                    best_confidence = confidence
                    best_match = user_id

        if best_match:
            print(f"✅ Match found: {best_match} ({best_confidence}% sure)")
            return jsonify({"match": True, "userId": best_match, "confidence": best_confidence})
        else:
            print("❌ No match found.")
            return jsonify({"match": False, "error": "Face not recognized"})

    except Exception as e:
        print("❌ Error in /verify_face:", e)
        return jsonify({"match": False, "error": str(e)})


# 🗄️ PostgreSQL Connection
def get_connection():
    return psycopg2.connect(
        host="localhost",
        port=5433,
        database="face_recognition_db",
        user="postgres",
        password="1234"  # change if needed
    )


# ✅ Run Flask Server
if __name__ == "__main__":
    load_all_encodings()  # 🧠 Preload all encodings into memory
    app.run(host="localhost", port=5000)
