import face_recognition
import cv2
import os
import numpy as np

def encode_user_faces(user_id):
    user_folder = os.path.join("faces", user_id)
    encoding_folder = "face_encodings"
    os.makedirs(encoding_folder, exist_ok=True)

    if not os.path.exists(user_folder):
        return {"success": False, "message": "User folder not found"}

    encodings = []

    for file in os.listdir(user_folder):
        if not file.lower().endswith((".jpg", ".jpeg", ".png")):
            continue

        img_path = os.path.join(user_folder, file)
        img = cv2.imread(img_path)

        if img is None or np.mean(img) < 30:
            continue

        rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
        faces = face_recognition.face_locations(rgb)

        if len(faces) != 1:
            continue

        encoding = face_recognition.face_encodings(rgb, faces)[0]
        encodings.append(encoding)

    if not encodings:
        return {"success": False, "message": "No face detected in images"}

    out_path = os.path.join(encoding_folder, f"{user_id}_encodings.npy")
    np.save(out_path, encodings)

    print(f"✅ Encodings saved: {len(encodings)} for user {user_id}")

    return {"success": True, "path": out_path}
