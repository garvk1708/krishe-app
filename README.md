# KriSHE MRV Courier System

An end-to-end data mule system designed to gather cryptographically signed biochar telemetry logs from field-deployed ESP32 kiln nodes over Bluetooth Low Energy (BLE) and upload them to a Neon serverless PostgreSQL database.

## 📦 Project Architecture
This repository contains all three core components:
1. **Flutter Mobile App** (Root directory): Captures and buffers biochar payloads offline using Isar database, manages BLE connections, and uploads data when network/USB routing is available.
2. **ESP32 BLE Firmware** (`firmware/`): Buffers mock signed logs and streams them using an optimized asynchronous BLE notification stream.
3. **Node.js Express Backend** (`backend/`): Connects to the Neon Postgres cloud, handles database migrations, and exposes REST endpoints for data ingestion.

---

## 🚀 Getting Started

### 1. Node.js Backend Server (`backend/`)
Bridges the mobile app and the Neon PostgreSQL database.

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```
2. Install dependencies:
   ```bash
   npm install
   ```
3. Create a `.env` file in the `backend/` directory:
   ```env
   DATABASE_URL=postgresql://neondb_owner:npg_D8JiVfzNk4gw@ep-young-waterfall-aids9klg.c-4.us-east-1.aws.neon.tech/neondb?sslmode=require
   PORT=3000
   ```
4. Start the server:
   ```bash
   node index.js
   ```
   *You should see:* `[✓] Database connection verified. Table "payloads" is ready.`

---

### 2. ESP32 Firmware (`firmware/`)
Runs on the ESP32 to advertise BLE services and stream biochar logs.

1. Close any active serial monitors on your PC connected to the ESP32.
2. Navigate to the firmware directory:
   ```bash
   cd firmware
   ```
3. Compile and flash the code to the ESP32 (on `COM7`):
   ```bash
   platformio run -t upload --upload-port COM7
   ```

---

### 3. Flutter App (Root)
Builds and installs the courier app.

1. **Establish USB Bridge**: Since the phone connects via USB, forward requests to `localhost:3000` on the phone directly to your PC backend:
   ```bash
   adb reverse tcp:3000 tcp:3000
   ```
2. **Compile and Install App**:
   ```bash
   flutter build apk --debug --android-skip-build-dependency-validation
   adb install -r build/app/outputs/flutter-apk/app-debug.apk
   ```

---

## 🛠️ BLE & Network Tuning Details
* **Chunk Size Capping**: Payload notification chunk size is capped at `240` bytes to prevent Android Bluetooth controller overflows.
* **Inter-Packet Delay**: Placed a `50`ms delay between chunk notifications to ensure smooth queue scheduling in Android's Bluetooth stack.
* **Asynchronous BLE Stream**: To keep the GATT connection stable, the ESP32 handles notification streaming asynchronously in its main `loop()` rather than locking the GATT write callback thread.
* **Bypass Headers**: Dio requests include a `bypass-tunnel-reminder` header to allow smooth routing through localtunnels if needed.
