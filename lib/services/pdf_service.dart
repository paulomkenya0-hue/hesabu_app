import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../core/utils/formatter.dart';
import '../models/invoice_model.dart';

class PdfService {
  static const _primary = PdfColor.fromInt(0xFF1E40AF);
  static const _accent = PdfColor.fromInt(0xFF059669);
  static const _unpaid = PdfColor.fromInt(0xFFDC2626);
  static const _textPrimary = PdfColor.fromInt(0xFF0F172A);
  static const _textSecondary = PdfColor.fromInt(0xFF64748B);
  static const _border = PdfColor.fromInt(0xFFE2E8F0);
  static const _bgLight = PdfColor.fromInt(0xFFF8FAFC);

  Future<void> generateAndOpenInvoice({
    required InvoiceModel invoice,
    required Map<String, String> businessInfo,
  }) async {
    final pdf = await _buildInvoicePdf(invoice, businessInfo);
    final bytes = await pdf.save();
    final dir = await getTemporaryDirectory();
    final file =
        File('${dir.path}/Ankara_${invoice.invoiceNumber}.pdf');
    await file.writeAsBytes(bytes);
    await OpenFile.open(file.path);
  }

  Future<void> shareInvoice({
    required InvoiceModel invoice,
    required Map<String, String> businessInfo,
  }) async {
    final pdf = await _buildInvoicePdf(invoice, businessInfo);
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'Ankara_${invoice.invoiceNumber}.pdf',
    );
  }

  Future<void> printInvoice({
    required InvoiceModel invoice,
    required Map<String, String> businessInfo,
  }) async {
    final pdf = await _buildInvoicePdf(invoice, businessInfo);
    await Printing.layoutPdf(
      onLayout: (_) async => pdf.save(),
      name: 'Ankara_${invoice.invoiceNumber}',
    );
  }

  Future<pw.Document> _buildInvoicePdf(
    InvoiceModel invoice,
    Map<String, String> businessInfo,
  ) async {
    final pdf = pw.Document();
    final regularFont = await PdfGoogleFonts.robotoRegular();
    final boldFont = await PdfGoogleFonts.robotoBold();
    final italicFont = await PdfGoogleFonts.robotoItalic();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        theme: pw.ThemeData.withFont(
          base: regularFont,
          bold: boldFont,
          italic: italicFont,
        ),
        build: (context) => [
          _buildHeader(invoice, businessInfo),
          pw.SizedBox(height: 30),
          _buildBillingSection(invoice, businessInfo),
          pw.SizedBox(height: 24),
          _buildItemsTable(invoice),
          pw.SizedBox(height: 24),
          _buildTotalsSection(invoice),
          pw.SizedBox(height: 24),
          _buildPaymentInfo(invoice, businessInfo),
          pw.SizedBox(height: 16),
          _buildFooter(businessInfo),
        ],
      ),
    );
    return pdf;
  }

  pw.Widget _buildHeader(
      InvoiceModel invoice, Map<String, String> business) {
    final isPaid = invoice.status == 'paid';
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(business['name'] ?? 'Biashara Yangu',
                style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                    color: _primary)),
            pw.SizedBox(height: 4),
            if (business['address'] != null)
              pw.Text(business['address']!,
                  style:
                      pw.TextStyle(fontSize: 10, color: _textSecondary)),
            if (business['phone'] != null)
              pw.Text(business['phone']!,
                  style:
                      pw.TextStyle(fontSize: 10, color: _textSecondary)),
            if (business['email'] != null)
              pw.Text(business['email']!,
                  style:
                      pw.TextStyle(fontSize: 10, color: _textSecondary)),
            if (business['tin'] != null)
              pw.Text('TIN: ${business['tin']}',
                  style:
                      pw.TextStyle(fontSize: 10, color: _textSecondary)),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('ANKARA',
                style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                    color: _textPrimary)),
            pw.SizedBox(height: 6),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                  horizontal: 12, vertical: 4),
              decoration: pw.BoxDecoration(
                color: isPaid ? _accent : _unpaid,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text(
                isPaid ? 'IMELIPWA' : 'HAIJALIPIWA',
                style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Text(invoice.invoiceNumber,
                style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: _primary)),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildBillingSection(
      InvoiceModel invoice, Map<String, String> business) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: _bgLight,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: _border),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('ANKARA KWA:',
                    style: pw.TextStyle(
                        fontSize: 9,
                        color: _textSecondary,
                        fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 6),
                pw.Text(invoice.customerName,
                    style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                        color: _textPrimary)),
              ],
            ),
          ),
        ),
        pw.SizedBox(width: 16),
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: _bgLight,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: _border),
            ),
            child: pw.Column(
              children: [
                _dateRow('Tarehe Kutolewa:',
                    AppFormatter.date(invoice.issueDate)),
                pw.SizedBox(height: 6),
                _dateRow('Tarehe ya Mwisho:',
                    AppFormatter.date(invoice.dueDate)),
                if (invoice.paidAt != null) ...[
                  pw.SizedBox(height: 6),
                  _dateRow('Tarehe Kulipwa:',
                      AppFormatter.date(invoice.paidAt!)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildItemsTable(InvoiceModel invoice) {
    final headers = [
      '#', 'Maelezo', 'Idadi', 'Bei (TZS)', 'Jumla (TZS)'
    ];
    final colWidths = [0.05, 0.40, 0.12, 0.20, 0.23];

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(
              vertical: 10, horizontal: 12),
          decoration: pw.BoxDecoration(
            color: _primary,
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Row(
            children: headers.asMap().entries.map((e) {
              return pw.Expanded(
                flex: (colWidths[e.key] * 100).toInt(),
                child: pw.Text(e.value,
                    style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold),
                    textAlign: e.key == 0
                        ? pw.TextAlign.center
                        : e.key >= 2
                            ? pw.TextAlign.right
                            : pw.TextAlign.left),
              );
            }).toList(),
          ),
        ),
        ...invoice.items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          final isEven = i % 2 == 0;
          return pw.Container(
            padding: const pw.EdgeInsets.symmetric(
                vertical: 9, horizontal: 12),
            decoration: pw.BoxDecoration(
              color: isEven ? PdfColors.white : _bgLight,
              border: pw.Border(
                  bottom: pw.BorderSide(color: _border, width: 0.5)),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(
                    flex: 5,
                    child: pw.Text('${i + 1}',
                        style: pw.TextStyle(
                            fontSize: 10, color: _textSecondary),
                        textAlign: pw.TextAlign.center)),
                pw.Expanded(
                    flex: 40,
                    child: pw.Text(item.description,
                        style: pw.TextStyle(
                            fontSize: 10, color: _textPrimary))),
                pw.Expanded(
                    flex: 12,
                    child: pw.Text(_fmt(item.quantity),
                        style: pw.TextStyle(
                            fontSize: 10, color: _textSecondary),
                        textAlign: pw.TextAlign.right)),
                pw.Expanded(
                    flex: 20,
                    child: pw.Text(_fmt(item.unitPrice),
                        style: pw.TextStyle(
                            fontSize: 10, color: _textSecondary),
                        textAlign: pw.TextAlign.right)),
                pw.Expanded(
                    flex: 23,
                    child: pw.Text(_fmt(item.total),
                        style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: _textPrimary),
                        textAlign: pw.TextAlign.right)),
              ],
            ),
          );
        }),
      ],
    );
  }

  pw.Widget _buildTotalsSection(InvoiceModel invoice) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Container(
          width: 250,
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(
            color: _bgLight,
            borderRadius: pw.BorderRadius.circular(8),
            border: pw.Border.all(color: _border),
          ),
          child: pw.Column(
            children: [
              _totalRow('Jumla ya Bidhaa:',
                  AppFormatter.currency(invoice.subtotal)),
              pw.Divider(color: _border, height: 14),
              _totalRow(
                  'VAT (${invoice.taxRate.toStringAsFixed(0)}%):',
                  AppFormatter.currency(invoice.taxAmount)),
              pw.Divider(color: _border, height: 14),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                    vertical: 8, horizontal: 10),
                decoration: pw.BoxDecoration(
                  color: _primary,
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Row(
                  mainAxisAlignment:
                      pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('JUMLA YA KULIPA:',
                        style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold)),
                    pw.Text(AppFormatter.currency(invoice.total),
                        style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 13,
                            fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _buildPaymentInfo(
      InvoiceModel invoice, Map<String, String> business) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _border),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('MAELEZO YA MALIPO',
              style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: _primary)),
          pw.SizedBox(height: 8),
          pw.Row(
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (business['mpesa'] != null)
                      _infoRow('M-Pesa:', business['mpesa']!),
                    if (business['bank'] != null)
                      _infoRow('Benki:', business['bank']!),
                    if (business['account'] != null)
                      _infoRow('Akaunti:', business['account']!),
                  ],
                ),
              ),
              if (invoice.notes != null && invoice.notes!.isNotEmpty)
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('MAELEZO:',
                          style: pw.TextStyle(
                              fontSize: 9,
                              color: _textSecondary,
                              fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 4),
                      pw.Text(invoice.notes!,
                          style: pw.TextStyle(
                              fontSize: 10,
                              color: _textPrimary,
                              fontStyle: pw.FontStyle.italic)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(Map<String, String> business) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 12),
      decoration: const pw.BoxDecoration(
          border:
              pw.Border(top: pw.BorderSide(color: _border))),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(business['name'] ?? '',
              style: pw.TextStyle(
                  fontSize: 9,
                  color: _textSecondary,
                  fontWeight: pw.FontWeight.bold)),
          pw.Text('Asante kwa biashara yako!',
              style: pw.TextStyle(
                  fontSize: 10,
                  color: _primary,
                  fontStyle: pw.FontStyle.italic)),
          pw.Text('Imetolewa: ${AppFormatter.date(DateTime.now())}',
              style:
                  pw.TextStyle(fontSize: 9, color: _textSecondary)),
        ],
      ),
    );
  }

  pw.Widget _dateRow(String label, String value) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: pw.TextStyle(fontSize: 9, color: _textSecondary)),
          pw.Text(value,
              style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: _textPrimary)),
        ],
      );

  pw.Widget _totalRow(String label, String value) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: pw.TextStyle(fontSize: 10, color: _textSecondary)),
          pw.Text(value,
              style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: _textPrimary)),
        ],
      );

  pw.Widget _infoRow(String label, String value) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 4),
        child: pw.Row(
          children: [
            pw.Text(label,
                style: pw.TextStyle(
                    fontSize: 9,
                    color: _textSecondary,
                    fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(width: 6),
            pw.Text(value,
                style:
                    pw.TextStyle(fontSize: 10, color: _textPrimary)),
          ],
        ),
      );

  String _fmt(double val) =>
      val == val.roundToDouble() ? val.toInt().toString() : val.toStringAsFixed(2);
}
