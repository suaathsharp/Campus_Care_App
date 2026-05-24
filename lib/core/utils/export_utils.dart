import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/complaint_model.dart';

class ExportUtils {
  ExportUtils._();

  /// Exports complaints as a CSV file and opens share sheet.
  /// Groups by category → sub-category for easy worker coordination.
  static Future<void> exportComplaints(
    BuildContext context,
    List<ComplaintModel> complaints, {
    String? filterCategory,
  }) async {
    try {
      final filtered = filterCategory != null && filterCategory != 'All'
          ? complaints
              .where((c) => c.category == filterCategory)
              .toList()
          : complaints;

      final buffer = StringBuffer();

      // Header
      buffer.writeln(
          'Complaint ID,Category,Sub-Category,Title,Status,Reporter,Date,Urgency,Assigned To,Admin Notes');

      // Sort: category → sub-category → date
      final sorted = List<ComplaintModel>.from(filtered)
        ..sort((a, b) {
          final catCompare = a.category.compareTo(b.category);
          if (catCompare != 0) return catCompare;
          final subCompare = a.subCategory.compareTo(b.subCategory);
          if (subCompare != 0) return subCompare;
          return b.createdAt.compareTo(a.createdAt);
        });

      for (final c in sorted) {
        buffer.writeln([
          c.id,
          c.category,
          c.subCategory,
          '"${c.title.replaceAll('"', '""')}"',
          c.statusLabel,
          c.displayReporterName,
          c.formattedDate,
          c.urgencyLabel,
          c.assignedTo ?? 'Unassigned',
          '"${(c.adminNotes ?? '').replaceAll('"', '""')}"',
        ].join(','));
      }

      // Write to temp file
      final dir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${dir.path}/complaints_$timestamp.csv');
      await file.writeAsString(buffer.toString());

      // Share
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'CampusCare Complaints Export',
        text: 'Complaints export from CampusCare — ${DateTime.now().toString().substring(0, 10)}',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Returns grouped complaints for category-wise display
  static Map<String, List<ComplaintModel>> groupBySubCategory(
      List<ComplaintModel> complaints) {
    final Map<String, List<ComplaintModel>> grouped = {};
    for (final c in complaints) {
      grouped.putIfAbsent(c.subCategory, () => []).add(c);
    }
    return grouped;
  }
}