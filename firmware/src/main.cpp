#include <Arduino.h>
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>

// ── GATT UUIDs (must match BleConstants in the Flutter app) ──────────────────
#define SERVICE_UUID           "4fafc201-1fb5-459e-8fcc-c5c9c331914b"
#define PAYLOAD_CHAR_UUID      "beb5483e-36e1-4688-b7f5-ea07361b26a8" // NOTIFY
#define ACK_CHAR_UUID          "beb5483e-36e1-4688-b7f5-ea07361b26a9" // WRITE
#define CONTROL_CHAR_UUID      "beb5483e-36e1-4688-b7f5-ea07361b26aa" // WRITE/READ

// ── BLE Server & Connection State ───────────────────────────────────────────
BLEServer* pServer = nullptr;
BLECharacteristic* pPayloadCharacteristic = nullptr;
BLECharacteristic* pAckCharacteristic = nullptr;
BLECharacteristic* pControlCharacteristic = nullptr;

bool deviceConnected = false;
bool oldDeviceConnected = false;
uint16_t connId = 0;

// ── Simulated Kiln Payload ──────────────────────────────────────────────────
// A mock ~1 KB cryptographically signed biochar kiln payload.
// In a real device, this would be read directly from SPI flash.
#define SIMULATED_PAYLOAD_SIZE 1024
uint8_t simulatedPayload[SIMULATED_PAYLOAD_SIZE];
bool payloadIsBuffered = true;

// Helper to generate mock structured biochar log data
void generateSimulatedPayload() {
  memset(simulatedPayload, 0, SIMULATED_PAYLOAD_SIZE);
  
  // Create structured header
  int written = snprintf((char*)simulatedPayload, SIMULATED_PAYLOAD_SIZE,
    "--- KriSHE BIOCHAR KILN COURIER PAYLOAD ---\n"
    "Device: KriSHE_Kiln_042\n"
    "Status: COMPLETED\n"
    "Burn Temp Max: 520.4 C\n"
    "Pyrolysis Time: 180 min\n"
    "Gas Flow: OPTIMAL\n"
    "Diagnostic Hash: 0xDEADBEEFCAFE\n"
    "Signature: SIGNED_BY_ESP32_SECURE_ELEMENT_14498f3b20\n"
    "Data: "
  );

  // Fill the remaining space with dummy data to reach exactly 1024 bytes
  for (int i = written; i < SIMULATED_PAYLOAD_SIZE - 1; i++) {
    simulatedPayload[i] = 'A' + (i % 26);
  }
  simulatedPayload[SIMULATED_PAYLOAD_SIZE - 1] = '\n';
}

volatile bool startStreaming = false;

// ── Stream Logic ────────────────────────────────────────────────────────────
void streamPayloadToClient() {
  if (!deviceConnected) {
    Serial.println("[!] Cannot stream: No client connected.");
    return;
  }

  if (!payloadIsBuffered) {
    Serial.println("[!] No payload in buffer to stream.");
    return;
  }

  Serial.println("[*] Starting payload stream...");

  // Verify CCCD descriptor value (client subscription status)
  BLE2902* p2902 = (BLE2902*)pPayloadCharacteristic->getDescriptorByUUID("2902");
  if (p2902 != nullptr) {
    Serial.printf("[*] CCCD descriptor value: Notifications=%s, Indications=%s\n",
                  p2902->getNotifications() ? "ON" : "OFF",
                  p2902->getIndications() ? "ON" : "OFF");
  } else {
    Serial.println("[!] CCCD descriptor (2902) not found!");
  }

  // Query negotiated MTU size
  uint16_t peerMtu = pServer->getPeerMTU(connId);
  if (peerMtu < 23) peerMtu = 23; // fallback to default BLE MTU
  
  // BLE packet payload limit is MTU - 3 bytes (GATT header overhead)
  uint16_t chunkLimit = peerMtu - 3;
  if (chunkLimit > 240) {
    chunkLimit = 240; // Cap at 240 bytes for standard BLE hardware compatibility
  }
  Serial.printf("[*] Negotiated MTU: %d. Chunk size limit: %d bytes.\n", peerMtu, chunkLimit);

  uint32_t totalPayloadLength = SIMULATED_PAYLOAD_SIZE;
  uint32_t bytesSent = 0;

  // ── First Chunk ──
  // The first chunk must be prefixed with the 4-byte little-endian payload length.
  uint8_t* firstChunkBuffer = (uint8_t*)malloc(chunkLimit);
  if (firstChunkBuffer == nullptr) {
    Serial.println("[!] Out of memory allocating chunk buffer!");
    return;
  }

  // Pack the 4-byte length prefix (little endian)
  firstChunkBuffer[0] = (uint8_t)(totalPayloadLength & 0xFF);
  firstChunkBuffer[1] = (uint8_t)((totalPayloadLength >> 8) & 0xFF);
  firstChunkBuffer[2] = (uint8_t)((totalPayloadLength >> 16) & 0xFF);
  firstChunkBuffer[3] = (uint8_t)((totalPayloadLength >> 24) & 0xFF);

  // Pack the first slice of payload
  uint32_t firstSliceSize = chunkLimit - 4;
  if (firstSliceSize > totalPayloadLength) {
    firstSliceSize = totalPayloadLength;
  }
  memcpy(firstChunkBuffer + 4, simulatedPayload, firstSliceSize);

  // Send the first chunk
  pPayloadCharacteristic->setValue(firstChunkBuffer, firstSliceSize + 4);
  pPayloadCharacteristic->notify();
  bytesSent += firstSliceSize;
  free(firstChunkBuffer);

  Serial.printf("[*] Sent first chunk (Length Header + %d bytes payload).\n", firstSliceSize);
  delay(50); // Delay to prevent congestion in BLE stack

  // ── Subsequent Chunks ──
  while (bytesSent < totalPayloadLength) {
    uint32_t remainingBytes = totalPayloadLength - bytesSent;
    uint32_t currentSliceSize = (remainingBytes < chunkLimit) ? remainingBytes : chunkLimit;

    pPayloadCharacteristic->setValue(simulatedPayload + bytesSent, currentSliceSize);
    pPayloadCharacteristic->notify();
    bytesSent += currentSliceSize;

    Serial.printf("[*] Sent chunk: %d / %d bytes total.\n", bytesSent, totalPayloadLength);
    delay(50); // Prevent overflow
  }

  Serial.println("[✓] Finished streaming payload.");
}

// ── BLE Server Callbacks ─────────────────────────────────────────────────────
class ServerCallbacks: public BLEServerCallbacks {
  void onConnect(BLEServer* pServer) {
    deviceConnected = true;
    Serial.println("[+] Client connected (standard callback)!");
  }

  void onConnect(BLEServer* pServer, esp_ble_gatts_cb_param_t *param) {
    deviceConnected = true;
    connId = param->connect.conn_id;
    Serial.printf("[+] Client connected! Connection ID: %d\n", connId);
  }

  void onDisconnect(BLEServer* pServer) {
    deviceConnected = false;
    Serial.println("[-] Client disconnected.");
    // Restart advertising immediately so another courier can connect
    pServer->startAdvertising();
    Serial.println("[*] Restarted BLE advertising.");
  }
};

// ── ACK Characteristic Callback ─────────────────────────────────────────────
class AckCallbacks: public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* pCharacteristic) {
    std::string value = pCharacteristic->getValue();
    if (value.length() > 0 && value[0] == 0x01) {
      Serial.println("[✓] Receipt ACK received from app (0x01)!");
      
      // Simulate erasing the SPI flash / buffer
      payloadIsBuffered = false;
      memset(simulatedPayload, 0, SIMULATED_PAYLOAD_SIZE);
      Serial.println("[*] SPI Flash cleared! Payload erased successfully.");
    }
  }
};

// ── Control Characteristic Callback ──────────────────────────────────────────
class ControlCallbacks: public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* pCharacteristic) {
    std::string value = pCharacteristic->getValue();
    if (value.length() > 0 && value[0] == 0x01) {
      Serial.println("[*] App requested transfer start via control write.");
      startStreaming = true;
    }
  }
};

// ── Arduino Setup ────────────────────────────────────────────────────────────
void setup() {
  Serial.begin(115200);
  delay(1000);
  Serial.println("\n=== KriSHE Kiln BLE Node Starting ===");

  // Generate the initial mock payload
  generateSimulatedPayload();
  Serial.printf("[*] Generated simulated biochar payload of %d bytes.\n", SIMULATED_PAYLOAD_SIZE);

  // Initialize the BLE Device
  BLEDevice::init("KriSHE_Kiln_042");

  // Create the BLE Server
  pServer = BLEDevice::createServer();
  pServer->setCallbacks(new ServerCallbacks());

  // Create the primary GATT Service
  BLEService* pService = pServer->createService(SERVICE_UUID);

  // Create Payload Characteristic (NOTIFY)
  pPayloadCharacteristic = pService->createCharacteristic(
    PAYLOAD_CHAR_UUID,
    BLECharacteristic::PROPERTY_NOTIFY
  );
  pPayloadCharacteristic->addDescriptor(new BLE2902()); // Required for notify

  // Create ACK Characteristic (WRITE)
  pAckCharacteristic = pService->createCharacteristic(
    ACK_CHAR_UUID,
    BLECharacteristic::PROPERTY_WRITE
  );
  pAckCharacteristic->setCallbacks(new AckCallbacks());

  // Create Control Characteristic (WRITE/READ)
  pControlCharacteristic = pService->createCharacteristic(
    CONTROL_CHAR_UUID,
    BLECharacteristic::PROPERTY_WRITE | BLECharacteristic::PROPERTY_READ
  );
  pControlCharacteristic->setCallbacks(new ControlCallbacks());

  // Start the GATT Service
  pService->start();

  // Configure Advertising
  BLEAdvertising* pAdvertising = BLEDevice::getAdvertising();
  pAdvertising->addServiceUUID(SERVICE_UUID);
  pAdvertising->setScanResponse(true);
  pAdvertising->setMinPreferred(0x06);  // Help with connection timing on iOS
  pAdvertising->setMinPreferred(0x12);
  
  // Start Advertising
  BLEDevice::startAdvertising();
  Serial.println("[*] BLE Server started and advertising as 'KriSHE_Kiln_042'...");
}

// ── Arduino Main Loop ────────────────────────────────────────────────────────
void loop() {
  if (startStreaming) {
    startStreaming = false;
    // Always ensure a payload is buffered for testing/demonstration
    generateSimulatedPayload();
    payloadIsBuffered = true;
    streamPayloadToClient();
  }

  // If we've processed an ACK, and the client has disconnected, let's prepare
  // a new simulated payload for the next test run after a small delay.
  if (!payloadIsBuffered && !deviceConnected) {
    delay(5000); // Wait 5 seconds
    generateSimulatedPayload();
    payloadIsBuffered = true;
    Serial.println("\n[+] Reset: New simulated biochar payload buffered and ready for capture.");
  }
  delay(100);
}
