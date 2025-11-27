# convert_model.py
import numpy as np
# --- SỬA LỖI NUMPY 2.0 (CHỈ SỬA np.object) ---
try:
    # Chỉ vá lỗi np.object (cái mà tf2onnx cần)
    np.object = object
    
    # XÓA BỎ 2 DÒNG NÀY (Gây lỗi cho scikit-learn/numpy):
    # np.bool = bool  <-- THỦ PHẠM GÂY LỖI VIEW
    # np.int = int
except:
    pass
# -------------------------
import joblib
import skl2onnx
from skl2onnx.common.data_types import FloatTensorType
import onnx
import tf2onnx
import tensorflow as tf
import os

print("Bat dau qua trinh chuyen doi mo hinh...")

# 1. Tai mo hinh scikit-learn (.joblib)
if not os.path.exists('fall_model.joblib'):
    print("Loi: Khong tim thay 'fall_model.joblib'. Hay chay train_model.py truoc.")
    exit()
    
model = joblib.load('fall_model.joblib')
print("Tai mo hinh .joblib thanh cong.")

# 2. Dinh nghia hinh dang dau vao
# Mo hinh cua chung ta mong doi 6 dac trung
# [None, 6] nghia la: (so luong mau bat ky, 6 dac trung)
initial_type = [('float_input', FloatTensorType([None, 6]))]

# 3. Chuyen doi sang ONNX
onnx_model = skl2onnx.convert_sklearn(model, initial_types=initial_type)
onnx_path = "fall_model.onnx"
with open(onnx_path, "wb") as f:
    f.write(onnx_model.SerializeToString())
print("Chuyen doi sang ONNX thanh cong.")

# 4. Chuyen doi ONNX sang TensorFlow (SavedModel)
saved_model_dir = "tf_model"
# Tai mo hinh onnx va chuan bi
model_proto = onnx.load(onnx_path)
tf_rep = tf2onnx.prepare.prepare_onnx_model(model_proto)
tf_rep.export_graph(saved_model_dir)
print("Chuyen doi sang TensorFlow SavedModel thanh cong.")

# 5. Chuyen doi TensorFlow SavedModel sang TFLite
converter = tf.lite.TFLiteConverter.from_saved_model(saved_model_dir)
converter.target_spec.supported_ops = [
    tf.lite.OpsSet.TFLITE_BUILTINS, # Bat cac op co ban
    tf.lite.OpsSet.SELECT_TF_OPS # Bat cac op cua TensorFlow
]
tflite_model = converter.convert()

# 6. Luu file .tflite cuoi cung
tflite_path = "fall_model.tflite"
with open(tflite_path, 'wb') as f:
    f.write(tflite_model)
print(f">>> HOAN TAT! Mo hinh da luu tai: {tflite_path}")
print(">>> Ban co the sao chep 'fall_model.tflite' vao thu muc 'assets' cua Flutter.")