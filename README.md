# Bizz Tracker – Simple Sales & Profit Manager

A beginner-friendly Flutter mobile app for tracking sales, expenses, and calculating profit. Built for school projects with clean code structure and comprehensive documentation.

## 📱 Features

- **🔐 Authentication**
  - Email & Password login/registration
  - Google Sign-In support
  - Secure user data isolation

- **📦 Data Management**
  - Add sales with item name, price, quantity, and date
  - Record expenses with name, amount, and date
  - Automatic total calculation for sales
  - Offline support (works without internet)

- **💰 Profit Tracking**
  - Automatic profit calculation (Sales - Expenses)
  - Real-time dashboard updates
  - Visual indicators for profit/loss

- **📊 Reports**
  - View data by Day, Week, or Month
  - Filtered sales and expenses
  - Period-based profit calculation

- **🎨 User Interface**
  - Clean, modern Material Design
  - Simple navigation
  - Beginner-friendly UI

## 🛠 Tech Stack

- **Flutter** (Latest stable version)
- **Firebase Authentication** (Email/Password + Google)
- **Cloud Firestore** (Database with offline persistence)
- **Material Design 3**

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point, Firebase initialization
├── models/                   # Data models
│   ├── sale.dart            # Sale model
│   └── expense.dart         # Expense model
├── services/                 # Firebase services
│   ├── auth_service.dart    # Authentication logic
│   └── firestore_service.dart # Database operations
└── screens/                  # UI screens
    ├── login_screen.dart    # Login/Register screen
    ├── dashboard_screen.dart # Main dashboard
    ├── add_sale_screen.dart  # Add sale form
    ├── add_expense_screen.dart # Add expense form
    └── reports_screen.dart   # Reports with filters
```

## 🚀 Getting Started

### Prerequisites

1. Flutter SDK installed ([Install Flutter](https://docs.flutter.dev/get-started/install))
2. Android Studio or VS Code with Flutter extensions
3. A Firebase account

### Installation Steps

1. **Clone or download this project**

2. **Set up Firebase** (See [FIREBASE_SETUP.md](FIREBASE_SETUP.md) for detailed instructions)
   - Create a Firebase project
   - Add Android/iOS apps
   - Enable Authentication (Email/Password + Google)
   - Enable Firestore Database
   - Download configuration files

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 📚 Documentation

- **[FIREBASE_SETUP.md](FIREBASE_SETUP.md)** - Complete Firebase setup guide
- **[FIRESTORE_STRUCTURE.md](FIRESTORE_STRUCTURE.md)** - Database structure explanation
- **[PROFIT_CALCULATION.md](PROFIT_CALCULATION.md)** - How profit is calculated

## 🎯 Key Concepts for Beginners

### Authentication Flow
1. User opens app → Sees Login screen
2. User registers/logs in → Firebase creates user account
3. User authenticated → App shows Dashboard

### Data Flow
1. User adds sale/expense → Data saved to Firestore
2. Firestore updates → App automatically refreshes (StreamBuilder)
3. Dashboard recalculates → Shows updated totals and profit

### Profit Calculation
- **Total Sales** = Sum of all (Price × Quantity)
- **Total Expenses** = Sum of all expense amounts
- **Net Profit** = Total Sales - Total Expenses

## 🔒 Security

- Each user can only see their own data
- Data is isolated per user ID
- Firebase Security Rules enforce data access

## 📱 Screens

1. **Login Screen**: Sign in or register with email/password or Google
2. **Dashboard**: Overview of sales, expenses, and profit
3. **Add Sale**: Form to add a new sale transaction
4. **Add Expense**: Form to add a new expense
5. **Reports**: View filtered data by day/week/month

## 🎓 Learning Resources

This project is designed for beginners with:
- Extensive code comments
- Simple, clean structure
- No complex animations or advanced features
- Well-organized folder structure

## 📝 Notes

- The app works offline (Firestore offline persistence enabled)
- All calculations are done in real-time
- Data syncs automatically when internet is available
- No backend server required (Firebase handles everything)

## 🤝 Contributing

This is a school project. Feel free to use it as a learning resource!

## 📄 License

This project is created for educational purposes.

---

**Built with ❤️ for students learning Flutter and Firebase**
