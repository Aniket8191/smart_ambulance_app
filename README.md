# Smart Ambulance System 🚑💨

A real-time emergency response system built with **Flutter** and **Firebase** that tracks live ambulance locations and updates active route paths dynamically to assist traffic monitoring and authority coordination.

---

## 🚀 Features
* **Dual Role Selection:** Separate real-time dashboards for Ambulance Drivers and Police Authorities.
* **Mission Preparation:** Driver setup panel supporting custom emergency levels (Low, Medium, Critical) and contact configurations.
* **Live Hospital Search:** Integrates Google Places Text Search API to locate destination hospitals dynamically.
* **Real-time Tracking Streaming:** Pushes active location geo-coordinates live to Cloud Firestore streams every 3 seconds.
* **Dynamic Route Mapping:** Draws high-visibility, color-coded polylines on the Police Map view using Google Directions API based on mission severity.

---

## 🛠️ Tech Stack & Architecture
* **Frontend:** Flutter & Dart (Material 3 Theme)
* **Backend Cloud Database:** Google Cloud Platform (GCP) & Firebase Cloud Firestore
* **Maps Integration:** `Maps_flutter`, `flutter_polyline_points`, Geolocator GPS Tracking
* **HTTP Client:** For secure REST operations with Google Web Services

---

## 🔒 Security Notice
This repository handles API keys securely using environmental assets (`flutter_dotenv`). Actual Google Web Service and Maps API tokens are stored locally in a hidden `.env` layout configuration and are excluded from the public code tracking system.

---

## 🔧 How to Run the App Locally

To test this project on your local machine, follow these steps:

1. Clone the repository:
   ```bash
   git clone [https://github.com/YOUR_USERNAME/smart_ambulance_app.git](https://github.com/YOUR_USERNAME/smart_ambulance_app.git)