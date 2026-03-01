// ─── Form 1: Employee Personal Info ──────────────────────────────────────────
// Covers: Text, Email, Phone, Number, Dropdown, Radio, Checkbox, Date picker, Switch

class EmployeeInfoEntity {
  final int? id;
  final String userId;

  // Text fields
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String pincode;

  // Number field
  final int age;

  // Dropdown
  final String department;
  final String designation;
  final String employmentType;   // Full-time / Part-time / Contract

  // Radio
  final String gender;           // Male / Female / Other

  // Date picker
  final DateTime dateOfBirth;
  final DateTime joiningDate;

  // Switch / Toggle
  final bool isRemoteWorker;
  final bool hasHealthInsurance;

  // Multi-select Checkboxes
  final List<String> skills;

  final DateTime createdAt;

  const EmployeeInfoEntity({
    this.id,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.pincode,
    required this.age,
    required this.department,
    required this.designation,
    required this.employmentType,
    required this.gender,
    required this.dateOfBirth,
    required this.joiningDate,
    required this.isRemoteWorker,
    required this.hasHealthInsurance,
    required this.skills,
    required this.createdAt,
  });
}

// ─── Form 2: Leave Request ────────────────────────────────────────────────────
// Covers: Dropdown, Date range picker, Textarea, Radio, Slider, Checkbox, File note

class LeaveRequestEntity {
  final int? id;
  final String userId;
  final String employeeName;

  // Dropdown
  final String leaveType;        // Sick / Casual / Earned / Maternity / Paternity

  // Date range
  final DateTime fromDate;
  final DateTime toDate;

  // Computed
  int get totalDays => toDate.difference(fromDate).inDays + 1;

  // Radio
  final String halfDay;          // Full Day / First Half / Second Half

  // Textarea
  final String reason;
  final String contactDuringLeave;

  // Slider (urgency 1-5)
  final double urgencyLevel;

  // Checkbox
  final bool handoverCompleted;
  final bool notifiedManager;
  final bool backupAssigned;

  // Status (set by system)
  final String status;           // Pending / Approved / Rejected

  final DateTime submittedAt;

  const LeaveRequestEntity({
    this.id,
    required this.userId,
    required this.employeeName,
    required this.leaveType,
    required this.fromDate,
    required this.toDate,
    required this.halfDay,
    required this.reason,
    required this.contactDuringLeave,
    required this.urgencyLevel,
    required this.handoverCompleted,
    required this.notifiedManager,
    required this.backupAssigned,
    this.status = 'Pending',
    required this.submittedAt,
  });
}
