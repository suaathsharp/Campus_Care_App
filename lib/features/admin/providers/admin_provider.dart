import 'package:flutter/material.dart';
import '../../../models/complaint_model.dart';
import '../../../providers/app_state_provider.dart';

class AdminProvider extends ChangeNotifier {
  final AppStateProvider _appState;

  AdminProvider(this._appState) {
    // Listen to app state changes and propagate
    _appState.addListener(_onAppStateChanged);
  }

  void _onAppStateChanged() => notifyListeners();

  @override
  void dispose() {
    _appState.removeListener(_onAppStateChanged);
    super.dispose();
  }

  List<ComplaintModel> get allComplaints => _appState.allComplaints;

  // ── Filter state ─────────────────────────────────────────────────
  String _selectedCategory = 'All';
  ComplaintStatus? _selectedStatus;
  String _selectedSubCategory = 'All';
  String _searchQuery = '';

  String get selectedCategory => _selectedCategory;
  ComplaintStatus? get selectedStatus => _selectedStatus;
  String get selectedSubCategory => _selectedSubCategory;
  String get searchQuery => _searchQuery;

  List<ComplaintModel> get filteredComplaints {
    return _appState.allComplaints.where((c) {
      final matchesCat = _selectedCategory == 'All' ||
          c.category == _selectedCategory;
      final matchesSub = _selectedSubCategory == 'All' ||
          c.subCategory == _selectedSubCategory;
      final matchesStatus =
          _selectedStatus == null || c.status == _selectedStatus;
      
      // Dynamic Search Filtering
      bool matchesSearch = true;
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        matchesSearch = c.title.toLowerCase().contains(query) ||
            (c.roomNumber?.toLowerCase().contains(query) ?? false) ||
            c.submittedBy.toLowerCase().contains(query) ||
            c.category.toLowerCase().contains(query) ||
            c.subCategory.toLowerCase().contains(query) ||
            c.statusLabel.toLowerCase().contains(query);
      }

      return matchesCat && matchesSub && matchesStatus && matchesSearch;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Grouped by sub-category for worker assignment UI
  Map<String, List<ComplaintModel>> get groupedBySubCategory {
    final complaints = filteredComplaints;
    final Map<String, List<ComplaintModel>> grouped = {};
    for (final c in complaints) {
      grouped.putIfAbsent(c.subCategory, () => []).add(c);
    }
    return grouped;
  }

  // ── Stats from AppStateProvider ──────────────────────────────────
  int get totalCount => _appState.adminTotalCount;
  int get pendingCount => _appState.adminPendingCount;
  int get inProgressCount => _appState.adminInProgressCount;
  int get completedCount => _appState.adminCompletedCount;

  // ── Filter actions ───────────────────────────────────────────────
  void setCategoryFilter(String cat) {
    _selectedCategory = cat;
    _selectedSubCategory = 'All';
    notifyListeners();
  }

  void setSubCategoryFilter(String sub) {
    _selectedSubCategory = sub;
    notifyListeners();
  }

  void setStatusFilter(ComplaintStatus? status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategory = 'All';
    _selectedSubCategory = 'All';
    _selectedStatus = null;
    _searchQuery = '';
    notifyListeners();
  }

  // ── Delegate to AppStateProvider ─────────────────────────────────
  void updateComplaintStatus(
    String complaintId, {
    required ComplaintStatus newStatus,
    String? adminNotes,
  }) {
    _appState.updateComplaintStatus(
      complaintId,
      newStatus: newStatus,
      adminNotes: adminNotes,
    );
  }

  void assignWorker(
    String complaintId, {
    required String workerName,
    required String department,
    required String expectedVisit,
    required String notes,
  }) {
    _appState.assignWorker(
      complaintId,
      workerName: workerName,
      department: department,
      expectedVisit: expectedVisit,
      notes: notes,
    );
  }

  ComplaintModel? getComplaintById(String id) =>
      _appState.getComplaintById(id);

  // ── Sub-categories for filter ─────────────────────────────────────
  List<String> get availableSubCategories {
    if (_selectedCategory == 'All') return ['All'];
    final subs = _appState.allComplaints
        .where((c) => c.category == _selectedCategory)
        .map((c) => c.subCategory)
        .toSet()
        .toList();
    return ['All', ...subs];
  }
}