import 'dart:async';

import 'package:image_picker/image_picker.dart';

import '../models/item_report.dart';

class ReportService {
  static final List<ItemReport> _reports = [];
  static final StreamController<List<ItemReport>> _changes =
      StreamController<List<ItemReport>>.broadcast();

  static Stream<List<ItemReport>> watchReports() async* {
    yield List.unmodifiable(_reports);
    yield* _changes.stream;
  }

  static Future<void> saveReport({
    required ItemReport report,
    XFile? image,
    String? existingImageUrl,
  }) async {
    final id = report.id.isEmpty
        ? 'local-${DateTime.now().microsecondsSinceEpoch}'
        : report.id;
    final saved = ItemReport(
      id: id,
      ownerId: report.ownerId,
      ownerName: report.ownerName,
      title: report.title,
      description: report.description,
      category: report.category,
      location: report.location,
      type: report.type,
      contact: report.contact,
      date: report.date,
      imageUrl: image?.path ?? existingImageUrl ?? report.imageUrl,
    );

    final index = _reports.indexWhere((item) => item.id == id);
    if (index == -1) {
      _reports.add(saved);
    } else {
      _reports[index] = saved;
    }
    _publish();
  }

  static Future<void> deleteReport(ItemReport report) async {
    _reports.removeWhere((item) => item.id == report.id);
    _publish();
  }

  static void _publish() {
    _reports.sort((a, b) => b.date.compareTo(a.date));
    _changes.add(List.unmodifiable(_reports));
  }
}
