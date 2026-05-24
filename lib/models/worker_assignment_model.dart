class WorkerAssignment {
  final String workerId;
  final String workerName;
  final String department;
  final String expectedVisit;
  final String notes;
  final DateTime assignedAt;

  const WorkerAssignment({
    required this.workerId,
    required this.workerName,
    required this.department,
    required this.expectedVisit,
    required this.notes,
    required this.assignedAt,
  });

  Map<String, dynamic> toJson() => {
    'workerId': workerId,
    'workerName': workerName,
    'department': department,
    'expectedVisit': expectedVisit,
    'notes': notes,
    'assignedAt': assignedAt.toIso8601String(),
  };

  factory WorkerAssignment.fromJson(Map<String, dynamic> json) => WorkerAssignment(
    workerId: json['workerId'] as String,
    workerName: json['workerName'] as String,
    department: json['department'] as String,
    expectedVisit: json['expectedVisit'] as String,
    notes: json['notes'] as String,
    assignedAt: DateTime.parse(json['assignedAt'] as String),
  );

  String get displayMessage =>
      '$workerName from $department will visit: $expectedVisit';
}