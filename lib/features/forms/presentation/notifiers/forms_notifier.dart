import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/form_entities.dart';
import '../../data/datasources/forms_local_datasource.dart';

// ─── Datasource Provider ──────────────────────────────────────────────────────

final formsDatasourceProvider = Provider<FormsLocalDatasource>(
  (ref) => FormsLocalDatasource(),
);

// ─── Employee Info State ──────────────────────────────────────────────────────

sealed class EmployeeInfoState { const EmployeeInfoState(); }
class EmpInitial  extends EmployeeInfoState { const EmpInitial(); }
class EmpLoading  extends EmployeeInfoState { const EmpLoading(); }
class EmpLoaded   extends EmployeeInfoState {
  final List<EmployeeInfoEntity> items;
  const EmpLoaded(this.items);
}
class EmpError    extends EmployeeInfoState {
  final String message;
  const EmpError(this.message);
}
class EmpSuccess  extends EmployeeInfoState {
  final String message;
  const EmpSuccess(this.message);
}

// ─── Employee Info Notifier ───────────────────────────────────────────────────

final employeeInfoNotifierProvider =
    StateNotifierProvider<EmployeeInfoNotifier, EmployeeInfoState>((ref) {
  return EmployeeInfoNotifier(ref.read(formsDatasourceProvider));
});

class EmployeeInfoNotifier extends StateNotifier<EmployeeInfoState> {
  final FormsLocalDatasource _ds;
  EmployeeInfoNotifier(this._ds) : super(const EmpInitial());

  Future<void> load(String userId) async {
    state = const EmpLoading();
    try {
      final items = await _ds.getEmployeeInfoByUser(userId);
      state = EmpLoaded(items);
    } catch (e) {
      state = EmpError(e.toString());
    }
  }

  Future<bool> submit(EmployeeInfoEntity entity) async {
    try {
      await _ds.insertEmployeeInfo(entity);
      // Reload list
      final items = await _ds.getEmployeeInfoByUser(entity.userId);
      state = EmpLoaded(items);
      return true;
    } catch (e) {
      state = EmpError(e.toString());
      return false;
    }
  }

  Future<void> delete(int id, String userId) async {
    await _ds.deleteEmployeeInfo(id);
    final items = await _ds.getEmployeeInfoByUser(userId);
    state = EmpLoaded(items);
  }
}

// ─── Leave Request State ──────────────────────────────────────────────────────

sealed class LeaveState { const LeaveState(); }
class LeaveInitial extends LeaveState { const LeaveInitial(); }
class LeaveLoading extends LeaveState { const LeaveLoading(); }
class LeaveLoaded  extends LeaveState {
  final List<LeaveRequestEntity> items;
  const LeaveLoaded(this.items);
}
class LeaveError   extends LeaveState {
  final String message;
  const LeaveError(this.message);
}
class LeaveSuccess extends LeaveState {
  final String message;
  const LeaveSuccess(this.message);
}

// ─── Leave Request Notifier ───────────────────────────────────────────────────

final leaveRequestNotifierProvider =
    StateNotifierProvider<LeaveRequestNotifier, LeaveState>((ref) {
  return LeaveRequestNotifier(ref.read(formsDatasourceProvider));
});

class LeaveRequestNotifier extends StateNotifier<LeaveState> {
  final FormsLocalDatasource _ds;
  LeaveRequestNotifier(this._ds) : super(const LeaveInitial());

  Future<void> load(String userId) async {
    state = const LeaveLoading();
    try {
      final items = await _ds.getLeaveRequestsByUser(userId);
      state = LeaveLoaded(items);
    } catch (e) {
      state = LeaveError(e.toString());
    }
  }

  Future<bool> submit(LeaveRequestEntity entity) async {
    try {
      await _ds.insertLeaveRequest(entity);
      final items = await _ds.getLeaveRequestsByUser(entity.userId);
      state = LeaveLoaded(items);
      return true;
    } catch (e) {
      state = LeaveError(e.toString());
      return false;
    }
  }

  Future<void> delete(int id, String userId) async {
    await _ds.deleteLeaveRequest(id);
    final items = await _ds.getLeaveRequestsByUser(userId);
    state = LeaveLoaded(items);
  }
}
