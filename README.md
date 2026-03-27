# 💸 FreePay

![Platform](https://img.shields.io/badge/Platform-Android-green?logo=android)
![Flutter](https://img.shields.io/badge/Flutter-3.32.0-blue?logo=flutter)
![Network](https://img.shields.io/badge/Network-2G%20Only-orange)
![Status](https://img.shields.io/badge/Status-Active-brightgreen)

A Flutter app for UPI payments via USSD (\*99#), requiring no internet connection — just a 2G signal.

---

## ⚙️ Setup

Users must manually set up their bank account before using the app:

1. Dial `*99#` on your phone
2. Follow the prompts to link your bank account
3. Set your UPI PIN when asked

> This is a one-time setup. The app will not work until this step is completed.

---

## 📶 Network Requirement

- ✅ Works on **2G-supported SIMs**
- ❌ **Does NOT work on Jio** (Jio does not support USSD-based UPI)
- A basic 2G signal is sufficient — no internet or data connection needed

---

## 🧪 Tested On

| Carrier | Numbers Tested | Status           |
| ------- | -------------- | ---------------- |
| Airtel  | Multiple       | ✅ Working       |
| Idea    | 1              | ✅ Working       |
| Jio     | —              | ❌ Not supported |

---

## 📱 Platform

- **Android only**
- iOS is not supported (USSD accessibility services are Android-specific)

---

## 🎬 Demo

https://github.com/manangadwal/freepay/raw/main/assets/1.mp4

https://github.com/manangadwal/freepay/raw/main/assets/2.mp4

---

## � Installation

Because this app uses an Accessibility Service, Android treats it with extra security. Follow these steps carefully:

1. **Pause Play Protect** — Open Play Store → tap your profile icon → Play Protect → tap the settings gear → turn off "Scan apps with Play Protect"
2. **Install the APK** — Download and open the APK file
3. **Allow restricted permission** — Go to Settings → App List → find FreePay → allow the restricted/special permission prompt
4. **Enable Accessibility** — Go to Settings → Accessibility → find FreePay → enable it

> The app uses an AccessibilityService to automate USSD responses. Android flags this by default — these steps are required.

---

## 🚀 Getting Started

**Flutter SDK:** 3.32.0

```bash
flutter pub get
flutter run
```

> Make sure you have completed the `*99#` bank setup on your SIM before testing.
