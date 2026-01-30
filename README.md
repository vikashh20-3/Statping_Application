<div align="center">
  <img src="assets/readme/banner.png" alt="Statping Banner" width="800">

  # Statping
  ### Professional Website & Server Monitoring for Everyone

  [![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)](https://flutter.dev)
  [![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
  [![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://www.android.com)
  [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)

  **Keep your services online. Get notified before your users do.**
</div>

---

## 🚀 Overview

**Statping** is a modern, cross-platform mobile application designed to monitor your websites and services in real-time. Whether you are a developer, a sysadmin, or a curious learner, Statping provides a simple yet powerful way to ensure your digital assets are always up and running.

With a focus on **reliability** and **performance**, Statping runs continuous checks even in the background, making it the perfect companion for anyone who cares about uptime.

---

## ✨ Key Features

<table align="center">
  <tr>
    <td width="50%" valign="top">
      <h3>🌍 Real-Time Monitoring</h3>
      Check your websites at custom intervals. Get instant feedback on status codes, response times, and content keywords.
    </td>
    <td width="50%" valign="top">
      <h3>📊 Deep Analytics</h3>
      Visualize your site's performance with beautiful, interactive charts. Track uptime history, average latency, and success rates.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>🔔 Smart Notifications</h3>
      Receive high-priority alerts with sound and vibration the moment a service goes down. Never miss an incident.
    </td>
    <td width="50%" valign="top">
      <h3>⚙️ Background Persistence</h3>
      Exclusive Android background service ensures monitoring continues even if the app is closed. Reliability where it matters.
    </td>
  </tr>
</table>

---

## 📸 visual Tour

<div align="center">
  <img src="assets/readme/dashboard.png" alt="Dashboard Mockup" width="45%">
  &nbsp;
  <img src="assets/readme/notification.png" alt="Notification Alert" width="45%">
</div>

---

## 🛠️ Tech Stack

Statping is built with the latest industry-standard technologies, making it a great project for freshers to study:

- **Frontend**: [Flutter](https://flutter.dev) & [Dart](https://dart.dev) for a beautiful, responsive UI.
- **State Management**: [Provider](https://pub.dev/packages/provider) for clean and efficient data flow.
- **Networking**: [http](https://pub.dev/packages/http) for reliable site polling.
- **Local Storage**: [Shared Preferences](https://pub.dev/packages/shared_preferences) for persisting your monitors.
- **Charts**: [FL Chart](https://pub.dev/packages/fl_chart) for smooth data visualizations.
- **Native Android**: Kotlin-based Foreground Service for rock-solid background monitoring.

---

## 🛠️ Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed on your machine.
- An Android or iOS device/emulator.

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-username/statping.git
   cd statping
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the app**:
   ```bash
   flutter run
   ```

---

## 🛡️ Reliability & Android Background Support

On Android, Statping uses a **Native Foreground Service**. This is a special type of service that the Android operating system prioritizes, ensuring your monitors keep running even when the app is removed from your "Recent Apps" list.

> [!TIP]
> To ensure the best performance on Android, allow the app to "Ignore Battery Optimizations" when prompted. This prevents the OS from putting the monitoring service to sleep.

---

## 🤝 Contributing

Contributions are welcome! If you're a fresher looking to contribute, feel free to pick up an issue or submit a pull request.

1. Fork the Project.
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`).
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`).
4. Push to the Branch (`git push origin feature/AmazingFeature`).
5. Open a Pull Request.

---

<div align="center">
  Made with ❤️ for the Developer Community
</div>
