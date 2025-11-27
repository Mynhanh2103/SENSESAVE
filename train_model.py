# train_model.py (PHIÊN BẢN ĐA LỚP / MULTI-CLASS)
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score
import joblib
import os

print(">>> Đang huấn luyện mô hình AI Đa lớp...")

# 1. Định nghĩa danh sách file và nhãn tương ứng
files = {
    'normal_data.csv': 0,
    'fall_data.csv': 1,
    'hand_data.csv': 2,
    'collision_data.csv': 3,
    'vibration_data.csv': 4
}

dfs = []
for filename, label in files.items():
    if os.path.exists(filename):
        df = pd.read_csv(filename)
        # Chỉ lấy 6 cột cảm biến
        if not df.empty:
            df = df[['accelX', 'accelY', 'accelZ', 'gyroX', 'gyroY', 'gyroZ']]
            df['label'] = label # Gán nhãn thủ công để chắc chắn
            dfs.append(df)
            print(f"   + Đã tải {filename}: {len(df)} dòng")
    else:
        print(f"   - Cảnh báo: Không tìm thấy {filename}")

if not dfs:
    print("❌ Lỗi: Không có dữ liệu nào để huấn luyện!")
    exit()

# 2. Gộp dữ liệu
df_all = pd.concat(dfs)

# 3. Chia đặc trưng (X) và nhãn (y)
X = df_all[['accelX', 'accelY', 'accelZ', 'gyroX', 'gyroY', 'gyroZ']]
y = df_all['label']

# 4. Chia tập huấn luyện/kiểm tra
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

# 5. Huấn luyện (Random Forest)
print(f">>> Đang huấn luyện trên {len(X_train)} mẫu...")
model = RandomForestClassifier(n_estimators=100, random_state=42)
model.fit(X_train, y_train)

# 6. Kiểm tra độ chính xác
y_pred = model.predict(X_test)
acc = accuracy_score(y_test, y_pred)
print(f"✅ Độ chính xác của mô hình: {acc * 100:.2f}%")

# 7. Lưu mô hình
joblib.dump(model, 'fall_model.joblib')
print(">>> Đã lưu file: fall_model.joblib")