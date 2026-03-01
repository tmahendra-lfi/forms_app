import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../auth/presentation/notifiers/auth_notifier.dart';
import '../../domain/entities/form_entities.dart';
import '../notifiers/forms_notifier.dart';

// ─── Home / Dashboard ─────────────────────────────────────────────────────────

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final user = auth is AuthAuthenticated ? auth.user : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Enterprise Forms'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel')),
                    TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(
                            foregroundColor: AppColors.error),
                        child: const Text('Logout')),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) {
                await ref.read(authNotifierProvider.notifier).logout();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Welcome banner ──
            _WelcomeBanner(name: user?.name ?? 'User', email: user?.email ?? ''),
            const SizedBox(height: AppDimensions.xl),

            Text('Submit a Form',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppDimensions.sm),
            Text(
              'Tap a card to fill and submit a form. All data is saved locally.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppDimensions.md),

            // ── Form cards ──
            _FormCard(
              icon: Icons.person_pin_outlined,
              title: 'Employee Information',
              subtitle: 'Personal details, employment type, skills, work preferences',
              color: AppColors.primary,
              fields: const [
                'Text fields', 'Email & Phone', 'Number input',
                'Date picker', 'Dropdown', 'Radio buttons',
                'Switch toggles', 'Multi-select chips',
              ],
              onTap: () => context.push('/form/employee'),
            ),
            const SizedBox(height: AppDimensions.md),

            _FormCard(
              icon: Icons.event_busy_outlined,
              title: 'Leave Request',
              subtitle: 'Leave type, dates, reason, urgency and checklist',
              color: const Color(0xFF0891B2),
              fields: const [
                'Dropdown', 'Date range picker', 'Radio buttons',
                'Long text (textarea)', 'Slider', 'Checkboxes',
              ],
              onTap: () => context.push('/form/leave'),
            ),

            const SizedBox(height: AppDimensions.xl),
            Text('My Submissions',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppDimensions.md),

            // ── Submission links ──
            _SubmissionLink(
              icon: Icons.person_outline_rounded,
              title: 'Employee Info Submissions',
              color: AppColors.primary,
              onTap: () => context.push('/submissions/employee'),
            ),
            const SizedBox(height: AppDimensions.sm),
            _SubmissionLink(
              icon: Icons.event_note_outlined,
              title: 'Leave Request Submissions',
              color: const Color(0xFF0891B2),
              onTap: () => context.push('/submissions/leave'),
            ),
            const SizedBox(height: AppDimensions.xxl),
          ],
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  final String name;
  final String email;
  const _WelcomeBanner({required this.name, required this.email});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF6366F1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              name.initials,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18),
            ),
          ),
          const SizedBox(width: AppDimensions.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hello, ${name.split(' ').first}! 👋',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
                Text(email,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color color;
  final List<String> fields;
  final VoidCallback onTap;

  const _FormCard({
    required this.icon, required this.title,
    required this.subtitle, required this.color,
    required this.fields, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.sm),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMd),
                    ),
                    child: Icon(icon, color: color, size: 28),
                  ),
                  const SizedBox(width: AppDimensions.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 2),
                        Text(subtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded,
                      size: 16, color: color),
                ],
              ),
              const SizedBox(height: AppDimensions.md),
              const Divider(),
              const SizedBox(height: AppDimensions.sm),
              Text('Fields covered:',
                  style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: AppDimensions.xs),
              Wrap(
                spacing: AppDimensions.xs,
                runSpacing: AppDimensions.xs,
                children: fields
                    .map((f) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.sm,
                              vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(
                                AppDimensions.radiusFull),
                          ),
                          child: Text(f,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: color,
                                  fontWeight: FontWeight.w500)),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubmissionLink extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _SubmissionLink({
    required this.icon, required this.title,
    required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        trailing:
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        onTap: onTap,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
      ),
    );
  }
}

// ─── Employee Submissions List ────────────────────────────────────────────────

class EmployeeSubmissionsPage extends ConsumerStatefulWidget {
  const EmployeeSubmissionsPage({super.key});

  @override
  ConsumerState<EmployeeSubmissionsPage> createState() =>
      _EmployeeSubmissionsState();
}

class _EmployeeSubmissionsState
    extends ConsumerState<EmployeeSubmissionsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final auth = ref.read(authNotifierProvider);
      if (auth is AuthAuthenticated) {
        ref
            .read(employeeInfoNotifierProvider.notifier)
            .load(auth.user.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(employeeInfoNotifierProvider);
    final auth  = ref.read(authNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Employee Info Submissions')),
      body: switch (state) {
        EmpLoading() => const Center(child: CircularProgressIndicator()),
        EmpError(:final message) => Center(child: Text(message)),
        EmpLoaded(:final items) when items.isEmpty => _EmptyState(
            icon: Icons.person_outline_rounded,
            message: 'No employee info submitted yet.',
            onAdd: () => context.push('/form/employee'),
          ),
        EmpLoaded(:final items) => ListView.separated(
            padding: const EdgeInsets.all(AppDimensions.md),
            itemCount: items.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppDimensions.sm),
            itemBuilder: (context, i) {
              final e = items[i];
              return _EmployeeCard(
                entity: e,
                onDelete: () async {
                  final confirm = await _confirmDelete(context);
                  if (confirm && context.mounted) {
                    await ref
                        .read(employeeInfoNotifierProvider.notifier)
                        .delete(e.id!, auth is AuthAuthenticated
                            ? auth.user.uid
                            : '');
                    if (context.mounted) {
                      context.showSnack('Deleted successfully');
                    }
                  }
                },
              );
            },
          ),
        _ => const SizedBox(),
      },
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/form/employee'),
        icon: const Icon(Icons.add),
        label: const Text('Add New'),
        backgroundColor: AppColors.primary,
      ),
    );
  }
}

class _EmployeeCard extends StatelessWidget {
  final EmployeeInfoEntity entity;
  final VoidCallback onDelete;

  const _EmployeeCard({required this.entity, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Text(entity.fullName.initials,
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: AppDimensions.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entity.fullName,
                          style: Theme.of(context).textTheme.titleMedium),
                      Text('${entity.designation} · ${entity.department}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: AppColors.error, size: 20),
                  onPressed: onDelete,
                ),
              ],
            ),
            const Divider(height: AppDimensions.lg),
            _row('Email', entity.email),
            _row('Phone', entity.phone),
            _row('Age', '${entity.age} yrs  ·  ${entity.gender}'),
            _row('Type', entity.employmentType),
            _row('Remote', entity.isRemoteWorker ? 'Yes' : 'No'),
            if (entity.skills.isNotEmpty)
              _row('Skills', entity.skills.join(', ')),
            _row('Joined', entity.joiningDate.display),
            _row('Submitted', entity.createdAt.display),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 72,
              child: Text(label,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
            ),
            Expanded(
                child: Text(value,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500))),
          ],
        ),
      );
}

// ─── Leave Submissions List ───────────────────────────────────────────────────

class LeaveSubmissionsPage extends ConsumerStatefulWidget {
  const LeaveSubmissionsPage({super.key});

  @override
  ConsumerState<LeaveSubmissionsPage> createState() =>
      _LeaveSubmissionsState();
}

class _LeaveSubmissionsState extends ConsumerState<LeaveSubmissionsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final auth = ref.read(authNotifierProvider);
      if (auth is AuthAuthenticated) {
        ref
            .read(leaveRequestNotifierProvider.notifier)
            .load(auth.user.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(leaveRequestNotifierProvider);
    final auth  = ref.read(authNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Leave Request Submissions')),
      body: switch (state) {
        LeaveLoading() => const Center(child: CircularProgressIndicator()),
        LeaveError(:final message) => Center(child: Text(message)),
        LeaveLoaded(:final items) when items.isEmpty => _EmptyState(
            icon: Icons.event_busy_outlined,
            message: 'No leave requests submitted yet.',
            onAdd: () => context.push('/form/leave'),
          ),
        LeaveLoaded(:final items) => ListView.separated(
            padding: const EdgeInsets.all(AppDimensions.md),
            itemCount: items.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppDimensions.sm),
            itemBuilder: (context, i) {
              final l = items[i];
              return _LeaveCard(
                entity: l,
                onDelete: () async {
                  final confirm = await _confirmDelete(context);
                  if (confirm && context.mounted) {
                    await ref
                        .read(leaveRequestNotifierProvider.notifier)
                        .delete(l.id!, auth is AuthAuthenticated
                            ? auth.user.uid
                            : '');
                    if (context.mounted) {
                      context.showSnack('Deleted');
                    }
                  }
                },
              );
            },
          ),
        _ => const SizedBox(),
      },
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/form/leave'),
        icon: const Icon(Icons.add),
        label: const Text('New Request'),
        backgroundColor: const Color(0xFF0891B2),
      ),
    );
  }
}

class _LeaveCard extends StatelessWidget {
  final LeaveRequestEntity entity;
  final VoidCallback onDelete;

  const _LeaveCard({required this.entity, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(entity.leaveType,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                StatusChip(entity.status),
                const SizedBox(width: AppDimensions.xs),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: AppColors.error, size: 20),
                  onPressed: onDelete,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const Divider(height: AppDimensions.lg),
            _row('Dates',
                '${entity.fromDate.display} → ${entity.toDate.display}'),
            _row('Duration', '${entity.totalDays} day(s)  ·  ${entity.halfDay}'),
            _row('Urgency', '${entity.urgencyLevel.round()}/5'),
            _row('Reason', entity.reason),
            _row('Handover', entity.handoverCompleted ? '✓ Done' : '✗ Not done'),
            _row('Submitted', entity.submittedAt.display),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 72,
              child: Text(label,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
            ),
            Expanded(
                child: Text(value,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500))),
          ],
        ),
      );
}

// ─── Shared helpers ───────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final VoidCallback onAdd;

  const _EmptyState(
      {required this.icon, required this.message, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.textHint),
          const SizedBox(height: AppDimensions.md),
          Text(message,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppDimensions.lg),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add Now'),
          ),
        ],
      ),
    );
  }
}

Future<bool> _confirmDelete(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Delete'),
      content: const Text('Are you sure you want to delete this record?'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')),
        TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete')),
      ],
    ),
  );
  return result ?? false;
}
