# Firestore Data Structure

This document explains how data is organized in Firestore for the Bizz Tracker app.

## Overview

Firestore is a NoSQL database that stores data in collections and documents. Each user has their own isolated data.

## Data Structure

```
firestore/
└── users/
    └── {userId}/                    # User's unique ID from Firebase Auth
        ├── sales/                   # Collection of sales
        │   └── {saleId}           # Individual sale document
        │       ├── itemName: string
        │       ├── price: number
        │       ├── quantity: number
        │       └── date: string (ISO8601 format)
        │
        └── expenses/                # Collection of expenses
            └── {expenseId}         # Individual expense document
                ├── expenseName: string
                ├── amount: number
                └── date: string (ISO8601 format)
```

## Example Data

### User Document Path
```
users/abc123xyz789/
```

### Sale Document Example
```
users/abc123xyz789/sales/sale001
{
  "itemName": "Coffee",
  "price": 5.50,
  "quantity": 10,
  "date": "2024-01-15T10:30:00.000Z"
}
```

### Expense Document Example
```
users/abc123xyz789/expenses/expense001
{
  "expenseName": "Rent",
  "amount": 500.00,
  "date": "2024-01-01T00:00:00.000Z"
}
```

## Key Features

### 1. User Isolation
- Each user can only see and modify their own data
- Data is organized under `users/{userId}/`
- Firebase Security Rules enforce this isolation

### 2. Collections
- **sales**: Contains all sales transactions for a user
- **expenses**: Contains all expense transactions for a user

### 3. Document Structure
- Each sale/expense is stored as a separate document
- Documents have auto-generated IDs
- Date is stored as ISO8601 string format

## Offline Persistence

Firestore automatically caches data locally, so the app works offline:
- Data is synced when internet connection is restored
- Users can view and add data even without internet
- Changes are queued and synced automatically

## Security Rules

For development (test mode), Firestore allows all reads/writes. For production, use:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

This ensures:
- Only authenticated users can access data
- Users can only access their own data (matching userId)

## Data Flow

1. **User logs in** → Firebase Auth creates/retrieves user ID
2. **User adds sale/expense** → Data is saved to `users/{userId}/sales` or `users/{userId}/expenses`
3. **App reads data** → Queries user's collections based on their user ID
4. **Data syncs** → Firestore automatically syncs data across devices

## Benefits of This Structure

- **Scalable**: Each user's data is separate, easy to scale
- **Secure**: Users can't access other users' data
- **Organized**: Clear hierarchy makes data easy to query
- **Offline Support**: Firestore handles offline sync automatically

