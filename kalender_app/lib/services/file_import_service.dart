import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart' as excel_pkg;
import 'package:pdfx/pdfx.dart';
import '../models/event.dart';
import 'dart:uuid/uuid.dart' as uuid_pkg;

class FileImportService {
  // PDF-Datei importieren
  static Future<List<Event>> importFromPDF(String? filePath) async {
    if (filePath == null) return [];

    try {
      final document = await PdfDocument.openFile(filePath);
      final events = <Event>[];

      // PDF durchsuchen nach Datum-Mustern und Terminen
      for (int i = 0; i < document.pagesCount; i++) {
        final page = await document.getPage(i + 1);
        final renderedImage = await page.render(
          width: 595,
          height: 842,
        );

        // Vereinfachte Verarbeitung - in der Praxis würde OCR verwendet
        // Hier könnten Sie PDF-Text-Extraction implementieren
      }

      return events;
    } catch (e) {
      print('Fehler beim PDF-Import: $e');
      return [];
    }
  }

  // Excel-Datei importieren
  static Future<List<Event>> importFromExcel(String? filePath) async {
    if (filePath == null) return [];

    try {
      final file = excel_pkg.Excel.decodeBytes(
        await _readFile(filePath),
      );
      final events = <Event>[];

      for (var table in file.tables.keys) {
        final sheet = file.tables[table];
        if (sheet == null) continue;

        // Erwartetes Format: Spalte A = Datum, Spalte B = Uhrzeit, Spalte C = Termin
        for (int i = 1; i < sheet.maxRows; i++) { // Skip Header
          final dateCell = sheet.cell(CellIndex.indexByColumnRow(
            columnIndex: 0,
            rowIndex: i,
          )).value;
          final timeCell = sheet.cell(CellIndex.indexByColumnRow(
            columnIndex: 1,
            rowIndex: i,
          )).value;
          final titleCell = sheet.cell(CellIndex.indexByColumnRow(
            columnIndex: 2,
            rowIndex: i,
          )).value;
          final descCell = sheet.cell(CellIndex.indexByColumnRow(
            columnIndex: 3,
            rowIndex: i,
          )).value;

          if (dateCell == null || titleCell == null) continue;

          try {
            final dateTime = _parseDateTime(dateCell.toString(), timeCell?.toString());
            if (dateTime != null) {
              events.add(Event(
                id: const uuid_pkg.Uuid().v4(),
                title: titleCell.toString(),
                description: descCell?.toString() ?? '',
                startTime: dateTime,
                endTime: dateTime.add(const Duration(hours: 1)),
                category: 'Termin',
                source: 'Excel',
              ));
            }
          } catch (e) {
            print('Fehler beim Parsen der Zeile $i: $e');
          }
        }
      }

      return events;
    } catch (e) {
      print('Fehler beim Excel-Import: $e');
      return [];
    }
  }

  // Datei wählen und importieren
  static Future<List<Event>> pickAndImportFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls', 'pdf'],
      );

      if (result == null || result.files.isEmpty) return [];

      final file = result.files.first;
      final filePath = file.path;

      if (filePath == null) return [];

      if (filePath.endsWith('.pdf')) {
        return await importFromPDF(filePath);
      } else if (filePath.endsWith('.xlsx') || filePath.endsWith('.xls')) {
        return await importFromExcel(filePath);
      }

      return [];
    } catch (e) {
      print('Fehler beim Dateiauswahl: $e');
      return [];
    }
  }

  // Hilfsfunktion: Datei als Bytes lesen
  static Future<List<int>> _readFile(String filePath) async {
    throw UnimplementedError('Platform-spezifische Datei-Lesefunktion erforderlich');
  }

  // Hilfsfunktion: Datum und Uhrzeit parsen
  static DateTime? _parseDateTime(String dateStr, String? timeStr) {
    try {
      // Unterstützte Formate: DD.MM.YYYY, YYYY-MM-DD
      DateTime? date;

      if (dateStr.contains('.')) {
        final parts = dateStr.split('.');
        date = DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      } else if (dateStr.contains('-')) {
        date = DateTime.parse(dateStr);
      }

      if (date == null) return null;

      if (timeStr != null && timeStr.isNotEmpty) {
        final timeParts = timeStr.split(':');
        if (timeParts.length >= 2) {
          return date.add(Duration(
            hours: int.parse(timeParts[0]),
            minutes: int.parse(timeParts[1]),
          ));
        }
      }

      return date;
    } catch (e) {
      return null;
    }
  }
}
