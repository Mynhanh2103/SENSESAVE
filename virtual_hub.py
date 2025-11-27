import time
import json
import math
import random
import os
import csv
import threading
import paho.mqtt.client as mqtt
import msvcrt

manual_mode = False

# **********************************************
# === 1. CẤU HÌNH & HẰNG SỐ (ĐƠN VỊ m/s²) ===
# **********************************************
# --- Hằng số File ---
NORMAL_CSV = 'normal_data.csv'
FALL_CSV = 'fall_data.csv'
HAND_CSV = 'hand_data.csv'
COLLISION_CSV = 'collision_data.csv'
VIBRATION_CSV = 'vibration_data.csv'

# --- THÔNG SỐ LOGIC TAI NẠN (THEO YÊU CẦU CỦA BẠN) ---
# Đơn vị: m/s² (1g ≈ 9.8 m/s²)
GRAVITY = 9.8 

# 1. Hand-Sticking: Spike X/Y > 3.0, sau đó đứng yên
HAND_STICK_THRESHOLD = 3.0  
STATIONARY_THRESHOLD = 0.5  # Ngưỡng đứng yên

# 2. Fall: Z lệch khỏi 9.8 một khoảng > 3.0
FALL_Z_DIFF_THRESHOLD = 3.0 

# 3. Collision: Tổng lực > 12.0 - 15.0
COLLISION_THRESHOLD = 13.5 

# 4. Vibration: Amplitude > 2.0, Freq > 5Hz
VIB_AMPLITUDE_THRESHOLD = 2.0 

EVENT_DURATION = 10.0

CSV_HEADER = ['accelX', 'accelY', 'accelZ', 'gyroX', 'gyroY', 'gyroZ', 'roll', 'pitch', 'yaw', 'label']

for filename in [NORMAL_CSV, FALL_CSV, HAND_CSV, COLLISION_CSV, VIBRATION_CSV]:
    if not os.path.exists(filename):
        try:
            with open(filename, 'w', newline='') as f:
                csv.writer(f).writerow(CSV_HEADER)
        except: pass

# **********************************************
# === 2. MQTT SETUP ===
# **********************************************
BROKER = "broker.emqx.io"
PORT = 1883
TOPIC = "chame/hcm/hub01/telemetry"
CONTROL_TOPIC = "chame/hcm/hub01/control"

def on_connect(client, userdata, flags, rc, properties=None):
    if rc == 0:
        print("✅ [WT901 Hub] Connected. Unit: m/s²")
        client.subscribe(CONTROL_TOPIC)

def on_message(client, userdata, msg):
    global event_state, event_end_time, manual_mode
    if msg.topic == CONTROL_TOPIC:
        if msg.payload.decode().strip() == "reset":
            print("\n<<< 🛑 APP RESET: Back to Normal (9.8 m/s²) >>>")
            manual_mode = False
            event_state = "normal"
            event_end_time = time.time() - start_time 

mqtt_client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2)
mqtt_client.on_connect = on_connect
mqtt_client.on_message = on_message
mqtt_client.connect(BROKER, PORT, 60)
mqtt_client.loop_start()

# **********************************************
# === 3. LOGIC SINH DỮ LIỆU (SIMULATION) ===
# **********************************************
event_state = "normal"
event_end_time = 0
start_time = time.time()
last_data = {}

def add_noise(val, level=0.1):
    return val + random.uniform(-level, level)

def get_simulated_data(current_time):
    global event_state, event_end_time
   
    if current_time > event_end_time:
        event_state = "normal"
       
    time_left = event_end_time - current_time
    
    # --- MẶC ĐỊNH (NORMAL): Z ≈ 9.8 m/s², X/Y ≈ 0 ---
    accel_x = add_noise(0.0, 0.2)
    accel_y = add_noise(0.0, 0.2)
    accel_z = add_noise(GRAVITY, 0.3) # 9.8 m/s²
    
    gyro_x, gyro_y, gyro_z = 0.0, 0.0, 0.0
    roll, pitch, yaw = 0.0, 0.0, 0.0
    alert_flag = 0

    # --- KỊCH BẢN TAI NẠN ---
    if event_state == "hand_stick":
        # Signature: Spike X/Y > 3.0, sau đó đứng yên (Stationary)
        if time_left > (EVENT_DURATION - 1.0):
            # Giai đoạn đầu: Cú giật mạnh (Spike)
            accel_x = random.choice([-1, 1]) * random.uniform(3.5, 5.0) # > 3.0 m/s²
            accel_y = random.uniform(-1, 1)
        else:
            # Giai đoạn sau: Kẹt tay -> Đứng yên (Stationary)
            accel_x = add_noise(0.0, 0.05) # Rất tĩnh
            accel_y = add_noise(0.0, 0.05)
            # Z vẫn bình thường vì xe chưa đổ
            accel_z = add_noise(GRAVITY, 0.05) 

    elif event_state == "fall":
        # Signature: Z mất mốc 9.8, sau đó nằm yên (Stationary)
        if time_left > (EVENT_DURATION - 2.0):
            # Đang đổ: Z giảm mạnh (mất trọng lực hướng Z)
            accel_z = random.uniform(1.0, 4.0) # Cách xa 9.8
            gyro_x = random.uniform(60, 100)
            roll = (EVENT_DURATION - time_left) * 45
        else:
            # Đã đổ: Trọng lực dồn sang X hoặc Y
            accel_z = add_noise(0.0, 0.2)
            accel_x = add_noise(GRAVITY, 0.2) # 9.8 ở trục X
            roll = 90.0

    elif event_state == "collision":
        # Signature: Magnitude > 12-15 m/s² (Spike cực nhanh)
        if time_left > (EVENT_DURATION - 1.0):
            accel_x = random.uniform(8.0, 10.0)
            accel_y = random.uniform(-5.0, 5.0)
            accel_z = random.uniform(5.0, 10.0)
            # Tổng hợp lực sẽ > 12
        else:
            accel_x, accel_y = 0, 0
            accel_z = GRAVITY

    elif event_state == "vibration":
        # Signature: Freq > 5Hz, Amp > 2.0
        # Tạo dao động hình sin nhanh
        freq = 10 # 10Hz
        accel_z = GRAVITY + math.sin(current_time * freq * 2 * math.pi) * 3.0 # Amplitude 3.0 > 2.0
        accel_x = math.sin(current_time * freq * 2 * math.pi) * 2.5

    elif event_state == "sos":
        alert_flag = 1

    return {
        "accelX": round(accel_x, 2), "accelY": round(accel_y, 2), "accelZ": round(accel_z, 2),
        "gyroX": round(gyro_x, 1), "gyroY": round(gyro_y, 1), "gyroZ": round(gyro_z, 1),
        "roll": round(roll, 1), "pitch": round(pitch, 1), "yaw": round(yaw, 1),
        "alert_flag": alert_flag,
        "label": 0,
        "lat": 10.7797, "long": 106.6991
    }

# **********************************************
# === 4. THUẬT TOÁN PHÁT HIỆN (DETECTION) ===
# **********************************************
def check_for_accident(data, history_buffer):
    ax, ay, az = data['accelX'], data['accelY'], data['accelZ']
    roll = data['roll']
    
    # 1. Tính Magnitude (Vector Sum)
    a_total = math.sqrt(ax**2 + ay**2 + az**2)

    # === LOGIC 1.3: COLLISION DETECTION ===
    # Condition: Magnitude > 12-15 m/s²
    if a_total > COLLISION_THRESHOLD:
        return "COLLISION", a_total

    # === LOGIC 1.2: FALL DETECTION ===
    # Condition: |Accel Z - 9.8| > 3.0 m/s²
    # (Tức là Z < 6.8 hoặc Z > 12.8)
    if abs(az - GRAVITY) > FALL_Z_DIFF_THRESHOLD:
        # Kiểm tra thêm stationary sau đó (trong thực tế cần buffer, ở đây mô phỏng check luôn)
        # Hoặc kết hợp góc nghiêng để chắc chắn
        if abs(roll) > 45: 
            return "FALL", az

    # === LOGIC 1.1: HAND-STICKING ===
    # Condition: |Ax| > 3.0 OR |Ay| > 3.0
    if abs(ax) > HAND_STICK_THRESHOLD or abs(ay) > HAND_STICK_THRESHOLD:
        # Logic này yêu cầu "Followed by stationary".
        # Ở đây ta bắt sự kiện Spike trước để cảnh báo sớm.
        # Để tránh nhầm với va chạm (Magnitude > 12), ta check a_total < 10
        if a_total < 10.0:
            return "HAND_STICK_SPIKE", max(abs(ax), abs(ay))

    # === LOGIC 1.4: SEVERE VIBRATION ===
    # Condition: Freq > 5Hz, Amp > 2.0
    # Ta dùng buffer để đếm số lần vượt ngưỡng dao động quanh 9.8
    history_buffer.append(az)
    if len(history_buffer) > 20: # Cửa sổ 20 mẫu (khoảng 2-4 giây)
        history_buffer.pop(0)
        
        # Đếm số mẫu lệch khỏi 9.8 quá 2.0 m/s²
        high_amp_samples = sum(1 for val in history_buffer if abs(val - GRAVITY) > VIB_AMPLITUDE_THRESHOLD)
        
        # Nếu hơn 50% số mẫu bị rung lắc mạnh -> Cảnh báo
        if high_amp_samples > 10:
            return "SEVERE_VIBRATION", high_amp_samples

    return "NORMAL", a_total

# **********************************************
# === 5. CHƯƠNG TRÌNH CHÍNH ===
# **********************************************
def trigger_events():
    global event_state, event_end_time, start_time, manual_mode
    print("\n" + "="*50)
    print(" SENSOR SIMULATOR (Unit: m/s²)")
    print(" [f] FALL      (|Z-9.8| > 3.0)")
    print(" [h] HAND      (|X/Y| > 3.0)")
    print(" [c] COLLISION (Mag > 13.5)")
    print(" [v] VIBRATION (Amp > 2.0, High Freq)")
    print(" [s] SOS")
    print("="*50)
   
    while True:
        try:
            if msvcrt.kbhit():
                key = msvcrt.getch().decode('utf-8').lower()
                current_time = time.time() - start_time
                if key in ['f', 'h', 'c', 'v', 's']:
                    manual_mode = True
                    event_map = {'f':'fall', 'h':'hand_stick', 'c':'collision', 'v':'vibration', 's':'sos'}
                    event_state = event_map[key]
                    event_end_time = current_time + EVENT_DURATION
                    print(f"\n>>> ⚠️ TRIGGER: {event_state.upper()}...")
            time.sleep(0.1)
        except: pass

if __name__ == "__main__":
    t = threading.Thread(target=trigger_events, daemon=True)
    t.start()
   
    vib_history = [] # Buffer cho rung lắc
    
    while True:
        try:
            current_time = time.time() - start_time
            data = get_simulated_data(current_time)
            
            # Nếu đang Manual Mode: Gán nhãn cưỡng bức để test App
            if manual_mode and event_state != "normal":
                state_name = "MANUAL_TEST"
                if event_state == "fall": data['label'] = 1
                elif event_state == "hand_stick": data['label'] = 2
                elif event_state == "collision": data['label'] = 3
                elif event_state == "vibration": data['label'] = 4
                elif event_state == "sos": data['alert_flag'] = 1
            else:
                # Chạy Logic Phát Hiện Tự Động
                state_name, val = check_for_accident(data, vib_history)
                data['label'] = 0
                if state_name == "FALL": data['label'] = 1
                elif state_name == "HAND_STICK_SPIKE": data['label'] = 2
                elif state_name == "COLLISION": data['label'] = 3
                elif state_name == "SEVERE_VIBRATION": data['label'] = 4

            # Hiển thị console (m/s²)
            status = ""
            if data['label'] == 1: status = "NGÃ! (|Z-9.8|>3)"
            elif data['label'] == 2: status = "KẸT TAY! (|X/Y|>3)"
            elif data['label'] == 3: status = "VA CHẠM! (Mag>13.5)"
            elif data['label'] == 4: status = "RUNG LẮC! (Amp>2.0)"
            
            print(f"\rX:{data['accelX']:5.2f} Y:{data['accelY']:5.2f} Z:{data['accelZ']:5.2f} | {status:20}", end="")
            
            mqtt_client.publish(TOPIC, json.dumps(data))
            time.sleep(0.2) # Giữ 5Hz
            
        except KeyboardInterrupt:
            break
        except Exception as e:
            time.sleep(1)