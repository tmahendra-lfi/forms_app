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

class EmployeeInfoFormPage extends ConsumerStatefulWidget {
  const EmployeeInfoFormPage({super.key});

  @override
  ConsumerState<EmployeeInfoFormPage> createState() =>
      _EmployeeInfoFormPageState();
}

class _EmployeeInfoFormPageState extends ConsumerState<EmployeeInfoFormPage> {
  final _formKey = GlobalKey<FormState>();
  int _step = 0;
  bool _submitting = false;

  // ── Text controllers ──
  final _nameCtrl        = TextEditingController();
  final _emailCtrl       = TextEditingController();
  final _phoneCtrl       = TextEditingController();
  final _addressCtrl     = TextEditingController();
  final _cityCtrl        = TextEditingController();
  final _pincodeCtrl     = TextEditingController();
  final _ageCtrl         = TextEditingController();
  final _designationCtrl = TextEditingController();

  // ── Dropdown values ──
  String? _department;
  String? _employmentType;

  // ── Radio ──
  String _gender = 'Male';

  // ── Dates ──
  DateTime? _dob;
  DateTime? _joiningDate;

  // ── Switches ──
  bool _isRemote       = false;
  bool _hasHealthIns   = false;

  // ── Multi-checkbox skills ──
  final List<String> _allSkills = [
    'Flutter', 'Dart', 'React', 'Node.js',
    'Python', 'SQL', 'Figma', 'Project Management',
  ];
  final Set<String> _selectedSkills = {};

  static const _departments = [
    'Engineering', 'Product', 'Design',
    'Marketing', 'Sales', 'HR', 'Finance', 'Operations',
  ];
  static const _empTypes = ['Full-time', 'Part-time', 'Contract', 'Intern'];
  static const _genders  = ['Male', 'Female', 'Other', 'Prefer not to say'];

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _phoneCtrl.dispose();
    _addressCtrl.dispose(); _cityCtrl.dispose(); _pincodeCtrl.dispose();
    _ageCtrl.dispose(); _designationCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dob == null || _joiningDate == null) {
      context.showSnack('Please select both dates', error: true);
      return;
    }
    if (_department == null || _employmentType == null) {
      context.showSnack('Please fill all dropdowns', error: true);
      return;
    }

    final auth = ref.read(authNotifierProvider);
    if (auth is! AuthAuthenticated) return;

    setState(() => _submitting = true);

    final entity = EmployeeInfoEntity(
      userId:             auth.user.uid,
      fullName:           _nameCtrl.text.trim(),
      email:              _emailCtrl.text.trim(),
      phone:              _phoneCtrl.text.trim(),
      address:            _addressCtrl.text.trim(),
      city:               _cityCtrl.text.trim(),
      pincode:            _pincodeCtrl.text.trim(),
      age:                int.parse(_ageCtrl.text.trim()),
      department:         _department!,
      designation:        _designationCtrl.text.trim(),
      employmentType:     _employmentType!,
      gender:             _gender,
      dateOfBirth:        _dob!,
      joiningDate:        _joiningDate!,
      isRemoteWorker:     _isRemote,
      hasHealthInsurance: _hasHealthIns,
      skills:             _selectedSkills.toList(),
      createdAt:          DateTime.now(),
    );

    final ok = await ref
        .read(employeeInfoNotifierProvider.notifier)
        .submit(entity);

    if (!mounted) return;
    setState(() => _submitting = false);

    if (ok) {
      _showSuccessDialog();
    } else {
      context.showSnack('Failed to save. Please try again.', error: true);
    }
  }

  void _showSuccessDialog() {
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
            Text('Saved!', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: AppDimensions.xs),
            const Text(
              'Employee info saved to your device.',
              textAlign: TextAlign.center,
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
      appBar: AppBar(
        title: const Text('Employee Information'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (_step + 1) / 3,
            backgroundColor: AppColors.border,
            color: AppColors.primary,
            minHeight: 4,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: IndexedStack(
          index: _step,
          children: [
            _StepPersonal(
              nameCtrl: _nameCtrl,
              emailCtrl: _emailCtrl,
              phoneCtrl: _phoneCtrl,
              ageCtrl: _ageCtrl,
              gender: _gender,
              dob: _dob,
              onGenderChanged: (v) => setState(() => _gender = v),
              onDobPicked: (v) => setState(() => _dob = v),
            ),
            _StepWork(
              addressCtrl: _addressCtrl,
              cityCtrl: _cityCtrl,
              pincodeCtrl: _pincodeCtrl,
              designationCtrl: _designationCtrl,
              department: _department,
              employmentType: _employmentType,
              joiningDate: _joiningDate,
              onDeptChanged: (v) => setState(() => _department = v),
              onEmpTypeChanged: (v) => setState(() => _employmentType = v),
              onJoiningDatePicked: (v) => setState(() => _joiningDate = v),
            ),
            _StepPreferences(
              isRemote: _isRemote,
              hasHealthIns: _hasHealthIns,
              allSkills: _allSkills,
              selectedSkills: _selectedSkills,
              onRemoteChanged: (v) => setState(() => _isRemote = v),
              onHealthInsChanged: (v) => setState(() => _hasHealthIns = v),
              onSkillToggled: (skill) => setState(() {
                if (_selectedSkills.contains(skill)) {
                  _selectedSkills.remove(skill);
                } else {
                  _selectedSkills.add(skill);
                }
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (_step > 0)
            Expanded(
              child: AppButton(
                label: 'Back',
                outlined: true,
                onPressed: () => setState(() => _step--),
              ),
            ),
          if (_step > 0) const SizedBox(width: AppDimensions.md),
          Expanded(
            flex: 2,
            child: AppButton(
              label: _step < 2 ? 'Next  →' : 'Submit',
              loading: _submitting,
              onPressed: _submitting
                  ? null
                  : () {
                      if (_step < 2) {
                        setState(() => _step++);
                      } else {
                        _submit();
                      }
                    },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Step 1: Personal Details ─────────────────────────────────────────────────

class _StepPersonal extends StatelessWidget {
  final TextEditingController nameCtrl, emailCtrl, phoneCtrl, ageCtrl;
  final String gender;
  final DateTime? dob;
  final void Function(String) onGenderChanged;
  final void Function(DateTime) onDobPicked;

  const _StepPersonal({
    required this.nameCtrl, required this.emailCtrl,
    required this.phoneCtrl, required this.ageCtrl,
    required this.gender, required this.dob,
    required this.onGenderChanged, required this.onDobPicked,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepHeader(context, '1 of 3', 'Personal Details',
              'Basic identity and contact information'),
          const SizedBox(height: AppDimensions.lg),

          // ── TEXT FIELDS ──
          FormSection(
            title: 'Basic Info',
            icon: Icons.person_outline_rounded,
            children: [
              AppField(
                controller: nameCtrl,
                label: 'Full Name *',
                hint: 'As per official documents',
                icon: Icons.badge_outlined,
                capitalization: TextCapitalization.words,
                action: TextInputAction.next,
                validator: Validators.name,
              ),
              const SizedBox(height: AppDimensions.md),
              AppField(
                controller: emailCtrl,
                label: 'Email Address *',
                hint: 'work@company.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                action: TextInputAction.next,
                validator: Validators.email,
              ),
              const SizedBox(height: AppDimensions.md),
              AppField(
                controller: phoneCtrl,
                label: 'Phone Number *',
                hint: '+91 98765 43210',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                action: TextInputAction.next,
                validator: Validators.phone,
              ),
              const SizedBox(height: AppDimensions.md),

              // ── NUMBER FIELD ──
              AppField(
                controller: ageCtrl,
                label: 'Age *',
                hint: 'e.g. 28',
                icon: Icons.cake_outlined,
                keyboardType: TextInputType.number,
                action: TextInputAction.done,
                validator: (v) {
                  final err = Validators.number(v, 'Age');
                  if (err != null) return err;
                  final age = int.parse(v!.trim());
                  if (age < 18 || age > 70) return 'Age must be between 18–70';
                  return null;
                },
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.xl),
          const Divider(),
          const SizedBox(height: AppDimensions.lg),

          // ── DATE PICKER ──
          FormSection(
            title: 'Date of Birth',
            icon: Icons.calendar_month_outlined,
            children: [
              DatePickerField(
                label: 'Date of Birth *',
                value: dob,
                lastDate: DateTime.now().subtract(const Duration(days: 6570)),
                validator: (_) => dob == null ? 'Please select date of birth' : null,
                onPicked: onDobPicked,
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.xl),
          const Divider(),
          const SizedBox(height: AppDimensions.lg),

          // ── RADIO BUTTONS ──
          FormSection(
            title: 'Gender',
            icon: Icons.wc_rounded,
            children: [
              ...['Male', 'Female', 'Other', 'Prefer not to say'].map(
                (g) => RadioListTile<String>(
                  value: g,
                  groupValue: gender,
                  onChanged: (v) => onGenderChanged(v!),
                  title: Text(g),
                  activeColor: AppColors.primary,
                  contentPadding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.xl),
        ],
      ),
    );
  }
}

// ─── Step 2: Work Details ─────────────────────────────────────────────────────

class _StepWork extends StatelessWidget {
  final TextEditingController addressCtrl, cityCtrl, pincodeCtrl, designationCtrl;
  final String? department, employmentType;
  final DateTime? joiningDate;
  final void Function(String?) onDeptChanged;
  final void Function(String?) onEmpTypeChanged;
  final void Function(DateTime) onJoiningDatePicked;

  const _StepWork({
    required this.addressCtrl, required this.cityCtrl,
    required this.pincodeCtrl, required this.designationCtrl,
    required this.department, required this.employmentType,
    required this.joiningDate,
    required this.onDeptChanged, required this.onEmpTypeChanged,
    required this.onJoiningDatePicked,
  });

  static const _departments = [
    'Engineering', 'Product', 'Design',
    'Marketing', 'Sales', 'HR', 'Finance', 'Operations',
  ];
  static const _empTypes = ['Full-time', 'Part-time', 'Contract', 'Intern'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepHeader(context, '2 of 3', 'Work Details',
              'Employment and location information'),
          const SizedBox(height: AppDimensions.lg),

          // ── DROPDOWNS ──
          FormSection(
            title: 'Employment',
            icon: Icons.work_outline_rounded,
            children: [
              LabeledDropdown<String>(
                label: 'Department *',
                value: department,
                items: _departments,
                itemLabel: (v) => v,
                icon: Icons.business_outlined,
                onChanged: onDeptChanged,
                validator: (v) => v == null ? 'Please select a department' : null,
              ),
              const SizedBox(height: AppDimensions.md),
              AppField(
                controller: designationCtrl,
                label: 'Designation *',
                hint: 'e.g. Senior Developer',
                icon: Icons.title_rounded,
                capitalization: TextCapitalization.words,
                action: TextInputAction.next,
                validator: (v) => Validators.required(v, 'Designation'),
              ),
              const SizedBox(height: AppDimensions.md),

              // ── DROPDOWN ──
              LabeledDropdown<String>(
                label: 'Employment Type *',
                value: employmentType,
                items: _empTypes,
                itemLabel: (v) => v,
                icon: Icons.schedule_outlined,
                onChanged: onEmpTypeChanged,
                validator: (v) => v == null ? 'Please select employment type' : null,
              ),
              const SizedBox(height: AppDimensions.md),

              // ── DATE PICKER ──
              DatePickerField(
                label: 'Date of Joining *',
                value: joiningDate,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                icon: Icons.event_available_outlined,
                validator: (_) =>
                    joiningDate == null ? 'Please select joining date' : null,
                onPicked: onJoiningDatePicked,
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.xl),
          const Divider(),
          const SizedBox(height: AppDimensions.lg),

          // ── ADDRESS TEXT FIELDS ──
          FormSection(
            title: 'Address',
            icon: Icons.location_on_outlined,
            children: [
              AppField(
                controller: addressCtrl,
                label: 'Street Address *',
                hint: 'Flat / Building / Street',
                icon: Icons.home_outlined,
                maxLines: 2,
                capitalization: TextCapitalization.sentences,
                validator: (v) => Validators.required(v, 'Address'),
              ),
              const SizedBox(height: AppDimensions.md),
              Row(children: [
                Expanded(
                  flex: 2,
                  child: AppField(
                    controller: cityCtrl,
                    label: 'City *',
                    hint: 'Mumbai',
                    icon: Icons.location_city_outlined,
                    capitalization: TextCapitalization.words,
                    action: TextInputAction.next,
                    validator: (v) => Validators.required(v, 'City'),
                  ),
                ),
                const SizedBox(width: AppDimensions.md),
                Expanded(
                  child: AppField(
                    controller: pincodeCtrl,
                    label: 'Pincode *',
                    hint: '400001',
                    keyboardType: TextInputType.number,
                    action: TextInputAction.done,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      if (v.length != 6) return 'Invalid';
                      return null;
                    },
                  ),
                ),
              ]),
            ],
          ),
          const SizedBox(height: AppDimensions.xl),
        ],
      ),
    );
  }
}

// ─── Step 3: Preferences ─────────────────────────────────────────────────────

class _StepPreferences extends StatelessWidget {
  final bool isRemote, hasHealthIns;
  final List<String> allSkills;
  final Set<String> selectedSkills;
  final void Function(bool) onRemoteChanged;
  final void Function(bool) onHealthInsChanged;
  final void Function(String) onSkillToggled;

  const _StepPreferences({
    required this.isRemote, required this.hasHealthIns,
    required this.allSkills, required this.selectedSkills,
    required this.onRemoteChanged, required this.onHealthInsChanged,
    required this.onSkillToggled,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepHeader(context, '3 of 3', 'Preferences & Skills',
              'Work mode and skill set'),
          const SizedBox(height: AppDimensions.lg),

          // ── SWITCH TOGGLES ──
          FormSection(
            title: 'Work Preferences',
            icon: Icons.tune_rounded,
            children: [
              _buildSwitchTile(
                context,
                icon: Icons.home_work_outlined,
                title: 'Remote Worker',
                subtitle: 'This employee works from home',
                value: isRemote,
                onChanged: onRemoteChanged,
              ),
              const SizedBox(height: AppDimensions.sm),
              _buildSwitchTile(
                context,
                icon: Icons.health_and_safety_outlined,
                title: 'Health Insurance',
                subtitle: 'Enrolled in company health plan',
                value: hasHealthIns,
                onChanged: onHealthInsChanged,
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.xl),
          const Divider(),
          const SizedBox(height: AppDimensions.lg),

          // ── MULTI-CHECKBOX ──
          FormSection(
            title: 'Skills',
            subtitle: 'Select all that apply',
            icon: Icons.psychology_outlined,
            children: [
              Wrap(
                spacing: AppDimensions.sm,
                runSpacing: AppDimensions.sm,
                children: allSkills.map((skill) {
                  final selected = selectedSkills.contains(skill);
                  return FilterChip(
                    label: Text(skill),
                    selected: selected,
                    onSelected: (_) => onSkillToggled(skill),
                    selectedColor: AppColors.primary,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                }).toList(),
              ),
              if (selectedSkills.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppDimensions.xs),
                  child: Text(
                    'Select at least one skill',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.xl),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required void Function(bool) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        border: Border.all(color: value ? AppColors.primary : AppColors.border),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        color: value ? AppColors.primaryLight : AppColors.surface,
      ),
      child: Row(
        children: [
          Icon(icon,
              color: value ? AppColors.primary : AppColors.textSecondary,
              size: 22),
          const SizedBox(width: AppDimensions.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        )),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

// ─── Shared step header ───────────────────────────────────────────────────────

Widget _stepHeader(
    BuildContext context, String step, String title, String subtitle) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.sm, vertical: AppDimensions.xs),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        ),
        child: Text('Step $step',
            style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      ),
      const SizedBox(height: AppDimensions.sm),
      Text(title, style: Theme.of(context).textTheme.headlineMedium),
      Text(subtitle,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: AppColors.textSecondary)),
    ],
  );
}
