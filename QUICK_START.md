# Quick Start Guide

Get your Bizz Tracker app running in 5 minutes!

## Step 1: Install Dependencies

```bash
flutter pub get
```

## Step 2: Set Up Firebase

**Important:** You must complete Firebase setup before running the app. See [FIREBASE_SETUP.md](FIREBASE_SETUP.md) for detailed instructions.

### Minimum Required Steps:

1. Create Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Add Android app with package name: `com.example.bizz_tracker`
3. Download `google-services.json` and place it in `android/app/`
4. Enable Authentication (Email/Password + Google)
5. Enable Firestore Database (test mode)

## Step 3: Run the App

```bash
flutter run
```

## Troubleshooting

### "Default FirebaseApp is not initialized"
- Make sure `google-services.json` is in `android/app/` folder
- Run `flutter clean` and try again

### "Firestore permission denied"
- Make sure Firestore is enabled in Firebase Console
- Check that you're using test mode for development

### "Google Sign-In not working"
- Make sure Google Sign-In is enabled in Firebase Console
- For release builds, you may need to add SHA-1 fingerprint

## Next Steps

- Read [FIREBASE_SETUP.md](FIREBASE_SETUP.md) for complete setup
- Check [FIRESTORE_STRUCTURE.md](FIRESTORE_STRUCTURE.md) to understand data structure
- See [PROFIT_CALCULATION.md](PROFIT_CALCULATION.md) for profit calculation details

## Testing the App

1. **Register a new account** with email/password
2. **Add a sale**: Item name, price, quantity, date
3. **Add an expense**: Expense name, amount, date
4. **View Dashboard**: See total sales, expenses, and profit
5. **Check Reports**: Filter by day/week/month

Enjoy tracking your business! 📊

