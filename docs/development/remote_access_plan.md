# Remote Access Implementation Plan (Bypassing Local Network Restrictions)

## 📌 Objective
Enable the SmartYaps mobile application to connect to the backend server from **any network** (Cellular Data, Public WiFi, Hotspot), removing the restriction of sharing the same Local WiFi.

## 🛠 Prerequisite: Ngrok Tunneling
Since the backend runs locally on your laptop, we need a public "Tunnel" to reach it from the outside internet. We will use **Ngrok** (Free Tier).

---

## 🚀 Phase 1: Ngrok Setup (Backend Side)

### 1. Install Ngrok
1.  Go to [ngrok.com](https://ngrok.com) and sign up for a free account.
2.  Download **Ngrok for Windows**.
3.  Unzip the downloaded file. Place `ngrok.exe` in a known folder (e.g., `D:\smart_yaps\tools\` or directly in `D:\smart_yaps\` for convenience).

### 2. Authenticate
Open your terminal in the folder where `ngrok.exe` is located and run the command provided in your Ngrok Dashboard:
```powershell
.\ngrok config add-authtoken YOUR_TOKEN_HERE
```

### 3. Expose Backend
Run the following command to make your Python Backend (Port 8000) accessible from the internet:
```powershell
.\ngrok http 8000
```
*Keep this terminal window OPEN. If you close it, the connection stops.*

---

## 📱 Phase 2: Application Configuration (Frontend Side)

We have already modified `lib/core/constants.dart` to support this switch easily.

### 1. Copy Public URL
From the Ngrok terminal, copy the URL that looks like:
`https://a1b2-c3d4.ngrok-free.app`
*(Copy the domain part: `a1b2-c3d4.ngrok-free.app`)*

### 2. Update Constants
Open `lib/core/constants.dart` and update the configuration:

```dart
// 1. Set this to true to enable public mode
static const bool usePublicUrl = true; 

// 2. Paste your unique Ngrok domain here
static const String serverHost = "a1b2-c3d4.ngrok-free.app"; 
```

---

## 🧪 Phase 3: Testing & Verification

1.  **Ensure Backend works**: Open the Ngrok URL in your Laptop browser (e.g., `https://...ngrok-free.app/docs`). You should see the FastAPI Swagger UI.
2.  **Build App**: Run the app on your physical device (Android).
    ```powershell
    flutter run
    ```
3.  **Test Connection**: Use **Data Seluler** (disconnect WiFi on phone) and try to Login or use Mode 1.
    *   **Success**: App behaves normally.
    *   **Failure**: Check if Ngrok terminal is still running.

---

## ⚠️ Important Notes
*   **Dynamic URL**: On the Free plan, the Ngrok URL changes every time you restart `ngrok`. You must update `constants.dart` and hot-restart the app each time you restart the tunnel.
*   **Performance**: There might be slight latency compared to Local LAN due to the traffic going through the internet.
