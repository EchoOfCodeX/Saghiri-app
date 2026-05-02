<div align="center">
<img src="https://img.shields.io/badge/version-1.0.0-blue?style=for-the-badge" />
<img src="https://img.shields.io/badge/platform-Android%20%7C%20iOS-green?style=for-the-badge" />
<img src="https://img.shields.io/badge/status-In%20Development-orange?style=for-the-badge" />
<img src="https://img.shields.io/badge/license-MIT-purple?style=for-the-badge" />
<img src="https://img.shields.io/badge/Flutter-3.19.0-02569B?style=for-the-badge&logo=flutter" />
<img src="https://img.shields.io/badge/Spring%20Boot-3.2.0-6DB33F?style=for-the-badge&logo=springboot" />
<br/><br/>
 
# 🍼 Saghiri
 
### *Your Baby's Health, Always in Your Hands*
 
> An intelligent, IoT-powered child health monitoring platform that combines smart wearables and AI to give parents real-time insights into their baby's well-being.
 
<br/>
[📱 Demo](#) · [📖 Documentation](#) · [🐛 Report a Bug](https://github.com/EchoOfCodeX/baby-care-app/issues) · [💡 Request a Feature](https://github.com/EchoOfCodeX/baby-care-app/issues)
 
</div>
---
 
## 📋 Table of Contents
 
- [Overview](#-overview)
- [Features](#-features)
- [System Architecture](#-system-architecture)
- [Tech Stack](#-tech-stack)
- [Prerequisites](#-prerequisites)
- [Installation Guide](#-installation-guide)
- [Hardware Setup](#-hardware-setup)
- [AI Configuration](#-ai-configuration)
- [Known Challenges](#-known-challenges)
- [Roadmap](#-roadmap)
- [Team](#-team)
- [Contributing](#-contributing)
- [License](#-license)
---
 
## 🌟 Overview
 
**Saghiri** (Arabic for *"My Little One"*) is a smart, all-in-one child healthcare application designed to help parents continuously monitor their baby's health in real time. By combining a custom-built wearable bracelet equipped with non-medical grade sensors, a Flutter mobile app, and an AI-powered prediction engine, Saghiri enables early detection of health anomalies before they become serious concerns.
Designed for infants aged 0 to 3 years, Saghiri bridges the communication gap between babies and parents by converting physiological signals and audio cues into actionable insights.
 
### 🎯 Why Saghiri?
 
| Problem | Solution |
|---------|----------|
| Difficulty monitoring a baby's health continuously | Real-time monitoring via smartwatch sensors |
| Late detection of fever or illness | LSTM-based fever prediction 10 minutes ahead |
| Missing vaccination appointments | Automated, scheduled reminders |
| Need for quick medical guidance | 24/7 AI-powered chatbot assistant |
| Understanding why a baby cries | Cry analysis using audio AI |
 
---
 
## ✨ Features
 
### 📡 Real-Time Health Monitoring
- 🌡️ **Body Temperature** — Continuous and accurate temperature tracking
- ❤️ **Heart Rate** — Live heart rate measurement
- 🩸 **Blood Oxygen (SpO2)** — Continuous blood oxygen saturation monitoring
### 🔔 Smart Alerts & Notifications
- Instant push notifications when vitals exceed safe thresholds
- Customizable alert settings for parents
- Full history log of all health events and alerts
### 🤖 AI-Powered Intelligence
- **Early Prediction** of fever or illness onset before symptoms appear
- **Cry Analysis** to help identify the probable cause of a baby's cry from a short 5-second audio
- **AI Chatbot Assistant** to answer common health-related questions around the clock
### 📅 Health Management
- Vaccination schedule reminders with precise date tracking
- Comprehensive child health record, exportable and shareable with healthcare providers
---
 
## 🏗️ System Architecture
 
```
┌──────────────────────────────────────────────────────────┐
│                     SAGHIRI SYSTEM                       │
├──────────────────────────────────────────────────────────┤
│                                                          │
│   ┌─────────────────┐   Readings    ┌─────────────────┐  │
│   │    Sensors      │ ────────────▶ │   ESP32 MCU     │  │
│   │  - DS18B20      │               │  (WiFi + BT)    │  │
│   │  - MAX30102     │               └────────┬────────┘  │
│   └─────────────────┘                        │           │
│                                         WiFi AP          │
│                                              │           │
│                                              ▼           │
│                                  ┌───────────────────┐   │
│                                  │   Flutter App     │   │
│                                  │  (Mobile Client)  │   │
│                                  └─────────┬─────────┘   │
│                                            │             │
│                            ┌───────────────┼──────────┐  │
│                            ▼               ▼          ▼  │
│                     ┌───────────┐  ┌────────────┐  ┌───┐ │
│                     │ Firebase  │  │Spring Boot │  │ AI│ │
│                     │(Temporary)│  │+ PostgreSQL│  │   │ │
│                     └───────────┘  └────────────┘  └───┘ │
└──────────────────────────────────────────────────────────┘
```
 
> **Note:** Firebase is currently used as a temporary backend solution while Spring Boot integration issues are being resolved.
 
**Data Flow:**
```
Sensors → ESP32 → WiFi Access Point → Flutter Mobile App → Backend / Flask AI
```
 
---
 
## 🛠️ Tech Stack
 
### 📱 Frontend
| Technology | Version |
|-----------|---------|
| Flutter | 3.19.0 |
| Dart | 3.3.0 |
 
### ⚙️ Backend
| Technology | Version |
|-----------|---------|
| Spring Boot | 3.2.0 |
| Java | 21 |
| PostgreSQL | 15 |
 
### ☁️ Temporary Backend (Active)
| Technology | Usage |
|-----------|-------|
| Firebase Authentication | User management & auth |
| Cloud Firestore | Real-time database |
| Firebase Storage | File & media storage |
 
### 🔌 Hardware
| Component | Role |
|-----------|------|
| ESP32 Microcontroller | Central processing unit (WiFi + Bluetooth) |
| DS18B20 Sensor | Body temperature measurement |
| MAX30102 Sensor | Heart rate & SpO2 measurement |
| WiFi Access Point | Communication bridge between device and app |

### 📱 AI
| Component | Technology | Detail |
|-----------|------------|--------|
| Language | Python | 3.11+ |
| API Framework | Flask + Flask-CORS | REST endpoints |
| Deployment | Hugging Face Spaces | abla-t/baby-care-ai-api |
| Fever Predictor | LSTM (Keras) | fever_prediction_model.keras |
| Cry Analyzer | Random Forest (scikit-learn) | cry_model_rf.pkl |
| Feature Extraction | MFCC via librosa | 40 coefficients → 80 features |
| Chatbot | OpenRouter API | openrouter/auto model |

---
 
## ✅ Prerequisites
 
Before getting started, ensure you have the following installed:
 
- [Flutter SDK 3.19.0+](https://docs.flutter.dev/get-started/install)
- [Dart SDK 3.3.0+](https://dart.dev/get-dart)
- [Android Studio](https://developer.android.com/studio) or [VS Code](https://code.visualstudio.com/) with Flutter extension
- A [Firebase](https://firebase.google.com/) account
- Android or iOS device / emulator
---
 
## 🚀 Installation Guide
 
### 1. Clone the Repository
 
```bash
git clone https://github.com/EchoOfCodeX/baby-care-app.git
cd baby-care-app
git checkout firebase
```
 
### 2. Install Dependencies
 
```bash
flutter pub get
```
 
### 3. Configure Firebase
 
1. Go to the [Firebase Console](https://console.firebase.google.com/) and create a new project named **`Saghiri`**
2. Enable the following services:
   - ✅ Authentication
   - ✅ Cloud Firestore
   - ✅ Firebase Storage
3. Add your platform configuration files:
| File | Destination |
|------|-------------|
| `google-services.json` | `android/app/` |
| `GoogleService-Info.plist` | `ios/Runner/` |
 
### 4. Run the Application
 
```bash
flutter run
```
 
> For a specific device:
> ```bash
> flutter run -d <device_id>
> ```
 
---
 
## 🔧 Hardware Setup
 
### Connecting the Smartwatch
 
1. Make sure **Bluetooth** and **Location** permissions are enabled on your phone
2. The smartwatch communicates via **Bluetooth Low Energy (BLE)** using the `flutter_blue_plus` package
3. Open the app and navigate to the **"Connect Device"** section
4. Follow the on-screen instructions to pair your Saghiri smartwatch
5. Once connected, sensor data will begin streaming automatically
### ESP32 Configuration
 
- Flash the provided firmware onto the ESP32 board
- Configure your WiFi credentials in the firmware
- The ESP32 will establish a local WiFi Access Point to communicate with the mobile app
---
 
## 🤖 AI Configuration
 
1. Open the AI configuration file:
```
lib/config/ai_config.dart
```
 
2. Add your API key:
```dart
class AIConfig {
  static const String apiKey = 'YOUR_API_KEY_HERE';
  // ... other configuration
}
```
 
3. Save the file and restart the application:
```bash
flutter run
```
 
> ⚠️ **Security Warning:** Never commit your API key to version control. Use environment variables or a `.env` file and add it to `.gitignore`.
 
---
 
## ⚠️ Known Challenges
 
| Challenge | Current Status | Planned Fix |
|-----------|---------------|-------------|
| Spring Boot ↔ Flutter integration issues | 🔄 Firebase used as a temporary workaround | Full Spring Boot re-integration once connectivity issues are resolved |
| BLE connection stability | 🔄 In progress | Improved connection handling in next release |
 
---
 
## 🗺️ Roadmap
 
- [x] Real-time sensor data streaming via ESP32
- [x] Flutter mobile app with Firebase backend
- [x] Push notification system
- [x] Vaccination reminder feature
- [x] AI Chatbot integration
- [ ] 🔄 Complete Spring Boot backend migration
- [ ] 🔄 Enhanced AI disease prediction model
- [ ] 🔄 Improved notification system with severity levels
- [ ] 🔄 Refined UI/UX with onboarding flow
- [ ] 📅 Multi-child profile support
- [ ] 📅 Doctor sharing & exportable health reports
- [ ] 📅 Standalone smartwatch companion app
---
 
## 👥 Team
 
This project was built with ❤️ by:
 
| Name | Role |
|------|------|
| **Roudaina Boudehane** | Backend |
| **Abla Takouk** | AIL/ML |
| **Salsabil Azil** | Hardware |
| **Amina Khoudas** | Frontend |
| **Douaa Bouchareb** | Frontend |
| **Hadjer Boulenouar** | API Integration |
 
---
 
## 🤝 Contributing
 
Contributions are welcome and greatly appreciated! Here's how to get started:
 
1. Fork the repository
2. Create your feature branch:
   ```bash
   git checkout -b feature/AmazingFeature
   ```
3. Commit your changes:
   ```bash
   git commit -m 'Add some AmazingFeature'
   ```
4. Push to the branch:
   ```bash
   git push origin feature/AmazingFeature
   ```
5. Open a Pull Request
Please ensure your code follows the existing style and includes relevant tests where applicable.
 
---
 
## 📄 License
 
This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.
 
---
 
<div align="center">
Made with ❤️ for every parent who wants the best for their little one.
 
**Saghiri** — *Because every heartbeat matters.* 🍼
 
</div>
