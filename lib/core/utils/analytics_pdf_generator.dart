import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../models/report_model.dart';
import 'package:flutter/foundation.dart';

class AnalyticsPdfGenerator {
  /// Generates the PDF document and launches print/download dialog
  static Future<void> generateAndPrintReport(DemplotReportData reportData) async {
    // 1. Safely load logo image
    Uint8List? logoBytes;
    try {
      final ByteData logoData = await rootBundle.load('assets/logo.png');
      logoBytes = logoData.buffer.asUint8List();
    } catch (_) {
      try {
        final ByteData logoData = await rootBundle.load('assets/images/logo.png');
        logoBytes = logoData.buffer.asUint8List();
      } catch (_) {
        // Logo not found, proceed without image
      }
    }

    final pdf = _buildPdfDocument(reportData, logoBytes);
    final Uint8List pdfBytes = await pdf.save();

    // Launch system print / share / preview sheet
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: 'Laporan_Analitik_${reportData.header.demplotName.replaceAll(" ", "_")}.pdf',
    );
  }
}

pw.Document _buildPdfDocument(DemplotReportData reportData, Uint8List? logoBytes) {
  final pdf = pw.Document();
  final pw.MemoryImage? logoImage = logoBytes != null ? pw.MemoryImage(logoBytes) : null;
  final now = DateTime.now();
  final dateFormat = DateFormat('dd MMMM yyyy HH:mm');
  final shortDateFormat = DateFormat('dd/MM/yy');

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (pw.Context context) {
        return [
          _buildHeader(reportData.header, logoImage),
          pw.SizedBox(height: 16),
          _buildExecutiveSummary(reportData.summary),
          pw.SizedBox(height: 16),
          pw.Text(
            '2. Tabel Riwayat Harian',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          _buildDailyTable(reportData.dailyRecords, shortDateFormat),
        ];
      },
      footer: (pw.Context context) {
        return _buildFooter(context, now, dateFormat);
      },
    ),
  );

  return pdf;
}

pw.Widget _buildHeader(DemplotReportHeader header, pw.MemoryImage? logo) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(
            children: [
              if (logo != null) ...[
                pw.Image(logo, width: 48, height: 48),
                pw.SizedBox(width: 14),
              ],
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'AGRI-MOTION',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green800,
                    ),
                  ),
                  pw.Text(
                    'Precision Agriculture System',
                    style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
                  ),
                ],
              ),
            ],
          ),
          pw.Text(
            'LAPORAN ANALITIK',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey800,
            ),
          ),
        ],
      ),
      pw.SizedBox(height: 12),
      pw.Divider(thickness: 2, color: PdfColors.green800),
      pw.SizedBox(height: 12),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _buildHeaderInfoRow('Demplot', header.demplotName),
          _buildHeaderInfoRow('Periode', header.periodLabel),
        ],
      ),
      pw.SizedBox(height: 6),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _buildHeaderInfoRow('Komoditas', header.commodity),
          _buildHeaderInfoRow('Status Lahan', header.hst > 0 ? 'Sedang Ditanami' : 'Kosong'),
        ],
      ),
      if (header.hst > 0) ...[
        pw.SizedBox(height: 6),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _buildHeaderInfoRow(
              'Tanggal Tanam',
              _formatDateSafe(header.plantingDate),
            ),
            _buildHeaderInfoRow('Usia Tanaman', '${header.hst} Hari (${header.phase})'),
          ],
        ),
      ],
    ],
  );
}

String _formatDateSafe(String rawDate) {
  try {
    return DateFormat('dd MMMM yyyy').format(DateTime.parse(rawDate));
  } catch (_) {
    return rawDate;
  }
}

pw.Widget _buildHeaderInfoRow(String label, String value) {
  return pw.Row(
    children: [
      pw.Text('$label: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.grey700, fontSize: 10)),
      pw.Text(value, style: const pw.TextStyle(color: PdfColors.black, fontSize: 10)),
    ],
  );
}

pw.Widget _buildExecutiveSummary(DemplotReportSummary summary) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        '1. Ringkasan Eksekutif',
        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
      ),
      pw.SizedBox(height: 8),
      pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey400),
        columnWidths: {
          0: const pw.FlexColumnWidth(2),
          1: const pw.FlexColumnWidth(1.5),
          2: const pw.FlexColumnWidth(1.5),
        },
        children: [
          _buildTableRow(['Indikator Lahan', 'Nilai Rata-rata', 'Satuan'], isHeader: true),
          _buildTableRow(['Kelembapan Tanah', summary.avgMoisture.toStringAsFixed(1), '%']),
          _buildTableRow(['Suhu Udara', summary.avgTemp.toStringAsFixed(1), '°C']),
          _buildTableRow(['Kelembapan Udara (RH)', summary.avgHumidity.toStringAsFixed(1), '%']),
          _buildTableRow(['pH Tanah', summary.avgPh.toStringAsFixed(1), 'pH']),
          _buildTableRow(['Soil Health Score', '${summary.soilHealthScore}', '/100']),
        ],
      ),
      pw.SizedBox(height: 10),
      pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey400),
        columnWidths: {
          0: const pw.FlexColumnWidth(2),
          1: const pw.FlexColumnWidth(1.5),
          2: const pw.FlexColumnWidth(1.5),
        },
        children: [
          _buildTableRow(['Aktivitas Budidaya', 'Total', 'Keterangan'], isHeader: true),
          _buildTableRow(['Total Penyiraman', '${summary.totalWaterLiters.toStringAsFixed(1)} Liter', 'Total Volume']),
          _buildTableRow(['Frekuensi Pemupukan', '${summary.fertilizationCount} Kali', 'Total Siklus']),
          _buildTableRow(['Frekuensi Penyemprotan', '${summary.sprayingCount} Kali', 'Total Siklus']),
        ],
      ),
    ],
  );
}

pw.Widget _buildDailyTable(List<DailyReportItem> dailyRecords, DateFormat shortDateFormat) {
  if (dailyRecords.isEmpty) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 8),
      child: pw.Text('Tidak ada riwayat harian pada periode ini.', style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 10)),
    );
  }

  return pw.TableHelper.fromTextArray(
    border: pw.TableBorder.all(color: PdfColors.grey400),
    headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: PdfColors.black),
    headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
    headerAlignment: pw.Alignment.centerLeft,
    cellStyle: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800),
    cellAlignment: pw.Alignment.centerLeft,
    cellPadding: const pw.EdgeInsets.all(5),
    columnWidths: {
      0: const pw.FlexColumnWidth(1.8), // Tanggal
      1: const pw.FlexColumnWidth(1.6), // Suhu
      2: const pw.FlexColumnWidth(1.6), // Kelembapan
      3: const pw.FlexColumnWidth(1.6), // pH & NPK
      4: const pw.FlexColumnWidth(3.4), // Log Aktivitas
    },
    headers: [
      'Tanggal',
      'Suhu (Min/Max/Avg)',
      'Moisture (Min/Max/Avg)',
      'Nutrisi (pH/NPK)',
      'Aktivitas Hari Itu',
    ],
    data: dailyRecords.map((d) {
      final dateObj = DateTime.tryParse(d.date) ?? DateTime.now();
      final dateStr = '${d.dayName}, ${shortDateFormat.format(dateObj)}';
      final tempStr = '${d.minTemp}/${d.maxTemp}/${d.avgTemp} °C';
      final moistStr = '${d.minMoisture}/${d.maxMoisture}/${d.avgMoisture} %';
      final nutrisiStr = 'pH: ${d.avgPh}\nN:${d.avgN} P:${d.avgP} K:${d.avgK}';
      final actsStr = d.activities.isEmpty ? '-' : d.activities.join('\n');
      return [dateStr, tempStr, moistStr, nutrisiStr, actsStr];
    }).toList(),
  );
}

pw.TableRow _buildTableRow(List<String> cells, {bool isHeader = false, bool isFooter = false}) {
  return pw.TableRow(
    decoration: pw.BoxDecoration(
      color: isHeader ? PdfColors.grey200 : (isFooter ? PdfColors.green50 : null),
    ),
    children: cells.map((cell) {
      return pw.Padding(
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(
          cell,
          style: pw.TextStyle(
            fontWeight: (isHeader || isFooter) ? pw.FontWeight.bold : pw.FontWeight.normal,
            fontSize: 9,
            color: isHeader ? PdfColors.black : (isFooter ? PdfColors.green800 : PdfColors.grey800),
          ),
          textAlign: isHeader ? pw.TextAlign.center : pw.TextAlign.left,
        ),
      );
    }).toList(),
  );
}

pw.Widget _buildFooter(pw.Context context, DateTime now, DateFormat format) {
  return pw.Column(
    children: [
      pw.Divider(color: PdfColors.grey300),
      pw.SizedBox(height: 6),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Dicetak pada: ${format.format(now)}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
          pw.Text(
            'Halaman ${context.pageNumber} dari ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ],
      ),
    ],
  );
}
