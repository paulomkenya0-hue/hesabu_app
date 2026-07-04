# 💰 Hesabu App

Finance app kwa wafanyabiashara wadogo Tanzania — alternative ya QuickBooks iliyoundwa kwa mahitaji ya Tanzania.

---

## ✨ Features

- 📊 **Dashboard** — Muhtasari wa mapato, gharama, na faida
- 🧾 **Ankara (Invoices)** — Tengeneza, tuma, na fuatilia malipo
- 💸 **Gharama (Expenses)** — Rekodi gharama kwa category
- 👥 **Wateja (Customers)** — Simamia wateja na madeni
- 📈 **Ripoti (Reports)** — P&L, trend charts, top customers
- 📄 **PDF Generation** — Ankara za kitaalamu zinazoweza kushirikiwa
- 📱 **M-Pesa Integration** — Lipa moja kwa moja kupitia STK Push

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Mobile | Flutter 3.x |
| State | Riverpod 2.x |
| Navigation | go_router |
| Backend | Firebase (Firestore + Auth) |
| Charts | fl_chart |
| PDF | pdf + printing |
| Payments | M-Pesa Daraja API |

---

## 📁 Project Structure

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/app_colors.dart
│   ├── theme/app_theme.dart
│   └── utils/formatter.dart
├── models/
│   ├── invoice_model.dart
│   ├── expense_model.dart
│   └── customer_model.dart
├── services/
│   ├── invoice_service.dart
│   ├── expense_service.dart
│   ├── customer_service.dart
│   └── pdf_service.dart
└── features/
    ├── dashboard/
    ├── invoices/
    ├── expenses/
    ├── customers/
    ├── reports/
    └── mpesa/
```

---

## 🚀 Jinsi ya Kuanzisha

### 1. Clone project
```bash
git clone https://github.com/YOUR_USERNAME/hesabu_app.git
cd hesabu_app
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Setup Firebase
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase
flutterfire configure
```

### 4. Weka M-Pesa credentials
Fungua `lib/features/mpesa/mpesa_config.dart` na weka:
```dart
static const consumerKey = 'WEKA_HAPA';
static const consumerSecret = 'WEKA_HAPA';
static const passkey = 'WEKA_HAPA';
```

### 5. Uncomment Firebase initialization kwenye `main.dart`

### 6. Run app
```bash
flutter run
```

---

## 🔐 Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    match /businesses/{businessId}/{document=**} {
      allow read, write: if request.auth.uid in
        get(/databases/$(database)/documents/businesses/$(businessId))
          .data.members;
    }
  }
}
```

---

## 💳 M-Pesa Setup

1. Nenda [Safaricom Developer Portal](https://developer.safaricom.co.ke)
2. Create app na upate `Consumer Key` na `Consumer Secret`
3. Pata `Lipa Na M-Pesa Passkey` kwa sandbox
4. Weka `callbackUrl` (tumia ngrok kwa testing)

---

## 📱 Build APK

```bash
flutter build apk --release
```

APK itakuwa: `build/app/outputs/flutter-apk/app-release.apk`

---

## 🇹🇿 Made for Tanzania

- TZS currency by default
- Kiswahili interface
- M-Pesa integration
- TRA compliance fields

---

*Built by Paulo Mkenya — mkenyapaulo-services.netlify.app*
