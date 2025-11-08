import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import '../models/partnership.dart';
import '../models/company.dart';

class PdfService {
  /// Generates a partnership contract PDF
  static Future<void> generatePartnershipContract({
    required Partnership partnership,
    Company? company,
  }) async {
    final pdf = pw.Document();

    // Add pages to the PDF
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Container(
              alignment: pw.Alignment.center,
              child: pw.Column(
                children: [
                  pw.Text(
                    'PARTNERSHIP CONTRACT',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.purple700,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Container(
                    height: 3,
                    width: 200,
                    color: PdfColors.purple700,
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),

            // Contract Details
            pw.Text(
              'Contract Details',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _buildInfoRow('Partner Name:', partnership.partnerName),
                  pw.SizedBox(height: 8),
                  _buildInfoRow('Partner Type:', partnership.partnerType),
                  pw.SizedBox(height: 8),
                  _buildInfoRow('Status:', partnership.status),
                  pw.SizedBox(height: 8),
                  _buildInfoRow(
                    'Date Created:',
                    _formatDate(partnership.createdAt),
                  ),
                  if (partnership.email != null) ...[
                    pw.SizedBox(height: 8),
                    _buildInfoRow('Email:', partnership.email!),
                  ],
                  if (partnership.phone != null) ...[
                    pw.SizedBox(height: 8),
                    _buildInfoRow('Phone:', partnership.phone!),
                  ],
                  if (partnership.address != null) ...[
                    pw.SizedBox(height: 8),
                    _buildInfoRow('Address:', partnership.address!),
                  ],
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Description
            if (partnership.description != null) ...[
              pw.Text(
                'Partnership Description',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey200,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Text(
                  partnership.description!,
                  style: const pw.TextStyle(fontSize: 12),
                  textAlign: pw.TextAlign.justify,
                ),
              ),
              pw.SizedBox(height: 20),
            ],

            // Company Information (if available)
            if (company != null) ...[
              pw.Text(
                'Company Information',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('Company Name:', company.name),
                    pw.SizedBox(height: 8),
                    _buildInfoRow('Industry:', company.industry ?? 'N/A'),
                    if (company.email != null) ...[
                      pw.SizedBox(height: 8),
                      _buildInfoRow('Email:', company.email!),
                    ],
                    if (company.phone != null) ...[
                      pw.SizedBox(height: 8),
                      _buildInfoRow('Phone:', company.phone!),
                    ],
                    if (company.website != null) ...[
                      pw.SizedBox(height: 8),
                      _buildInfoRow('Website:', company.website!),
                    ],
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
            ],

            // Terms and Conditions
            pw.Text(
              'Terms and Conditions',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              '1. This partnership agreement establishes a formal relationship between the parties mentioned above.',
              style: const pw.TextStyle(fontSize: 11),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              '2. Both parties agree to collaborate in good faith and maintain professional standards.',
              style: const pw.TextStyle(fontSize: 11),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              '3. Either party may terminate this partnership with 30 days written notice.',
              style: const pw.TextStyle(fontSize: 11),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              '4. All confidential information shared between parties must be protected.',
              style: const pw.TextStyle(fontSize: 11),
            ),
            pw.SizedBox(height: 30),

            // Signature Section
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: 200,
                      height: 1,
                      color: PdfColors.black,
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Partner Signature',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Date: _________________',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: 200,
                      height: 1,
                      color: PdfColors.black,
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Company Representative',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Date: _________________',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ];
        },
        footer: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.center,
            child: pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
            ),
          );
        },
      ),
    );

    // Save and share the PDF
    await _savePdf(pdf, 'Partnership_${partnership.partnerName}_Contract.pdf');
  }

  /// Helper to build info rows in the PDF
  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 120,
          child: pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }

  /// Format ISO date to readable format
  static String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return isoDate;
    }
  }

  /// Save and share the PDF
  static Future<void> _savePdf(pw.Document pdf, String filename) async {
    try {
      // Generate PDF bytes
      final bytes = await pdf.save();

      // Use the printing package to share or save the PDF
      await Printing.sharePdf(
        bytes: bytes,
        filename: filename,
      );
    } catch (e) {
      print('Error saving PDF: $e');
      rethrow;
    }
  }

  /// Alternative method to save PDF to device storage
  static Future<File> savePdfToDevice(pw.Document pdf, String filename) async {
    try {
      final bytes = await pdf.save();
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$filename');
      await file.writeAsBytes(bytes);
      return file;
    } catch (e) {
      print('Error saving PDF to device: $e');
      rethrow;
    }
  }
}
