# API Integration Guide

This document provides instructions for configuring the APIs used in the Best Jobs Clone application.

## APIs Integrated

### 1. Profanity Filter API (RapidAPI)
**Purpose:** Validates partnership names to prevent inappropriate content.

**Provider:** API Ninjas via RapidAPI  
**Endpoint:** https://profanity-filter-by-api-ninjas.p.rapidapi.com/v1/profanityfilter

#### Setup Instructions:

1. **Get Your API Key:**
   - Visit [RapidAPI Profanity Filter](https://rapidapi.com/apininjas/api/profanity-filter-by-api-ninjas)
   - Sign up or log in to RapidAPI
   - Subscribe to the API (there's a free tier available)
   - Copy your API key from the dashboard

2. **Configure the API Key:**
   - Open `lib/service/profanity_filter_service.dart`
   - Replace `YOUR_RAPIDAPI_KEY_HERE` with your actual API key:
   ```dart
   static const String _apiKey = 'your-actual-api-key-here';
   ```

3. **How It Works:**
   - When creating or editing a partnership, the partner name is validated
   - If profanity is detected, the form submission is blocked
   - A snackbar message shows the censored version of the text
   - The user must correct the name before proceeding

4. **API Response Format:**
   ```json
   {
     "original": "input text",
     "censored": "censored text with *** for bad words",
     "has_profanity": true/false
   }
   ```

5. **Testing:**
   - Try creating a partnership with inappropriate words in the name
   - The app should prevent submission and show a warning message
   - Update the name to appropriate text and submit successfully

---

### 2. PDF Export Service
**Purpose:** Exports partnership contracts as professional PDF documents.

**Technology:** Native Flutter PDF generation (offline, no API key needed)

#### Features:

1. **Contract Contents:**
   - Partnership details (name, type, status, dates)
   - Contact information (email, phone, address)
   - Partnership description
   - Associated company information
   - Terms and conditions
   - Signature fields for both parties
   - Page numbers

2. **How to Use:**
   - Open any partnership details page
   - Tap the three-dot menu (⋮) in the top right
   - Select "Export as PDF"
   - Choose where to save or share the PDF
   - The file will be named: `Partnership_[PartnerName]_Contract.pdf`

3. **Sharing Options:**
   - Save to device storage
   - Share via email
   - Print directly
   - Share to other apps (Drive, WhatsApp, etc.)

4. **Customization:**
   - To modify the contract template, edit `lib/service/pdf_service.dart`
   - You can customize:
     - Colors and branding
     - Terms and conditions text
     - Layout and formatting
     - Add company logo (requires asset integration)

---

## Security Best Practices

### API Key Security:

⚠️ **IMPORTANT:** Never commit API keys to version control!

1. **For Development:**
   - Keep your API key in the service file for local testing
   - Make sure `.gitignore` includes sensitive files

2. **For Production:**
   - Use environment variables or secure key management
   - Consider using Flutter's `--dart-define` for build-time configuration:
   ```bash
   flutter build apk --dart-define=RAPID_API_KEY=your-key-here
   ```

3. **Recommended Approach:**
   - Create a `.env` file (add to `.gitignore`)
   - Use a package like `flutter_dotenv` to load environment variables
   - Example `.env` file:
   ```
   RAPID_API_KEY=your-actual-api-key-here
   ```

---

## Error Handling

### Profanity Filter:
- **Network Timeout:** 10 seconds timeout configured
- **API Failure:** On error, the text is allowed through (fail-safe approach)
- **No API Key:** Service will fail gracefully with error messages in console

### PDF Export:
- **Generation Failures:** Error messages shown via SnackBar
- **Storage Issues:** Automatically handled by the printing package
- **Missing Data:** Optional fields are handled gracefully

---

## Dependencies

All required packages are already in `pubspec.yaml`:

```yaml
dependencies:
  http: ^1.1.0           # For API calls
  pdf: ^3.10.7           # PDF document generation
  printing: ^5.11.1      # PDF sharing and printing
  path_provider: ^2.1.1  # File system access
```

---

## Testing Checklist

- [ ] Profanity filter catches inappropriate partnership names
- [ ] Valid partnership names pass through without issues
- [ ] Network errors are handled gracefully
- [ ] PDF exports successfully from partnership details
- [ ] PDF contains all partnership information correctly
- [ ] PDF can be shared/saved to different locations
- [ ] Associated company info appears in PDF if available
- [ ] App works offline (PDF generation only, profanity check requires internet)

---

## Troubleshooting

### Profanity Filter Issues:

**Problem:** "API Error: 401"  
**Solution:** Check your API key is correct and subscription is active

**Problem:** "API Error: 429"  
**Solution:** Rate limit exceeded, wait or upgrade your RapidAPI plan

**Problem:** Requests taking too long  
**Solution:** Check internet connection, or increase timeout in service file

### PDF Export Issues:

**Problem:** "Failed to export PDF"  
**Solution:** Check permissions for file storage on device

**Problem:** PDF is blank or missing data  
**Solution:** Ensure partnership object has all required fields

**Problem:** Can't share PDF  
**Solution:** Check that sharing apps are installed on the device

---

## Future Enhancements

Potential improvements for these integrations:

1. **Profanity Filter:**
   - Cache recent checks to reduce API calls
   - Add custom profanity word list
   - Implement offline profanity detection

2. **PDF Export:**
   - Add company logo to PDF header
   - Custom branding per partnership type
   - Digital signature integration
   - Email PDF directly from app
   - Generate QR codes for partnership verification

---

## Support

For issues or questions:
- Check the Flutter console for error messages
- Verify API keys are correctly configured
- Ensure all dependencies are up to date: `flutter pub get`
- Check RapidAPI dashboard for usage limits

---

**Last Updated:** ${DateTime.now().toString().split(' ')[0]}
