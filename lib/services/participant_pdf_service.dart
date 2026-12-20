import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/event_model.dart';
import '../models/participant_detail.dart';

class ParticipantPdfService {
  const ParticipantPdfService._();

  static Future<void> shareParticipants({
    required EventModel event,
    required List<ParticipantDetail> participants,
    required int checkedInCount,
    required String sortOrder,
  }) async {
    final document = pw.Document();
    final registeredAt = DateTime.tryParse(event.eventDate);
    final eventDate = registeredAt == null
        ? event.eventDate
        : _formatDateTime(registeredAt);

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (_) => [
          pw.Text(
            event.title,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Date: $eventDate'),
          pw.Text('Venue: ${event.venue}'),
          pw.Text(
            'Total joined: ${participants.length} / ${event.capacity}'
            '    Checked in: $checkedInCount',
          ),
          pw.Text('Sort order: $sortOrder'),
          pw.Text('Generated: ${_formatDateTime(DateTime.now())}'),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: const [
              '#',
              'Name',
              'Email',
              'Status',
              'Registered At',
              'Checked In At',
            ],
            data: [
              for (var index = 0; index < participants.length; index++)
                [
                  '${index + 1}',
                  participants[index].name,
                  participants[index].email,
                  participants[index].status,
                  _formatTimestamp(participants[index].registeredAt),
                  _formatNullableTimestamp(participants[index].checkedInAt),
                ],
            ],
            headerStyle: pw.TextStyle(
              fontSize: 7,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            cellStyle: const pw.TextStyle(fontSize: 7),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFF536DFE),
            ),
            cellAlignment: pw.Alignment.centerLeft,
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 5,
            ),
            columnWidths: {
              0: const pw.FixedColumnWidth(20),
              1: const pw.FlexColumnWidth(1.3),
              2: const pw.FlexColumnWidth(1.7),
              3: const pw.FlexColumnWidth(0.9),
              4: const pw.FlexColumnWidth(1.2),
              5: const pw.FlexColumnWidth(1.2),
            },
          ),
        ],
      ),
    );

    final sanitizedTitle = event.title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    await Printing.sharePdf(
      bytes: await document.save(),
      filename:
          '${sanitizedTitle.isEmpty ? 'event' : sanitizedTitle}_participants.pdf',
    );
  }

  static String _formatTimestamp(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? value : _formatDateTime(date);
  }

  static String _formatNullableTimestamp(String? value) =>
      value == null ? '—' : _formatTimestamp(value);

  static String _formatDateTime(DateTime value) {
    final local = value.toLocal();
    final date =
        '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
    final time =
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
    return '$date $time';
  }
}
