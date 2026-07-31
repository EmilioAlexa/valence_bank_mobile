import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:valence_mobile/core/exceptions/document_exception.dart';
import 'package:valence_mobile/core/extensions/financial_formatting.dart';
import 'package:valence_mobile/core/extensions/date_time_formatting.dart';
import 'package:valence_mobile/core/models/pdf_movement_row.dart';
import 'package:valence_mobile/core/models/pdf_receipt_data.dart';

class PdfDocumentService {
  const PdfDocumentService();

  Future<Uint8List> createReceipt(PdfReceiptData receipt) async {
    try {
      final document = pw.Document();
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (_) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _header(receipt.title),
                pw.SizedBox(height: 32),
                _field('Amount', receipt.amount.toCurrency()),
                if (receipt.recipientName != null) ...[
                  pw.SizedBox(height: 16),
                  _field('Recipient', receipt.recipientName!),
                ],
                if (receipt.description != null) ...[
                  pw.SizedBox(height: 16),
                  _field('Description', receipt.description!),
                ],
                pw.SizedBox(height: 16),
                _field('Reference', receipt.reference),
                if (receipt.operationDateTime != null) ...[
                  pw.SizedBox(height: 16),
                  _field(
                    'Operation date',
                    receipt.operationDateTime!.toLocalDateLabel(),
                  ),
                  pw.SizedBox(height: 16),
                  _field(
                    'Operation time',
                    receipt.operationDateTime!.toLocalTimeLabel(),
                  ),
                ],
                pw.SizedBox(height: 24),
                _field(
                  'Receipt generated at',
                  DateTime.now().toLocalDateTimeLabel(),
                ),
              ],
            );
          },
        ),
      );
      return document.save();
    } catch (error) {
      throw DocumentException('The receipt PDF could not be created.', error);
    }
  }

  Future<Uint8List> createMovementReport(
    List<PdfMovementRow> movements, {
    PdfMovementReportMetadata metadata = const PdfMovementReportMetadata(),
  }) async {
    if (movements.isEmpty) {
      throw const DocumentException(
        'Load at least one movement before creating a report.',
      );
    }
    try {
      final document = pw.Document();
      document.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (_) {
            return [
              _header('Transaction history'),
              pw.SizedBox(height: 8),
              if (metadata.userName != null)
                pw.Text('Account holder: ${metadata.userName}'),
              if (metadata.maskedClabe != null)
                pw.Text('CLABE: ${metadata.maskedClabe}'),
              pw.Text(
                'Report generated at: ${DateTime.now().toLocalDateTimeLabel()}',
              ),
              pw.Text(
                '${movements.length} movement(s) included. This report contains '
                'only movements currently loaded in the app.',
                style: const pw.TextStyle(
                  color: PdfColors.grey700,
                  fontSize: 10,
                ),
              ),
              pw.SizedBox(height: 24),
              ...movements.indexed.map((entry) {
                final index = entry.$1 + 1;
                final movement = entry.$2;
                return pw.Container(
                  width: double.infinity,
                  margin: const pw.EdgeInsets.only(bottom: 10),
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(6),
                    ),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        '$index. ${movement.title}',
                        style: const pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (movement.amount != null) ...[
                        pw.SizedBox(height: 6),
                        pw.Text(
                          'Amount: ${movement.amount!.toCurrency()}',
                        ),
                      ],
                      if (movement.description != null) ...[
                        pw.SizedBox(height: 6),
                        pw.Text(
                          'Description: ${movement.description}',
                        ),
                      ],
                      if (movement.occurredAt != null) ...[
                        pw.SizedBox(height: 6),
                        pw.Text(
                          'Date: ${movement.occurredAt!.toLocalDateLabel()}',
                        ),
                        pw.SizedBox(height: 6),
                        pw.Text(
                          'Time: ${movement.occurredAt!.toLocalTimeLabel()}',
                        ),
                      ],
                      if (movement.status != null) ...[
                        pw.SizedBox(height: 6),
                        pw.Text('Status: ${movement.status}'),
                      ],
                      if (movement.amount == null &&
                          movement.description == null &&
                          movement.occurredAt == null &&
                          movement.status == null) ...[
                        pw.SizedBox(height: 6),
                        pw.Text('No additional details are available.'),
                      ],
                    ],
                  ),
                );
              }),
            ];
          },
        ),
      );
      return document.save();
    } catch (error) {
      if (error is DocumentException) rethrow;
      throw DocumentException(
        'The movement report PDF could not be created.',
        error,
      );
    }
  }

  pw.Widget _header(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'VALENCE',
          style: const pw.TextStyle(
            color: PdfColors.blue800,
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          title,
          style: const pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Divider(color: PdfColors.grey300),
      ],
    );
  }

  pw.Widget _field(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(
            color: PdfColors.grey700,
            fontSize: 10,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(value, style: const pw.TextStyle(fontSize: 13)),
      ],
    );
  }
}
