import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/item_report.dart';
import '../utils/report_formatters.dart';

class ReportCard extends StatelessWidget {
  final ItemReport report;
  final VoidCallback? onTap;
  final Widget? trailing;

  const ReportCard({
    super.key,
    required this.report,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isLost = report.type == 'Lost';
    final accent = isLost ? const Color(0xFFAE641D) : const Color(0xFF217553);
    final tint = isLost ? const Color(0xFFFFF1E0) : const Color(0xFFE7F6EE);
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE7EBF2)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (report.imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Image.file(
                    File(report.imageUrl!),
                    width: 58,
                    height: 58,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _IconTile(
                      color: tint,
                      accent: accent,
                      category: report.category,
                    ),
                  ),
                )
              else
                _IconTile(
                  color: tint,
                  accent: accent,
                  category: report.category,
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            report.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: tint,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            report.type,
                            style: TextStyle(
                              color: accent,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${report.category}  ·  ${report.location}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${report.ownerName}  ·  ${formatReportDate(report.date)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black45,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  final Color color;
  final Color accent;
  final String category;

  const _IconTile({
    required this.color,
    required this.accent,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(categoryIcon(category), color: accent, size: 27),
    );
  }
}
