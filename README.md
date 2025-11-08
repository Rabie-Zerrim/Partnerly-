# 🤝 Partnerly

**Partnerly** is a modern Flutter application for managing business partnerships with verification tracking, automated reminders, and comprehensive analytics.

![Flutter](https://img.shields.io/badge/Flutter-3.35.5-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.9.2-0175C2?logo=dart)
![License](https://img.shields.io/badge/license-MIT-green)

## 📱 Overview

Partnerly streamlines the management of business partnerships by providing:
- **Real-time Status Tracking**: Monitor partnership statuses (Active, Pending Verification, Rejected)
- **Automated Reminders**: Get notified about pending verifications, upcoming expirations, and daily reviews
- **Verification System**: Badge and verification indicators for trusted partnerships
- **Analytics Dashboard**: Visualize partnership data with interactive charts
- **Smart Archiving**: Automatically archive expired partnerships
- **Date Validation**: Prevent backdating partnerships to maintain data integrity

## ✨ Key Features

### 🏢 Company Management
- Add and manage company profiles
- Track verification status with visual badges
- Industry categorization
- Partnership counting per company

### 📄 Partnership Tracking
- Create and edit partnerships with expiry dates
- Multiple status types (Active, Pending, Rejected)
- Automatic archiving of expired partnerships
- Date validation prevents past dates when editing

### 🔔 Smart Notifications
- **Pending Verification Reminders**: 7-day notifications for partnerships awaiting verification
- **Expiry Alerts**: 30-day warnings before partnership expiration
- **Daily Review Reminders**: Morning notifications at 9 AM for pending items
- **Test Mode**: Instant notification testing for demonstrations

### 📊 Analytics Dashboard
- Total partnerships overview
- Active vs. archived comparison
- Industry distribution charts
- Status breakdown visualization
- Historical trends (7-day and 30-day views)

### 🎨 Modern UI
- Material Design 3
- Responsive layouts
- Color-coded status indicators
- Smooth animations and transitions
- Dark/light theme support

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.35.5 or higher
- Dart SDK 3.9.2 or higher
- Android Studio / VS Code with Flutter extensions
- Android Emulator or physical device

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/Rabie-Zerrim/Partnerly-.git
   cd Partnerly-
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  shared_preferences: ^2.3.3      # Local data persistence
  flutter_local_notifications: ^18.0.1  # Push notifications
  timezone: ^0.9.4                # Timezone handling
  fl_chart: ^0.69.2               # Data visualization
  intl: ^0.19.0                   # Internationalization
```

## 🏗️ Project Structure

```
lib/
├── main.dart                    # App entry point & partnerships list
├── models/
│   ├── company.dart            # Company data model
│   └── partnership.dart        # Partnership data model
├── service/
│   ├── notification_service.dart  # Notification management
│   └── storage_helper.dart     # Local storage operations
├── views/
│   ├── company_list.dart       # Company management screen
│   ├── partnership_form.dart   # Create/edit partnerships
│   ├── partnership_details.dart # Partnership details view
│   ├── analytics_dashboard.dart # Analytics & charts
│   └── settings_page.dart      # App settings & test tools
├── widgets/
│   ├── bottom_nav.dart         # Bottom navigation bar
│   ├── top_bar.dart            # App bar component
│   ├── user_card.dart          # User profile card
│   └── partnership_card.dart   # Partnership list item
└── assets/
    └── images/
        ├── badge.png           # Gold verification badge
        └── verified.png        # Green checkmark icon
```

## 🎯 Usage Guide

### Managing Companies

1. Navigate to the **Companies** tab
2. Tap the **+** button to add a new company
3. Fill in company details (name, industry, contact)
4. Save and set verification status

### Creating Partnerships

1. Go to the **Partnerships** tab
2. Tap **Add Partnership**
3. Select a company
4. Set the expiry date
5. Choose initial status
6. Save to create

### Testing Notifications

Perfect for demonstrations or testing:

1. Open **Settings** tab
2. Scroll to **🎓 Test Scheduled Reminders**
3. Use the test buttons:
   - **Test Pending Reminder**: Simulates 7-day pending notification
   - **Test Expiry Alert**: Simulates 30-day expiration warning
   - **Test Daily Review**: Simulates 9 AM daily reminder

### Viewing Analytics

1. Navigate to **Analytics** tab
2. View partnership statistics
3. Analyze industry distribution
4. Track active vs. archived trends
5. Review status breakdowns

## 🔒 Data Validation

### Date Validation
- **New Partnerships**: Can set any future date
- **Editing Partnerships**: Cannot backdate to past dates
- **Timezone Buffer**: 1-hour tolerance for timezone differences
- **Error Feedback**: Clear messages when validation fails

### Auto-Archive
- Expired partnerships automatically archived on app launch
- Previous status preserved
- Keeps main view clean and focused

## 📸 Screenshots

### Companies Management
<img src="assets/screenshots/companies.png" width="300" alt="Companies Screen">

Manage your business partnerships with verification badges and status indicators.

---

### Analytics Dashboard
<img src="assets/screenshots/analytics 1.png" width="300" alt="Analytics Overview"> <img src="assets/screenshots/analytics 2.png" width="300" alt="Analytics Details">

Comprehensive analytics with interactive charts showing partnership distribution, status breakdown, and trends.

---

### Settings & Testing
<img src="assets/screenshots/settings1.png" width="300" alt="Settings Screen"> <img src="assets/screenshots/settings 2.png" width="300" alt="Settings Testing">

Test scheduled reminders instantly - perfect for demonstrations and professor reviews.

---

### PDF Export & Additional Features
<img src="assets/screenshots/export pdf.png" width="300" alt="PDF Export"> <img src="assets/screenshots/profanity test.png" width="300" alt="Profanity Filter">
<img width="445" height="856" alt="image" src="https://github.com/user-attachments/assets/b926f3ea-5d48-4b6b-9326-a32fc22050d3" />

Export partnership reports to PDF and built-in profanity filtering for data integrity.

## 🧪 Testing for Professors/Demos

This app includes special testing features for academic demonstrations:

### Quick Testing Mode
The Settings page includes instant notification triggers that bypass time delays:
- No need to change device date/time
- Instant feedback for demonstration purposes
- Uses real partnership data from your app

### Demo Script
1. Show company management and verification badges
2. Create a test partnership with near-expiry date
3. Use test buttons to demonstrate all notification types
4. Show analytics dashboard with visualizations
5. Demonstrate date validation by trying to backdate
6. Show auto-archive by checking expired partnerships

For detailed testing scenarios, see:
- `TEST_REMINDERS_QUICK_GUIDE.md`
- `DATE_VALIDATION_AUTO_ARCHIVE.md`

## 🛠️ Development

### Running Tests
```bash
flutter test
```

### Building for Release

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

### Code Formatting
```bash
flutter format lib/
```

### Analysis
```bash
flutter analyze
```

## 🐛 Known Issues

- None currently! All features tested and working.

## 🗺️ Roadmap

- [ ] Multi-language support
- [ ] Cloud sync with Firebase
- [ ] Export partnerships to PDF/CSV
- [ ] Advanced filtering and search
- [ ] Bulk operations
- [ ] Custom notification schedules
- [ ] Integration with calendar apps
- [ ] Partnership templates

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Rabie Zerrim**
- GitHub: [@Rabie-Zerrim](https://github.com/Rabie-Zerrim)

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Community packages contributors
- Material Design team for design guidelines

## 📞 Support

For support, please open an issue on GitHub or contact the maintainer.

---

**Built with ❤️ using Flutter**
