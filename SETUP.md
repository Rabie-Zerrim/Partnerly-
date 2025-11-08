# Quick Setup Guide

## ⚠️ IMPORTANT: Configure Your API Key

The profanity filter feature requires a RapidAPI key to work. Follow these steps:

### Step 1: Get Your API Key
1. Go to https://rapidapi.com/apininjas/api/profanity-filter-by-api-ninjas
2. Sign up or log in
3. Click "Subscribe to Test" (free tier available)
4. Copy your API key from the "X-RapidAPI-Key" header

### Step 2: Add Your API Key
Open `lib/service/profanity_filter_service.dart` and replace line 6:

```dart
static const String _apiKey = 'YOUR_RAPIDAPI_KEY_HERE'; // Replace with your actual API key
```

With your actual key:

```dart
static const String _apiKey = 'abc123your-actual-api-key-here'; // Replace with your actual API key
```

### Step 3: Test the Features

#### Test Profanity Filter:
1. Open the app
2. Go to Partnerships tab
3. Click the "+" button to create a new partnership
4. Try entering a name with inappropriate words
5. The app should block submission and show a warning

#### Test PDF Export:
1. Open any partnership from the list
2. Tap the three-dot menu (⋮) in the top right
3. Select "Export as PDF"
4. Choose where to save or share the PDF

### Features:
✅ **Profanity Filter**: Validates partnership names in real-time  
✅ **PDF Export**: Generates professional contract PDFs with partnership details  
✅ **Offline PDF**: PDF generation works without internet  
✅ **Error Handling**: Graceful fallbacks if API fails  

### Notes:
- Profanity filter requires internet connection
- PDF export works offline
- Free tier has rate limits (check RapidAPI for details)
- See API_INTEGRATION.md for complete documentation
