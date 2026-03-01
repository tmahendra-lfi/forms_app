# Enterprise Forms App 🗂️

A complete Flutter application demonstrating real Firebase Authentication and local SQLite storage, with two comprehensive forms covering **every major Flutter form field type**.

---

## 🔥 Firebase Setup (Required — 5 minutes)

### Step 1 — Create a Firebase project
1. Go to https://console.firebase.google.com
2. Click **Add Project** → Name it (e.g. "EnterpriseFormsApp") → Create
3. In the left sidebar, click **Authentication** → **Get Started**
4. Click **Email/Password** → **Enable** → Save

### Step 2 — Install FlutterFire CLI
```bash
dart pub global activate flutterfire_cli
```

### Step 3 — Connect your app to Firebase
```bash
# Run this from inside the project folder
flutterfire configure
```
Select your Firebase project when prompted. This generates `lib/firebase_options.dart` automatically.

### Step 4 — Update main.dart
Open `lib/main.dart` and make these two changes:

```dart
// Add this import at the top:
import 'firebase_options.dart';

// Replace the try/catch block with:
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### Step 5 — Run the app
```bash
flutter pub get
flutter run
```

---

## 📱 App Features

### Authentication (Firebase)
- Register with name, email, password
- Login with email, password  
- Real Firebase user accounts
- Auto-login on app restart
- Logout with confirmation dialog

### Form 1 — Employee Information (3 steps)
Demonstrates every input type:

| Field Type | Example |
|---|---|
| Text field | Full name, address |
| Email field | Work email with validation |
| Phone field | Phone number with format check |
| Number field | Age with range validation |
| Dropdown | Department, Employment type |
| Date picker | Date of birth, Joining date |
| Radio buttons | Gender selection |
| Switch toggle | Remote worker, Health insurance |
| Multi-select chips | Skills selection |

### Form 2 — Leave Request  
Demonstrates remaining field types:

| Field Type | Example |
|---|---|
| Dropdown | Leave type (7 options) |
| Date range | From date / To date |
| Auto-calculation | Total days computed live |
| Radio buttons | Full day / Half day |
| Textarea | Reason (multi-line, min length) |
| Textarea | Emergency contact |
| Slider | Urgency level 1–5 |
| Checkboxes | Pre-leave checklist (3 items) |

### Data Storage (SQLite)
- All submissions saved locally using sqflite
- View all past submissions
- Delete individual records
- Data persists across app restarts

---

## 📂 Architecture

```
lib/
├── main.dart
├── core/
│   ├── constants/       AppColors, AppDimensions
│   ├── router/          GoRouter + auth guards
│   ├── theme/           Full Material 3 theme
│   └── utils/           Validators, Extensions
├── features/
│   ├── auth/
│   │   ├── domain/      UserEntity, AuthRepository
│   │   ├── data/        Firebase AuthRepositoryImpl
│   │   └── presentation/ AuthNotifier, LoginPage, RegisterPage
│   └── forms/
│       ├── domain/      EmployeeInfoEntity, LeaveRequestEntity
│       ├── data/        SQLite FormsLocalDatasource
│       └── presentation/ Notifiers, Forms, History pages
└── shared/widgets/      AppButton, AppField, FormSection,
                         LabeledDropdown, DatePickerField,
                         StatusChip
```

---

## ✅ Form Validation Rules

### Employee Info
- Name: min 2 characters
- Email: regex pattern check
- Phone: 7–15 digits, allows + and spaces
- Age: numeric, must be 18–70
- Pincode: exactly 6 digits
- Department, Employment Type: must select
- Dates: must pick from calendar

### Leave Request
- Leave type: must select
- From/To dates: must be future, To ≥ From
- Reason: min 10 characters
- Urgency: slider 1–5 (always valid)

---

## 🗄️ SQLite Schema

### employee_info table
```sql
id, user_id, full_name, email, phone, address, city, pincode,
age, department, designation, employment_type, gender,
date_of_birth, joining_date, is_remote_worker, has_health_ins,
skills, created_at
```

### leave_request table
```sql
id, user_id, employee_name, leave_type, from_date, to_date,
half_day, reason, contact_during_leave, urgency_level,
handover_completed, notified_manager, backup_assigned,
status, submitted_at
```
