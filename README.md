# Expense Tracker - Flutter SMS Transaction Analyzer

A comprehensive Flutter application that reads SMS messages to automatically track and analyze financial transactions. The app intelligently categorizes expenses as debits or credits, provides spending insights, and allows budget management.

## Features

### 🎯 Core Features
- **Automatic SMS Reading**: Reads banking SMS messages to extract transaction details
- **Smart Transaction Analysis**: Automatically determines if a transaction is a debit (expense) or credit (income)
- **Transaction Categorization**: Auto-categorizes transactions into predefined categories (Food, Shopping, Transportation, etc.)
- **Manual Entry**: Add transactions manually when needed
- **Edit Transactions**: Full editing capability for all transactions
- **Local Storage**: All data stored securely on device using SQLite

### 📊 Analytics
- **Dashboard Overview**: Quick view of total spending, income, and balance
- **Category Breakdown**: Pie charts and detailed breakdown of spending by category
- **Time-based Analysis**: View analytics by week, month, or year
- **Visual Charts**: Beautiful charts powered by fl_chart

### 💰 Budget Management
- **Create Budgets**: Set budgets for specific categories
- **Multiple Periods**: Weekly, monthly, quarterly, or yearly budgets
- **Budget Tracking**: Real-time tracking of budget usage with progress indicators
- **Over-budget Alerts**: Visual indicators when spending exceeds budget

### ✨ Additional Features
- **Dark Mode Support**: Automatic theme switching based on system preference
- **Swipe Actions**: Swipe to edit or delete transactions
- **Pull to Refresh**: Refresh data across all screens
- **Material Design 3**: Modern and beautiful UI using Material 3 design principles

## Screenshots

The app includes:
- **Dashboard**: Overview of finances with summary cards
- **Transactions List**: Detailed list of all transactions with filters
- **Analytics Screen**: Visual representation of spending patterns
- **Budget Management**: Create and track budgets

## Technologies Used

- **Flutter**: Cross-platform mobile development framework
- **Provider**: State management
- **SQLite**: Local database storage
- **Telephony**: SMS reading capability
- **fl_chart**: Beautiful charts and graphs
- **Permission Handler**: Runtime permissions management

## Installation

### Prerequisites
- Flutter SDK (>=3.0.0)
- Android Studio or VS Code
- Android device or emulator (API level 21+)

### Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd flutter-expense-calc
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## Permissions

The app requires the following Android permissions:
- `READ_SMS`: To read transaction messages
- `RECEIVE_SMS`: To receive new transaction messages in real-time
- `SEND_SMS`: Required by telephony package (not actively used)

These permissions are requested at runtime when you first sync transactions from SMS.

## Usage Guide

### First Time Setup

1. **Launch the app** - You'll see an empty dashboard
2. **Grant Permissions** - Tap "Sync from SMS" and grant SMS permissions
3. **Sync Transactions** - The app will automatically read and parse banking SMS messages
4. **Review & Edit** - Review auto-categorized transactions and edit if needed

### Adding Manual Transactions

1. Go to the **Transactions** tab
2. Tap the **+** floating action button
3. Fill in the details:
   - Type (Expense/Income)
   - Title
   - Amount
   - Category
   - Date
   - Description (optional)
4. Tap **Save Transaction**

### Editing Transactions

#### Method 1: Swipe Action
- In the Transactions list, swipe left on any transaction
- Tap **Edit** to modify or **Delete** to remove

#### Method 2: Tap to Edit
- Tap on any transaction to open the edit screen
- Make changes and save

### Creating Budgets

1. Go to the **Budgets** tab
2. Tap the **+** icon in the app bar
3. Select:
   - Category
   - Budget amount
   - Period (Weekly/Monthly/Quarterly/Yearly)
   - Start date
4. Tap **Create Budget**

The app will automatically track spending against your budgets and show:
- Current spending vs budget
- Percentage used
- Remaining amount or over-budget amount

### Viewing Analytics

1. Go to the **Analytics** tab
2. Use the calendar icon to select period:
   - This Week
   - This Month
   - This Year
3. View:
   - Total spending for the period
   - Pie chart of spending by category
   - Detailed category breakdown with percentages

## Transaction Parser

The app includes a smart SMS parser that:

### Detects Transaction Type
- **Debits**: Keywords like "debited", "paid", "withdrawn", "spent"
- **Credits**: Keywords like "credited", "received", "deposit", "refund"

### Extracts Amount
- Handles multiple formats: Rs.1,234.56, INR 1234, ₹1234, AED 1234, DHS 1234
- Supports both Indian (INR/Rs/₹) and UAE (AED/DHS) currencies
- Parses common banking SMS patterns

### Auto-categorizes Transactions
Based on merchant names and keywords:
- **Food & Dining**: Swiggy, Zomato, restaurants
- **Shopping**: Amazon, Flipkart, Myntra, Noon, Carrefour, Lulu
- **Transportation**: Uber, Ola, Careem, ADNOC, ENOC, Salik, RTA
- **Bills & Utilities**: Electricity, internet, mobile, DEWA, SEWA, Etisalat, DU
- **Entertainment**: Netflix, Prime, Spotify
- **Healthcare**: Pharmacies, hospitals
- **Groceries**: BigBasket, DMart, InstaShop
- And more...

## Supported Banks

The app recognizes SMS from major banks and payment services in India and UAE:

### Indian Banks
- All major banks (HDFC, ICICI, SBI, Axis, Kotak, PNB, BOB, Canara, etc.)
- Payment apps (Paytm, GPay, PhonePe, Amazon Pay)
- Card networks (Visa, Mastercard)
- UPI transactions

### UAE Banks
- **Mashreq Bank** (Mashreq, MashreqBank)
- **Emirates NBD** (NBD, ENBDBANK, Emirates)
- **RAK Bank** (RAK, RAKBANK, RAKBK)
- Card networks (Visa, Mastercard)

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/                      # Data models
│   ├── transaction_model.dart
│   ├── category_model.dart
│   └── budget_model.dart
├── services/                    # Business logic
│   ├── database_helper.dart
│   ├── sms_service.dart
│   └── transaction_parser.dart
├── providers/                   # State management
│   └── transaction_provider.dart
├── screens/                     # UI screens
│   ├── home_screen.dart
│   ├── transactions_screen.dart
│   ├── add_transaction_screen.dart
│   ├── edit_transaction_screen.dart
│   ├── analytics_screen.dart
│   ├── budgets_screen.dart
│   └── add_budget_screen.dart
└── widgets/                     # Reusable widgets
```

## Data Models

### Transaction
- ID, Title, Amount, Type (debit/credit)
- Category, Date, Description
- Original SMS message
- Manual/Auto flag

### Category
- Name, Icon, Color
- 12 default categories included

### Budget
- Category, Amount
- Start date, End date
- Active status

## Database Schema

The app uses SQLite with three main tables:
- `transactions` - All financial transactions
- `categories` - Spending categories
- `budgets` - Budget definitions

## Future Enhancements

Potential features for future versions:
- Export transactions to CSV/Excel
- Recurring transactions
- Multiple accounts support
- Cloud backup and sync
- Advanced filtering and search
- Expense splitting
- Bill reminders
- Financial goals tracking

## Privacy & Security

- **Local Storage Only**: All data is stored locally on your device
- **No Internet Required**: App works completely offline
- **No Data Collection**: No analytics or tracking
- **SMS Privacy**: Only banking SMS messages are processed

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available under the MIT License.

## Support

For issues, questions, or suggestions, please open an issue on GitHub.

## Acknowledgments

- Built with Flutter
- Icons from Material Design
- Charts from fl_chart package
- SMS reading via telephony package

---

Made with ❤️ using Flutter
