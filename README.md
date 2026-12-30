# khep (খ্যাপ)

**khep (খ্যাপ)** is an offline-first Flutter tuition management and payment tracker built for private tutors.

## Features
- **Student Management:** Add, edit, search, archive/activate, and long-press to edit or delete students from the Home screen.
- **Financial Ledger:** Classes taken, fees earned, and payments received are tracked separately. Outstanding balance and advance credit are always calculated from transactions.
- **Billing Cycles:** Configurable class-based billing cycles (default 12 classes). Unpaid balances carry over across calendar months without resetting class counts.
- **Rate History Protection:** Updating a student's fee per class only affects future classes.
- **Record Class:** Interactive monthly calendar, Samsung-style digital time picker (swipe wheels or tap to type), duration chips, subject, and notes.
- **Record Payment:** Partial payments, full settlements, advance credit tracking, payment methods (Cash, bKash, Nagad, Bank, Other), and payment reversals.
- **History & Reports:** Monthly class logs, payment logs, and live financial overview with a custom-painted donut chart.
- **Settings & Backup:** Editable cycle length, cycle policy, currency selector, daily reminders toggle, WhatsApp payment template, JSON backup/restore, and Google Drive backup option.

## Project Structure
```plaintext
lib/
├── core/
│   ├── ledger_controller.dart
│   ├── ledger_models.dart
│   └── ledger_scope.dart
├── pages/
│   ├── home_page.dart
│   ├── student_profile_page.dart
│   ├── record_class_page.dart
│   ├── record_payment_page.dart
│   ├── history_reports_page.dart
│   └── settings_page.dart
├── theme/
│   └── app_theme.dart
├── widgets/
│   └── wave_header.dart
└── main.dart
```

## Quick Start
```bash
flutter pub get
flutter test
flutter run
flutter build apk --release
```
