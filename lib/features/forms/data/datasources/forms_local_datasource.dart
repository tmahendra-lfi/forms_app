import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../domain/entities/form_entities.dart';

class FormsLocalDatasource {
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path   = join(dbPath, 'enterprise_forms.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Table 1: Employee Info
        await db.execute('''
          CREATE TABLE employee_info (
            id                 INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id            TEXT NOT NULL,
            full_name          TEXT NOT NULL,
            email              TEXT NOT NULL,
            phone              TEXT NOT NULL,
            address            TEXT NOT NULL,
            city               TEXT NOT NULL,
            pincode            TEXT NOT NULL,
            age                INTEGER NOT NULL,
            department         TEXT NOT NULL,
            designation        TEXT NOT NULL,
            employment_type    TEXT NOT NULL,
            gender             TEXT NOT NULL,
            date_of_birth      TEXT NOT NULL,
            joining_date       TEXT NOT NULL,
            is_remote_worker   INTEGER NOT NULL DEFAULT 0,
            has_health_ins     INTEGER NOT NULL DEFAULT 0,
            skills             TEXT NOT NULL,
            created_at         TEXT NOT NULL
          )
        ''');

        // Table 2: Leave Request
        await db.execute('''
          CREATE TABLE leave_request (
            id                    INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id               TEXT NOT NULL,
            employee_name         TEXT NOT NULL,
            leave_type            TEXT NOT NULL,
            from_date             TEXT NOT NULL,
            to_date               TEXT NOT NULL,
            half_day              TEXT NOT NULL,
            reason                TEXT NOT NULL,
            contact_during_leave  TEXT NOT NULL,
            urgency_level         REAL NOT NULL,
            handover_completed    INTEGER NOT NULL DEFAULT 0,
            notified_manager      INTEGER NOT NULL DEFAULT 0,
            backup_assigned       INTEGER NOT NULL DEFAULT 0,
            status                TEXT NOT NULL DEFAULT 'Pending',
            submitted_at          TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // ─── Employee Info CRUD ───────────────────────────────────────────────────

  Future<int> insertEmployeeInfo(EmployeeInfoEntity e) async {
    final db = await database;
    return db.insert('employee_info', {
      'user_id':          e.userId,
      'full_name':        e.fullName,
      'email':            e.email,
      'phone':            e.phone,
      'address':          e.address,
      'city':             e.city,
      'pincode':          e.pincode,
      'age':              e.age,
      'department':       e.department,
      'designation':      e.designation,
      'employment_type':  e.employmentType,
      'gender':           e.gender,
      'date_of_birth':    e.dateOfBirth.toIso8601String(),
      'joining_date':     e.joiningDate.toIso8601String(),
      'is_remote_worker': e.isRemoteWorker ? 1 : 0,
      'has_health_ins':   e.hasHealthInsurance ? 1 : 0,
      'skills':           e.skills.join(','),
      'created_at':       e.createdAt.toIso8601String(),
    });
  }

  Future<List<EmployeeInfoEntity>> getEmployeeInfoByUser(String userId) async {
    final db   = await database;
    final rows = await db.query(
      'employee_info',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return rows.map(_rowToEmployee).toList();
  }

  Future<int> deleteEmployeeInfo(int id) async {
    final db = await database;
    return db.delete('employee_info', where: 'id = ?', whereArgs: [id]);
  }

  EmployeeInfoEntity _rowToEmployee(Map<String, dynamic> row) {
    return EmployeeInfoEntity(
      id:                 row['id'] as int,
      userId:             row['user_id'] as String,
      fullName:           row['full_name'] as String,
      email:              row['email'] as String,
      phone:              row['phone'] as String,
      address:            row['address'] as String,
      city:               row['city'] as String,
      pincode:            row['pincode'] as String,
      age:                row['age'] as int,
      department:         row['department'] as String,
      designation:        row['designation'] as String,
      employmentType:     row['employment_type'] as String,
      gender:             row['gender'] as String,
      dateOfBirth:        DateTime.parse(row['date_of_birth'] as String),
      joiningDate:        DateTime.parse(row['joining_date'] as String),
      isRemoteWorker:     (row['is_remote_worker'] as int) == 1,
      hasHealthInsurance: (row['has_health_ins'] as int) == 1,
      skills:             (row['skills'] as String).isEmpty
                            ? []
                            : (row['skills'] as String).split(','),
      createdAt:          DateTime.parse(row['created_at'] as String),
    );
  }

  // ─── Leave Request CRUD ───────────────────────────────────────────────────

  Future<int> insertLeaveRequest(LeaveRequestEntity l) async {
    final db = await database;
    return db.insert('leave_request', {
      'user_id':               l.userId,
      'employee_name':         l.employeeName,
      'leave_type':            l.leaveType,
      'from_date':             l.fromDate.toIso8601String(),
      'to_date':               l.toDate.toIso8601String(),
      'half_day':              l.halfDay,
      'reason':                l.reason,
      'contact_during_leave':  l.contactDuringLeave,
      'urgency_level':         l.urgencyLevel,
      'handover_completed':    l.handoverCompleted ? 1 : 0,
      'notified_manager':      l.notifiedManager ? 1 : 0,
      'backup_assigned':       l.backupAssigned ? 1 : 0,
      'status':                l.status,
      'submitted_at':          l.submittedAt.toIso8601String(),
    });
  }

  Future<List<LeaveRequestEntity>> getLeaveRequestsByUser(String userId) async {
    final db   = await database;
    final rows = await db.query(
      'leave_request',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'submitted_at DESC',
    );
    return rows.map(_rowToLeave).toList();
  }

  Future<int> deleteLeaveRequest(int id) async {
    final db = await database;
    return db.delete('leave_request', where: 'id = ?', whereArgs: [id]);
  }

  LeaveRequestEntity _rowToLeave(Map<String, dynamic> row) {
    return LeaveRequestEntity(
      id:                  row['id'] as int,
      userId:              row['user_id'] as String,
      employeeName:        row['employee_name'] as String,
      leaveType:           row['leave_type'] as String,
      fromDate:            DateTime.parse(row['from_date'] as String),
      toDate:              DateTime.parse(row['to_date'] as String),
      halfDay:             row['half_day'] as String,
      reason:              row['reason'] as String,
      contactDuringLeave:  row['contact_during_leave'] as String,
      urgencyLevel:        (row['urgency_level'] as num).toDouble(),
      handoverCompleted:   (row['handover_completed'] as int) == 1,
      notifiedManager:     (row['notified_manager'] as int) == 1,
      backupAssigned:      (row['backup_assigned'] as int) == 1,
      status:              row['status'] as String,
      submittedAt:         DateTime.parse(row['submitted_at'] as String),
    );
  }
}
