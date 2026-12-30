# khep (খ্যাপ)

**khep (খ্যাপ)** is a simple, offline-first tuition management app for private tutors. Track students, classes, payments, dues, and upcoming class reminders — all from your phone.

## What You Can Do

### Manage Students
- Add students with their class, subjects, phone, institution, rate per class, and billing cycle.
- Save each student's **default class time** and **default subject** (Physics, Chemistry, Math, Admission, or a custom subject).
- Search students, edit their details, mark them active/inactive, or delete them.
- See each student's outstanding due, classes taken, and progress at a glance.

### Record Classes
- Pick a date from the monthly calendar, with recorded class days highlighted in green.
- Choose the class time using a familiar clock picker.
- Set duration (1 hour, 1.5 hours, or 2 hours), subject, and optional topics covered.
- Use the student's saved default time and subject to record classes faster.
- **Batch add:** long-press multiple dates on the calendar to record several classes at once.
- **Upcoming reminders:** schedule future classes from the calendar without adding them to the student's due. Reminders appear on the Home screen and student profile until you mark them completed.

### Track Payments & Dues
- Record full or partial payments using Cash, bKash, Nagad, Bank, or other methods.
- Automatically calculate total earned, total received, outstanding due, and advance credit.
- Reverse a payment with a full audit trail — history is never lost.
- Updating a student's rate only affects future classes, so past earnings stay accurate.

### Billing Cycles
- Use a class-based billing cycle (default 12 classes) with configurable cycle length.
- Unpaid balances carry over across months without resetting your class counts.

### History & Reports
- Browse monthly class logs, payment logs, and financial summaries.
- View total earned, collected, and outstanding for each month.

### Backup & Sync
- Works offline; all data is stored on your device.
- Sign in with Google to sync your data securely with Firebase Firestore.
- Automatic background sync at your chosen interval, plus a manual **Sync now** option.
- Export and restore a full JSON backup whenever you want.

### Personalize
- Choose your currency (৳, $, €, ₹, £).
- Toggle daily reminders and customize the WhatsApp payment message template.

## Install

Download the latest APK from the `releases/` folder on the repository and install it on your Android phone.

## Build from Source

```bash
flutter pub get
flutter test
flutter build apk --release
```

To create a versioned release APK:

```bash
./release.sh
```

The release script automatically increments the build number and saves the APK with signing certificate fingerprints in `releases/`.
