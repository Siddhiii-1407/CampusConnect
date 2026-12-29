import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/item_report.dart';

class ReportService {
  static SupabaseClient get _client => Supabase.instance.client;
  static const _imageBucket = 'report-images';

  static Stream<List<ItemReport>> watchReports() => _client
      .from('reports')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false)
      .asyncMap((rows) => Future.wait(rows.map(_reportFromRow)));

  static Future<void> saveReport({
    required ItemReport report,
    XFile? image,
  }) async {
    final data = report.toMap()..['image_path'] = report.imagePath;
    late final String id;

    if (report.id.isEmpty) {
      final inserted = await _client
          .from('reports')
          .insert(data)
          .select('id')
          .single();
      id = inserted['id'] as String;
    } else {
      id = report.id;
      await _client
          .from('reports')
          .update(data)
          .eq('id', id)
          .eq('owner_id', report.ownerId)
          .select('id')
          .single();
    }

    if (image == null) return;

    final extension = _fileExtension(image.name);
    final imagePath =
        '${report.ownerId}/$id/${DateTime.now().microsecondsSinceEpoch}.$extension';
    await _client.storage
        .from(_imageBucket)
        .uploadBinary(
          imagePath,
          await image.readAsBytes(),
          fileOptions: FileOptions(contentType: image.mimeType ?? 'image/jpeg'),
        );
    await _client
        .from('reports')
        .update({'image_path': imagePath})
        .eq('id', id)
        .eq('owner_id', report.ownerId)
        .select('id')
        .single();

    final oldPath = report.imagePath;
    if (oldPath != null && oldPath.isNotEmpty && oldPath != imagePath) {
      try {
        await _client.storage.from(_imageBucket).remove([oldPath]);
      } catch (_) {
        // Best-effort cleanup; the report and new image are already saved.
      }
    }
  }

  static Future<void> deleteReport(ItemReport report) async {
    await _client
        .from('reports')
        .delete()
        .eq('id', report.id)
        .eq('owner_id', report.ownerId)
        .select('id')
        .single();
    if (report.imagePath != null) {
      await _client.storage.from(_imageBucket).remove([report.imagePath!]);
    }
  }

  static Future<ItemReport> _reportFromRow(Map<String, dynamic> row) async {
    final imagePath = row['image_path'] as String?;
    String? imageUrl;
    if (imagePath != null && imagePath.isNotEmpty) {
      try {
        imageUrl = await _client.storage
            .from(_imageBucket)
            .createSignedUrl(imagePath, 86400);
      } catch (_) {
        imageUrl = null;
      }
    }
    return ItemReport.fromMap(row, imageUrl: imageUrl);
  }

  static String _fileExtension(String name) {
    final separator = name.lastIndexOf('.');
    if (separator == -1 || separator == name.length - 1) return 'jpg';
    final extension = name.substring(separator + 1).toLowerCase();
    return RegExp(r'^[a-z0-9]{1,8}$').hasMatch(extension) ? extension : 'jpg';
  }
}
