import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../auth/presentation/notifiers/auth_notifier.dart';
import '../../domain/entities/form_entities.dart';
import '../notifiers/forms_notifier.dart';

class LeaveRequestFormPage extends ConsumerStatefulWidget {
  const LeaveRequestFormPage({super.key});

  @override
  ConsumerState<LeaveRequestFormPage> createState() =>
      _LeaveRequestFormPageState();
}

class _LeaveRequestFormPageState
    extends ConsumerState<LeaveRequestFormPage> {
  final _formKey     = GlobalKey<FormState>();
  bool _submitting   = false;

  // ── Dropdown ──
  String? _leaveType;

  // ── Date range ──
  DateTime? _fromDate;
  DateTime? _toDate;

  // ── Radio ──
  String _halfDay = 'Full Day';

  // ── Textareas ──
  final _reasonCtrl  = TextEditingController();
  final _contactCtrl = TextEditingController();

  // ── Slider ──
  double _urgency = 3;

  // ── Checkboxes ──
  bool _handoverDone    = false;
  bool _notifiedManager = false;
  bool _backupAssigned  = false;

  static const _leaveTypes = [
    'Sick Leave',
    'Casual Leave',
    'Earned Leave',
    'Maternity Leave',
    'Paternity Leave',
    'Bereavement Leave',
    'Unpaid Leave',
  ];

  static const _halfDayOptions = [
    'Full Day',
    'First Half',
    'Second Half',
  ];

  @override
  void dispose() {
    _reasonCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  int get _totalDays {
    if (_fromDate == null || _toDate == null) return 0;
    return _toDate!.difference(_fromDate!).inDays + 1;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_leaveType == null) {
      context.showSnack('Please select leave type', error: true); return;
    }
    if (_fromDate == null || _toDate == null) {
      context.showSnack('Please select leave dates', error: true); return;
    }
    if (_toDate!.isBefore(_fromDate!)) {
      context.showSnack('End date must be after start date', error: true); return;
    }

    final auth = ref.read(authNotifierProvider);
    if (auth is! AuthAuthenticated) return;

    setState(() => _submitting = true);

    final entity = LeaveRequestEntity(
      userId:              auth.user.uid,
      employeeName:        auth.user.name,
      leaveType:           _leaveType!,
      fromDate:            _fromDate!,
      toDate:              _toDate!,
      halfDay:             _halfDay,
      reason:              _reasonCtrl.text.trim(),
      contactDuringLeave:  _contactCtrl.text.trim(),
      urgencyLevel:        _urgency,
      handoverCompleted:   _handoverDone,
      notifiedManager:     _notifiedManager,
      backupAssigned:      _backupAssigned,
      status:              'Pending',
      submittedAt:         DateTime.now(),
    );

    final ok = await ref
        .read(leaveRequestNotifierProvider.notifier)
        .submit(entity);

    if (!mounted) return;
    setState(() => _submitting = false);

    if (ok) {
      _showSuccess();
    } else {
      context.showSnack('Failed to save. Please try again.', error: true);
    }
  }

  void _showSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72, height: 72,
              decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7), shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded,
                  color: AppColors.success, size: 40),
            ),
            const SizedBox(height: AppDimensions.md),
            Text('Request Submitted!',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: AppDimensions.xs),
            Text(
              'Your leave request for $_totalDays day(s) has been saved.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () { Navigator.pop(context); context.pop(); },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leave Request')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── SECTION 1: Leave Type ──────────────────────────────────
              FormSection(
                title: 'Leave Details',
                icon: Icons.event_busy_outlined,
                children: [

                  // DROPDOWN
                  LabeledDropdown<String>(
                    label: 'Leave Type *',
                    value: _leaveType,
                    items: _leaveTypes,
                    itemLabel: (v) => v,
                    icon: Icons.category_outlined,
                    onChanged: (v) => setState(() => _leaveType = v),
                    validator: (v) =>
                        v == null ? 'Please select leave type' : null,
                  ),
                  const SizedBox(height: AppDimensions.lg),

                  // DATE RANGE PICKERS
                  Row(children: [
                    Expanded(
                      child: DatePickerField(
                        label: 'From Date *',
                        value: _fromDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                        icon: Icons.today_outlined,
                        validator: (_) =>
                            _fromDate == null ? 'Required' : null,
                        onPicked: (v) {
                          setState(() {
                            _fromDate = v;
                            if (_toDate != null && _toDate!.isBefore(v)) {
                              _toDate = v;
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: AppDimensions.md),
                    Expanded(
                      child: DatePickerField(
                        label: 'To Date *',
                        value: _toDate,
                        firstDate: _fromDate ?? DateTime.now(),
                        lastDate: DateTime(2100),
                        icon: Icons.event_outlined,
                        validator: (_) =>
                            _toDate == null ? 'Required' : null,
                        onPicked: (v) => setState(() => _toDate = v),
                      ),
                    ),
                  ]),

                  // Days summary chip
                  if (_totalDays > 0) ...[
                    const SizedBox(height: AppDimensions.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.md,
                          vertical: AppDimensions.sm),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusMd),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.info_outline,
                              color: AppColors.primary, size: 16),
                          const SizedBox(width: AppDimensions.xs),
                          Text(
                            'Total: $_totalDays working day(s)',
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: AppDimensions.xl),
              const Divider(),
              const SizedBox(height: AppDimensions.lg),

              // ── SECTION 2: Half Day Radio ─────────────────────────────
              FormSection(
                title: 'Leave Duration',
                icon: Icons.access_time_outlined,
                children: [
                  ..._halfDayOptions.map((opt) => RadioListTile<String>(
                        value: opt,
                        groupValue: _halfDay,
                        onChanged: (v) => setState(() => _halfDay = v!),
                        title: Text(opt),
                        activeColor: AppColors.primary,
                        contentPadding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      )),
                ],
              ),

              const SizedBox(height: AppDimensions.xl),
              const Divider(),
              const SizedBox(height: AppDimensions.lg),

              // ── SECTION 3: Reason & Contact (Textarea) ────────────────
              FormSection(
                title: 'Reason & Contact',
                icon: Icons.notes_rounded,
                children: [

                  // TEXTAREA
                  AppField(
                    controller: _reasonCtrl,
                    label: 'Reason for Leave *',
                    hint: 'Briefly explain why you need this leave...',
                    icon: Icons.edit_note_rounded,
                    maxLines: 4,
                    capitalization: TextCapitalization.sentences,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Reason is required';
                      }
                      if (v.trim().length < 10) {
                        return 'Please provide more detail (min 10 chars)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppDimensions.md),

                  // TEXTAREA 2
                  AppField(
                    controller: _contactCtrl,
                    label: 'Emergency Contact During Leave',
                    hint: 'Phone number or alternate email...',
                    icon: Icons.contact_phone_outlined,
                    maxLines: 2,
                    keyboardType: TextInputType.text,
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.xl),
              const Divider(),
              const SizedBox(height: AppDimensions.lg),

              // ── SECTION 4: Urgency Slider ─────────────────────────────
              FormSection(
                title: 'Urgency Level',
                subtitle: 'How urgent is this leave?',
                icon: Icons.priority_high_rounded,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Low',
                          style: TextStyle(color: AppColors.textSecondary)),
                      _urgencyLabel(_urgency),
                      const Text('High',
                          style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                  Slider(
                    value: _urgency,
                    min: 1,
                    max: 5,
                    divisions: 4,
                    activeColor: _urgencyColor(_urgency),
                    onChanged: (v) => setState(() => _urgency = v),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [1, 2, 3, 4, 5]
                        .map((i) => Text('$i',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 12)))
                        .toList(),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.xl),
              const Divider(),
              const SizedBox(height: AppDimensions.lg),

              // ── SECTION 5: Handover Checkboxes ────────────────────────
              FormSection(
                title: 'Pre-Leave Checklist',
                subtitle: 'Confirm before submitting',
                icon: Icons.checklist_rounded,
                children: [
                  _buildCheckTile(
                    title: 'Work handover completed',
                    subtitle: 'Pending tasks assigned to teammates',
                    value: _handoverDone,
                    onChanged: (v) => setState(() => _handoverDone = v!),
                  ),
                  _buildCheckTile(
                    title: 'Manager notified',
                    subtitle: 'Direct manager is aware of the leave',
                    value: _notifiedManager,
                    onChanged: (v) => setState(() => _notifiedManager = v!),
                  ),
                  _buildCheckTile(
                    title: 'Backup assigned',
                    subtitle: 'A backup person is covering your duties',
                    value: _backupAssigned,
                    onChanged: (v) => setState(() => _backupAssigned = v!),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.xl),

              // ── SUBMIT ─────────────────────────────────────────────────
              AppButton(
                label: 'Submit Leave Request',
                loading: _submitting,
                icon: Icons.send_rounded,
                onPressed: _submitting ? null : _submit,
              ),
              const SizedBox(height: AppDimensions.xxl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckTile({
    required String title,
    required String subtitle,
    required bool value,
    required void Function(bool?) onChanged,
  }) {
    return CheckboxListTile(
      value: value,
      onChanged: onChanged,
      title: Text(title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle,
          style: const TextStyle(
              fontSize: 12, color: AppColors.textSecondary)),
      activeColor: AppColors.primary,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      visualDensity: VisualDensity.compact,
    );
  }

  Color _urgencyColor(double v) {
    if (v <= 2) return AppColors.success;
    if (v <= 3) return AppColors.warning;
    return AppColors.error;
  }

  Widget _urgencyLabel(double v) {
    final label = switch (v.round()) {
      1 => 'Minimal',
      2 => 'Low',
      3 => 'Medium',
      4 => 'High',
      _ => 'Critical',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _urgencyColor(v).withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        border: Border.all(color: _urgencyColor(v).withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: _urgencyColor(v),
            fontWeight: FontWeight.w700,
            fontSize: 13),
      ),
    );
  }
}
