# Feature Location Guide

## 🔍 Where to Find the New Features

### 1. **Profanity Filter** (Partnership Form)

**Location:** Partnerships Tab → "+" Button → Create Partnership Form

**How it works:**
- When you fill in the "Partner Name" field
- Click the "Create Partnership" button
- If the name contains inappropriate words:
  - ❌ Form submission is blocked
  - 🔴 Red snackbar appears: "Partner name contains inappropriate content. Suggested: [censored version]"
  - You must change the name to proceed
- If the name is clean:
  - ✅ Partnership is created successfully
  - 🟢 Green snackbar: "Partnership created successfully!"

**Visual Indicators:**
- Loading spinner appears in the Partner Name field while checking
- The Create button is disabled during the check

---

### 2. **PDF Export** (Partnership Details)

**Location:** Partnerships Tab → Click any Partnership → Three-dot menu (⋮) → "Export as PDF"

**How it works:**
1. Open any partnership card by tapping on it
2. Look for the three-dot menu icon (⋮) in the top-right corner
3. Tap it to open the menu
4. You'll see these options:
   - Edit Partnership
   - **Export as PDF** ← NEW!
   - Close Partnership
   - Delete Partnership
5. Select "Export as PDF"
6. Choose where to save or share the PDF

**What's in the PDF:**
- Partnership Contract header
- Partner details (name, type, status, contact info)
- Partnership description
- Associated company information (if any)
- Terms and conditions
- Signature fields for both parties
- Page numbers

**Sharing Options:**
- Save to Downloads
- Share via Email
- Send to WhatsApp
- Upload to Google Drive
- Print directly
- Any app that accepts PDFs

---

## 🧪 Testing Instructions

### Test Profanity Filter:

1. **Positive Test (Bad Words):**
   ```
   Partner Name: "Test bad word damn"
   Expected: ❌ Submission blocked, shows censored version
   ```

2. **Negative Test (Clean Words):**
   ```
   Partner Name: "Microsoft Corporation"
   Expected: ✅ Partnership created successfully
   ```

3. **Network Test:**
   - Turn off WiFi
   - Try to create a partnership
   - Expected: Should fail gracefully with error message

### Test PDF Export:

1. **Export Existing Partnership:**
   - Open any partnership
   - Export as PDF
   - Expected: PDF opens with sharing options

2. **Check PDF Content:**
   - Open the saved PDF
   - Verify all partnership details are present
   - Check formatting and layout

3. **Share Test:**
   - Export PDF
   - Try sharing to different apps
   - Expected: PDF should open in chosen app

---

## 📝 Configuration Required

**⚠️ IMPORTANT:** The profanity filter won't work until you add your API key!

### Quick Setup:
1. Go to https://rapidapi.com/apininjas/api/profanity-filter-by-api-ninjas
2. Sign up (free tier available)
3. Get your API key
4. Open `lib/service/profanity_filter_service.dart`
5. Replace `YOUR_RAPIDAPI_KEY_HERE` with your actual key
6. Hot reload the app (press `r` in terminal or save a file)

---

## 🎯 Feature Files

### Profanity Filter:
- **Service:** `lib/service/profanity_filter_service.dart`
- **Integration:** `lib/views/partnership_form.dart` (lines 4, 27, 108-133)

### PDF Export:
- **Service:** `lib/service/pdf_service.dart`
- **Integration:** `lib/views/partnership_details.dart` (lines 6, 94, 102, 405-434)

---

## 🐛 Troubleshooting

### "Bad words check doesn't work"
✓ Did you add your RapidAPI key?
✓ Is your internet connected?
✓ Check console for error messages
✓ Verify API subscription is active

### "PDF export doesn't exist"
✓ Are you looking in partnership details (not the list)?
✓ Did you tap the three-dot menu (⋮)?
✓ Look for "Export as PDF" option in the menu
✓ If missing, hot reload the app

### "PDF is blank or has errors"
✓ Check that partnership has required data
✓ Verify storage permissions on device
✓ Try with a different partnership

---

## 📱 Visual Guide

```
App Structure:
├── Partnerships Tab
│   ├── Partnership List
│   │   ├── Partnership Card (tap to open)
│   │   └── + Button → Partnership Form ← [PROFANITY FILTER HERE]
│   │       ├── Partner Name field
│   │       ├── Partner Type dropdown
│   │       ├── Description
│   │       └── Create Button (validates name)
│   │
│   └── Partnership Details (when card is tapped)
│       ├── Top Bar
│       │   └── Three-dot menu (⋮) ← [PDF EXPORT HERE]
│       │       ├── Edit Partnership
│       │       ├── Export as PDF ← NEW!
│       │       ├── Close Partnership
│       │       └── Delete Partnership
│       ├── Partnership Info Card
│       └── Associated Companies Card
│
├── Companies Tab
├── Analytics Tab
└── Profile Tab
```

---

## ✅ Success Indicators

**Profanity Filter Working:**
- Loading spinner appears briefly when submitting
- Inappropriate names are rejected
- Clean names are accepted
- Error messages are clear and helpful

**PDF Export Working:**
- Menu option "Export as PDF" is visible
- PDF generates without errors
- Sharing dialog appears
- PDF contains correct partnership data

---

For complete documentation, see:
- **SETUP.md** - Quick setup guide
- **API_INTEGRATION.md** - Full API documentation
