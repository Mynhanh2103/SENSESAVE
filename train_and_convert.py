# train_and_convert.py (CHIẾN THUẬT MỚI: TENSORFLOW TRỰC TIẾP)

import pandas as pd
import numpy as np
import tensorflow as tf
from sklearn.model_selection import train_test_split
import os

print(">>> Đang khởi tạo quy trình Huấn luyện TensorFlow...")

# 1. TẢI DỮ LIỆU (Giống như cũ)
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
        if not df.empty:
            # Chỉ lấy 6 cột cảm biến
            df = df[['accelX', 'accelY', 'accelZ', 'gyroX', 'gyroY', 'gyroZ']]
            df['label'] = label
            dfs.append(df)
            print(f"   + Đã tải {filename}: {len(df)} dòng")
    else:
        print(f"   - Cảnh báo: Không tìm thấy {filename}")

if not dfs:
    print("❌ Lỗi: Không có dữ liệu! Hãy chạy virtual_hub.py để thu thập trước.")
    exit()

df_all = pd.concat(dfs)

# 2. CHUẨN BỊ DỮ LIỆU
X = df_all[['accelX', 'accelY', 'accelZ', 'gyroX', 'gyroY', 'gyroZ']].values
y = df_all['label'].values

# Chia tập train/test
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

# 3. XÂY DỰNG MẠNG NƠ-RON (NEURAL NETWORK)
# Lớp Normalization giúp AI học tốt hơn dù dữ liệu đầu vào chênh lệch nhau
normalizer = tf.keras.layers.Normalization(axis=-1)
normalizer.adapt(X_train)

model = tf.keras.Sequential([
    normalizer, # Tự động chuẩn hóa dữ liệu đầu vào
    tf.keras.layers.Dense(32, activation='relu'), # Lớp ẩn 1
    tf.keras.layers.Dense(16, activation='relu'), # Lớp ẩn 2
    tf.keras.layers.Dense(5, activation='softmax') # Lớp đầu ra (5 loại tai nạn)
])

model.compile(optimizer='adam',
              loss='sparse_categorical_crossentropy',
              metrics=['accuracy'])

# 4. HUẤN LUYỆN
print("\n>>> Bắt đầu huấn luyện AI...")
model.fit(X_train, y_train, epochs=20, batch_size=16, verbose=1)

# 5. ĐÁNH GIÁ
loss, acc = model.evaluate(X_test, y_test, verbose=0)
print(f"\n✅ Độ chính xác của mô hình: {acc * 100:.2f}%")

# 6. XUẤT FILE TFLITE (TRỰC TIẾP)
print("\n>>> Đang chuyển đổi sang TFLite...")
converter = tf.lite.TFLiteConverter.from_keras_model(model)
tflite_model = converter.convert()

tflite_path = 'fall_model.tflite'
with open(tflite_path, 'wb') as f:
    f.write(tflite_model)

print(f">>> THÀNH CÔNG! File '{tflite_path}' đã được tạo.")
print(">>> Hãy copy file này vào thư mục 'assets/' của Flutter.")