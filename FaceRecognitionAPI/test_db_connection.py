import psycopg2

try:
    conn = psycopg2.connect(
        host="localhost",
        port=5433,                      # ✅ change this to your PostgreSQL port
        database="face_recognition_db", # your database name
        user="postgres",                # username
        password="1234"   # your PostgreSQL password
    )
    print("✅ PostgreSQL connection successful!")
    conn.close()
except Exception as e:
    print("❌ PostgreSQL connection failed:", e)
