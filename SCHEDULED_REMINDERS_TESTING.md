# 🔔 Testing Scheduled Reminders - Complete Guide

## Overview
The Best Jobs app has 3 types of scheduled notifications that trigger automatically based on time and conditions:

1. **Pending Partnership Reminder** - 7 days after status becomes "Pending"
2. **Expiry Alert** - 30 days before partnership expires (1 year from start date)
3. **Daily Review Reminder** - Every day at 9:00 AM to review pending partnerships

---

## ⚠️ Important Note About Time-Based Testing

**Real-time testing** of these features would require waiting days/weeks, which isn't practical. Here are your options:

### Option 1: Change Device Date/Time (RECOMMENDED for testing)
This is the fastest way to test scheduled notifications without waiting.

### Option 2: Reduce Timer Durations in Code (for development)
Temporarily change the code to use shorter intervals (e.g., 1 minute instead of 7 days).

### Option 3: Wait for Real Time (for production verification)
Actually wait the full duration to verify in production.

---

## 📱 Method 1: Change Device Date/Time (Fastest)

### A. Testing Pending Partnership Reminder (7-Day Reminder)

#### Step 1: Create a Pending Partnership
```
1. Open Best Jobs app
2. Go to "Partnerships" tab
3. Tap purple "Add Partnership" FAB
4. Fill in form:
   - Partner Name: "Test Pending Reminder"
   - Type: "Enterprise"
   - Start Date: Select TODAY's date
   - Status: "Pending"
   - Description: "Testing the 7-day reminder notification system"
5. Tap "Submit"
6. ✓ VERIFY: Partnership created notification appears
7. Note the current date and time
```

#### Step 2: Fast-Forward Device Time
```
Android Emulator:
1. Open emulator Settings (not app settings)
2. Go to System → Date & time
3. Toggle OFF "Use network-provided time"
4. Toggle OFF "Use network-provided time zone"
5. Tap "Set date"
6. Change date to 7 days in the future (e.g., if today is Nov 8, set to Nov 15)
7. Tap "OK"
8. Tap "Set time" 
9. Set time to current time or slightly ahead
10. Return to home screen

Physical Android Device:
1. Go to device Settings
2. System → Date & time
3. Disable "Automatic date & time"
4. Disable "Automatic time zone"
5. Manually set date 7 days forward
6. Return to home screen
```

#### Step 3: Trigger the Notification
```
1. Open Best Jobs app again (this triggers the check)
2. Wait 10-30 seconds
3. Pull down notification shade
4. ✓ VERIFY: You should see notification:
   "Pending Partnership Reminder"
   "Follow up on: Test Pending Reminder"
5. Tap the notification
6. ✓ VERIFY: Opens app to partnership details
```

#### Step 4: Reset Device Time
```
1. Go back to device Settings → Date & time
2. Enable "Use network-provided time" (or "Automatic date & time")
3. Time will reset to current real time
```

---

### B. Testing Expiry Alert (30-Day Warning)

#### Step 1: Create a Partnership That Will Expire Soon
```
1. Open Best Jobs app
2. Go to "Partnerships" tab
3. Tap "Add Partnership" FAB
4. Fill in form:
   - Partner Name: "Test Expiry Alert"
   - Type: "Educational Institution"
   - Start Date: Select a date from 11 months ago
     (e.g., if today is Nov 8, 2025, select Dec 8, 2024)
     This means it will expire in ~30 days (1 year = Dec 8, 2025)
   - Status: "Active"
   - Description: "Testing the 30-day expiry notification system"
5. Tap "Submit"
6. ✓ VERIFY: Partnership shows "Active" status
```

#### Step 2: Check Expiry Calculation
```
1. In partnerships list, look at "Test Expiry Alert"
2. Calculate: Start Date + 365 days = Expiry Date
3. Example: Dec 8, 2024 + 365 = Dec 8, 2025
4. 30 days before Dec 8, 2025 = Nov 8, 2025 (today!)
5. If the partnership is already within 30 days of expiry, it should show warning
```

#### Step 3: Trigger Expiry Notification
```
Option A - If already within 30 days:
1. Just open the app
2. Pull down notification shade
3. ✓ VERIFY: Notification appears:
   "Partnership Expiring Soon"
   "Test Expiry Alert expires in X days"

Option B - If not yet within 30 days:
1. Change device date to 30 days before expiry
2. Open app
3. Wait 10-30 seconds
4. Check notification shade
5. ✓ VERIFY: Expiry alert notification received
```

#### Step 4: Visual Indicator
```
1. In Partnerships tab
2. Find "Test Expiry Alert" card
3. ✓ VERIFY: Card shows "Expires in X days" warning
4. ✓ VERIFY: May have red/orange indicator for expiring status
```

---

### C. Testing Daily Review Reminder (9 AM Daily)

#### Step 1: Enable Notifications
```
1. Open Best Jobs app
2. Go to "Settings" tab
3. Scroll to "Notifications" section
4. ✓ VERIFY: "Enable Notifications" toggle is ON
5. If OFF, turn it ON
```

#### Step 2: Ensure You Have Pending Partnerships
```
1. Go to "Partnerships" tab
2. Check if any partnerships have "Pending" status
3. If none, create one:
   - Partner Name: "Test Daily Review"
   - Status: "Pending"
   - Fill other required fields
4. ✓ VERIFY: At least 1 pending partnership exists
```

#### Step 3: Fast-Forward to 9 AM Next Day
```
Android Emulator/Device:
1. Go to Settings → Date & time
2. Disable automatic time
3. Set date to TOMORROW
4. Set time to 8:59 AM
5. Return to home screen
6. Wait 1 minute for clock to hit 9:00 AM
   (Or manually set to 9:00 AM)
```

#### Step 4: Trigger Daily Reminder
```
1. At 9:00 AM, open Best Jobs app
2. Or wait a few seconds after 9:00 AM
3. Pull down notification shade
4. ✓ VERIFY: Notification appears:
   "Daily Partnership Review"
   "You have X pending partnerships to review"
5. Tap notification
6. ✓ VERIFY: Opens app filtered to pending partnerships
```

#### Step 5: Test Next Day
```
1. Fast-forward device to 9:00 AM the following day
2. ✓ VERIFY: Another daily reminder appears
3. This confirms it repeats daily
```

---

## 🛠️ Method 2: Modify Code for Quick Testing (Developer Mode)

If you want to test without changing device time, temporarily modify the notification service.

### Step 1: Open Notification Service File
```
File: lib/service/notification_service.dart
```

### Step 2: Find schedulePendingReminder Method
```dart
// Original code (7 days):
Future<void> schedulePendingReminder(Partnership partnership) async {
  final scheduledDate = partnership.startDate.add(Duration(days: 7));
  // ...
}
```

### Step 3: Change to 1 Minute for Testing
```dart
// Modified for testing (1 minute):
Future<void> schedulePendingReminder(Partnership partnership) async {
  final scheduledDate = DateTime.now().add(Duration(minutes: 1)); // Changed!
  // ...
}
```

### Step 4: Test Immediately
```
1. Save the file
2. Hot reload: Press 'r' in terminal or tap hot reload button
3. Create a new pending partnership
4. Wait 1 minute
5. ✓ VERIFY: Notification appears after 1 minute instead of 7 days
```

### Step 5: Similarly Modify Other Reminders
```dart
// Daily reminder (change from 24 hours to 2 minutes):
const Duration interval = Duration(minutes: 2); // was Duration(days: 1)

// Expiry alert (change from 30 days to 2 minutes):
final alertDate = partnership.expiryDate.subtract(Duration(minutes: 2)); // was days: 30
```

### Step 6: Restore Original Values After Testing
```
⚠️ IMPORTANT: Change values back to production settings:
- Pending reminder: Duration(days: 7)
- Daily reminder: Duration(days: 1)
- Expiry alert: Duration(days: 30)
```

---

## 📋 Verification Checklist

### Pending Partnership Reminder:
- [ ] Notification appears 7 days after partnership status set to "Pending"
- [ ] Notification title: "Pending Partnership Reminder"
- [ ] Notification body mentions partnership name
- [ ] Tapping notification opens partnership details
- [ ] Sound/vibration plays with notification
- [ ] Notification appears in system tray

### Expiry Alert:
- [ ] Warning appears 30 days before 1-year anniversary
- [ ] Notification title: "Partnership Expiring Soon"
- [ ] Shows days remaining until expiry
- [ ] Visual indicator on partnership card
- [ ] Alert stops after partnership renewed/expired

### Daily Review Reminder:
- [ ] Triggers at 9:00 AM daily
- [ ] Only appears if pending partnerships exist
- [ ] Shows count of pending partnerships
- [ ] Tapping opens partnerships filtered to "Pending"
- [ ] Repeats every day at 9 AM
- [ ] Can be disabled in Settings

---

## 🐛 Troubleshooting

### Problem: Notifications Don't Appear
**Solutions:**
1. Check Settings → Enable Notifications is ON
2. Verify device notification permissions granted
3. Check device Settings → Apps → Best Jobs → Notifications (should be enabled)
4. Try "Test Notification" button in Settings first
5. Restart the app after changing device time
6. Check if Do Not Disturb mode is enabled on device

### Problem: Wrong Notification Time
**Solutions:**
1. Verify device time zone is correct
2. Check if daylight saving time affects calculations
3. Restart app after timezone changes
4. Clear app data and recreate partnerships

### Problem: Duplicate Notifications
**Solutions:**
1. Each partnership schedules its own reminders
2. Use "Clear All Notifications" in Settings to cancel old ones
3. Delete and recreate partnerships if issues persist

### Problem: Notification Doesn't Open App
**Solutions:**
1. Check notification payload includes correct action
2. Verify app handles notification tap events
3. Test with "Test Notification" first to confirm tap handling works

---

## 🎯 Recommended Testing Sequence

### Quick Test (5 minutes):
1. Change device date to test pending reminder (fast-forward 7 days)
2. Verify notification appears
3. Reset device time
4. **Result:** Confirmed basic notification scheduling works

### Comprehensive Test (15 minutes):
1. Test pending reminder with date change
2. Create partnership with near-expiry date
3. Verify expiry warning appears
4. Fast-forward to 9 AM for daily reminder
5. Test all three notification types
6. **Result:** All scheduled notifications verified

### Production Verification (ongoing):
1. Leave notifications enabled
2. Create real partnerships
3. Wait for actual reminder times
4. Verify notifications arrive as scheduled
5. **Result:** Long-term reliability confirmed

---

## 📝 Notes for Professor Demo

When demonstrating to your professor:

1. **Explain the Challenge:**
   - "Scheduled reminders work on real-time intervals"
   - "For demo purposes, I'll change device time to simulate waiting"
   
2. **Show the Setup:**
   - Show notification settings enabled
   - Create a pending partnership
   - Explain it would normally wait 7 days
   
3. **Demonstrate Fast-Forward:**
   - "I'll change device date 7 days forward to simulate time passing"
   - Show device settings being changed
   - Return to app
   
4. **Show the Result:**
   - Notification appears in system tray
   - Tap notification to show it opens correct partnership
   - Explain real users would receive this automatically
   
5. **Alternative:**
   - Mention you could modify code to use shorter intervals
   - Show the notification service code
   - Explain production uses proper time intervals

---

## ✅ Expected Behavior Summary

| Notification Type | Trigger Condition | When Scheduled | Action on Tap |
|-------------------|-------------------|----------------|---------------|
| Pending Reminder | Partnership status = Pending | 7 days after start date | Open partnership details |
| Expiry Alert | Partnership near expiry | 30 days before 1-year anniversary | Show expiring partnerships |
| Daily Review | Has pending partnerships | Every day at 9 AM | Filter to pending list |

---

## 🔗 Related Files

- `lib/service/notification_service.dart` - Notification scheduling logic
- `lib/views/settings_page.dart` - Notification settings UI
- `lib/main.dart` - Notification initialization
- `NEW_FEATURES.md` - Feature documentation

---

**Last Updated:** November 8, 2025  
**Version:** 1.0
