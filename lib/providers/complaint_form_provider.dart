import 'package:flutter/material.dart';
import '../models/complaint_model.dart';

class ComplaintFormProvider extends ChangeNotifier {
  String _category = '';
  String _subCategory = '';
  String _title = '';
  String _description = '';
  bool _isAnonymous = false;
  bool _isSubmitting = false;
  final List<String> _mediaPaths = []; // local file paths

  // Category-specific fields
  String _roomNumber = '';
  String _hostelBlock = '';
  String _foodItem = '';
  String _incidentDate = '';
  String _incidentLocation = '';
  List<String> _selectedReceivers = [];
  ComplaintUrgency _urgency = ComplaintUrgency.medium;

  String get category => _category;
  String get subCategory => _subCategory;
  String get title => _title;
  String get description => _description;
  bool get isAnonymous => _isAnonymous;
  bool get isSubmitting => _isSubmitting;
  List<String> get mediaPaths => List.unmodifiable(_mediaPaths);
  bool get isBehaviorCategory => _category.toLowerCase() == 'behavior';
  bool get isHostelCategory => _category.toLowerCase() == 'hostel';
  bool get isCanteenCategory => _category.toLowerCase() == 'canteen';

  String get roomNumber => _roomNumber;
  String get hostelBlock => _hostelBlock;
  String get foodItem => _foodItem;
  String get incidentDate => _incidentDate;
  String get incidentLocation => _incidentLocation;
  List<String> get selectedReceivers => _selectedReceivers;
  ComplaintUrgency get urgency => _urgency;

  /// "Others" sub-category requires title
  bool get isTitleRequired {
    final lower = _subCategory.toLowerCase();
    return lower == 'others' || lower == 'other issues';
  }

  void setCategory(String category) {
    _category = category;
    _subCategory = '';
    _isAnonymous = false;
    _selectedReceivers = [];
    notifyListeners();
  }

  void setSubCategory(String sub) {
    _subCategory = sub;
    notifyListeners();
  }

  void setTitle(String value) {
    _title = value;
    notifyListeners();
  }

  void setDescription(String value) {
    _description = value;
    notifyListeners();
  }

  void toggleAnonymous(bool value) {
    _isAnonymous = value;
    notifyListeners();
  }

  void addMedia(String path) {
    _mediaPaths.add(path);
    notifyListeners();
  }

  void removeMedia(String path) {
    _mediaPaths.remove(path);
    notifyListeners();
  }

  // Setters for new fields
  void setRoomNumber(String value) { _roomNumber = value; notifyListeners(); }
  void setHostelBlock(String value) { _hostelBlock = value; notifyListeners(); }
  void setFoodItem(String value) { _foodItem = value; notifyListeners(); }
  void setIncidentDate(String value) { _incidentDate = value; notifyListeners(); }
  void setIncidentLocation(String value) { _incidentLocation = value; notifyListeners(); }
  void setUrgency(ComplaintUrgency value) { _urgency = value; notifyListeners(); }
  
  void toggleReceiver(String receiver) {
    if (_selectedReceivers.contains(receiver)) {
      _selectedReceivers.remove(receiver);
    } else {
      _selectedReceivers.add(receiver);
    }
    notifyListeners();
  }

  String? validate() {
    if (_category.isEmpty) return 'Please select a category';
    if (_subCategory.isEmpty) return 'Please select a sub-category';
    
    if (isHostelCategory) {
      if (_roomNumber.trim().isEmpty) return 'Room number is required';
      if (_hostelBlock.trim().isEmpty) return 'Hostel block is required';
    }

    if (isCanteenCategory) {
      if (_foodItem.trim().isEmpty) return 'Food item name is required';
      if (_selectedReceivers.isEmpty) return 'Please select at least one receiver';
    }

    if (isBehaviorCategory) {
      if (_incidentLocation.trim().isEmpty) return 'Incident location is required';
      if (_selectedReceivers.isEmpty) return 'Please select at least one target authority';
    }

    if (isTitleRequired && _title.trim().isEmpty) {
      return 'Complaint title is required for "Others" category';
    }
    if (_description.trim().isEmpty) return 'Please describe the issue';
    if (_description.trim().length < 10) {
      return 'Description must be at least 10 characters';
    }
    return null; // valid
  }

  void setSubmitting(bool value) {
    _isSubmitting = value;
    notifyListeners();
  }

  /// Auto-generate title if not required and not provided
  String get effectiveTitle {
    if (_title.trim().isNotEmpty) return _title.trim();
    if (isHostelCategory) return '$_subCategory - Room $_roomNumber';
    if (isCanteenCategory) return '$_subCategory: $_foodItem';
    return '$_subCategory Issue';
  }

  void reset() {
    _category = '';
    _subCategory = '';
    _title = '';
    _description = '';
    _isAnonymous = false;
    _isSubmitting = false;
    _mediaPaths.clear();
    _roomNumber = '';
    _hostelBlock = '';
    _foodItem = '';
    _incidentDate = '';
    _incidentLocation = '';
    _selectedReceivers = [];
    _urgency = ComplaintUrgency.medium;
    notifyListeners();
  }
}
