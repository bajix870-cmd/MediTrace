import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../medication_tracking/data/tracking_store.dart';

/// Kinds of dashboard drill-down pages. Every statistic card / chart
/// card on the dashboard opens one of these with its full details.
enum DashboardDetailKind {
  patients,
  medications,
  successfulChecks,
  failedChecks,
  activityChart,
  resultsChart,
  systemActivity,
  priorityQueue,
  recentActivity,
  wristbands,
  nurseDue,
  pharmacistPending,
  doctorOrders,
}

/// Drill-down details for a dashboard card.
///
/// Frontend phase: all records below are demo data. When the backend
/// arrives these lists come from API endpoints; the layout (summary
/// cards + full detail list) stays the same.
class DashboardDetailScreen extends StatelessWidget {
  const DashboardDetailScreen({super.key, required this.kind});

  final DashboardDetailKind kind;

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color _surface(BuildContext context) =>
      _isDark(context) ? AppColors.darkSurface : AppColors.surface;
  Color _border(BuildContext context) =>
      _isDark(context) ? AppColors.darkBorder : AppColors.border;
  Color _primary(BuildContext context) =>
      _isDark(context) ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color _secondary(BuildContext context) =>
      _isDark(context) ? AppColors.darkTextSecondary : AppColors.textSecondary;
  Color _tint(BuildContext context) =>
      _isDark(context) ? AppColors.darkTealTint : AppColors.tealTint;

  String get _title => switch (kind) {
    DashboardDetailKind.patients => 'Patients — Full Details',
    DashboardDetailKind.medications => 'Medications — Full Details',
    DashboardDetailKind.successfulChecks => 'Successful Checks — Details',
    DashboardDetailKind.failedChecks => 'Failed Checks — Details',
    DashboardDetailKind.activityChart => 'Verification Activity — Details',
    DashboardDetailKind.resultsChart => 'Verification Results — Details',
    DashboardDetailKind.systemActivity => 'System Activity — Details',
    DashboardDetailKind.priorityQueue => 'Priority Queue — Full Details',
    DashboardDetailKind.recentActivity => 'Recent Activity — Full List',
    DashboardDetailKind.wristbands => 'Smart Wristbands — Full Details',
    DashboardDetailKind.nurseDue => 'Due Now — Full List',
    DashboardDetailKind.pharmacistPending => 'Pending Pharmacy Orders',
    DashboardDetailKind.doctorOrders => 'My Orders — Full List',
  };

  String get _subtitle => switch (kind) {
    DashboardDetailKind.patients =>
      'All registered patients, wards, allergies and wristband links',
    DashboardDetailKind.medications =>
      'Stock levels, reserved quantities and availability status',
    DashboardDetailKind.successfulChecks =>
      'Doses confirmed administered by nurses',
    DashboardDetailKind.failedChecks =>
      'Doses that need doctor follow-up (refused / missed / mismatch)',
    DashboardDetailKind.activityChart =>
      'Successful and failed checks per day this week',
    DashboardDetailKind.resultsChart =>
      'How verification outcomes are distributed',
    DashboardDetailKind.systemActivity =>
      'Check volume per hour today, peak times and response time',
    DashboardDetailKind.priorityQueue =>
      'Every case that currently requires attention',
    DashboardDetailKind.recentActivity =>
      'The latest treatment tracking activity, newest first',
    DashboardDetailKind.wristbands =>
      'Every smart wristband: patient, light, battery and connection',
    DashboardDetailKind.nurseDue =>
      'Treatments confirmed by pharmacy, waiting for the nurse',
    DashboardDetailKind.pharmacistPending =>
      'Prescriptions waiting for pharmacy confirmation',
    DashboardDetailKind.doctorOrders =>
      'Latest prescriptions and their current status',
  };

  IconData get _icon => switch (kind) {
    DashboardDetailKind.patients => Icons.people_outline,
    DashboardDetailKind.medications => Icons.medication_outlined,
    DashboardDetailKind.successfulChecks => Icons.verified_outlined,
    DashboardDetailKind.failedChecks => Icons.gpp_bad_outlined,
    DashboardDetailKind.activityChart => Icons.bar_chart_outlined,
    DashboardDetailKind.resultsChart => Icons.insights_outlined,
    DashboardDetailKind.systemActivity => Icons.show_chart_outlined,
    DashboardDetailKind.priorityQueue => Icons.priority_high_outlined,
    DashboardDetailKind.recentActivity => Icons.history,
    DashboardDetailKind.wristbands => Icons.watch_outlined,
    DashboardDetailKind.nurseDue => Icons.person_outline,
    DashboardDetailKind.pharmacistPending => Icons.hourglass_top_outlined,
    DashboardDetailKind.doctorOrders => Icons.assignment_outlined,
  };

  // ------------------------------------------------------------ pieces

  Widget _summaryCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _secondary(context),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _primary(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 10, color: _secondary(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _primary(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(fontSize: 11, color: _secondary(context)),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _entryRow(
    BuildContext context,
    _Entry entry, {
    bool showDivider = true,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (entry.icon != null)
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _tint(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(entry.icon, size: 18, color: AppColors.teal),
                ),
              if (entry.icon != null) const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _primary(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: _secondary(context),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (entry.badgeLabel != null)
                    StatusBadge(
                      label: entry.badgeLabel!,
                      type: entry.badgeType ?? StatusType.info,
                      showIcon: false,
                    ),
                  if (entry.trailing != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      entry.trailing!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _secondary(context),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (showDivider) Divider(height: 1, color: _border(context)),
      ],
    );
  }

  Widget _listSection(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<_Entry> entries,
  }) {
    return _sectionCard(
      context,
      title: title,
      subtitle: subtitle,
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++)
            _entryRow(
              context,
              entries[i],
              showDivider: i != entries.length - 1,
            ),
        ],
      ),
    );
  }

  Widget _kvSection(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<(String, String, Color)> rows,
  }) {
    return _sectionCard(
      context,
      title: title,
      subtitle: subtitle,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: rows[i].$3,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      rows[i].$1,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _primary(context),
                      ),
                    ),
                  ),
                  Text(
                    rows[i].$2,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _primary(context),
                    ),
                  ),
                ],
              ),
            ),
            if (i != rows.length - 1)
              Divider(height: 1, color: _border(context)),
          ],
        ],
      ),
    );
  }

  Widget _summaries(
    BuildContext context,
    List<({String t, String v, String s, IconData i, Color c})> items,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth >= 900
            ? (constraints.maxWidth - 32) / 3
            : (constraints.maxWidth >= 560
                  ? (constraints.maxWidth - 16) / 2
                  : constraints.maxWidth);
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: _summaryCard(
                  context,
                  title: item.t,
                  value: item.v,
                  subtitle: item.s,
                  icon: item.i,
                  color: item.c,
                ),
              ),
          ],
        );
      },
    );
  }

  // ------------------------------------------------------------ bodies

  Widget _body(BuildContext context) {
    return switch (kind) {
      DashboardDetailKind.patients => _patientsBody(context),
      DashboardDetailKind.medications => _medicationsBody(context),
      DashboardDetailKind.successfulChecks => _successfulBody(context),
      DashboardDetailKind.failedChecks => _failedBody(context),
      DashboardDetailKind.activityChart => _activityBody(context),
      DashboardDetailKind.resultsChart => _resultsBody(context),
      DashboardDetailKind.systemActivity => _systemBody(context),
      DashboardDetailKind.priorityQueue => _priorityBody(context),
      DashboardDetailKind.recentActivity => _recentBody(context),
      DashboardDetailKind.wristbands => _wristbandsBody(context),
      DashboardDetailKind.nurseDue => _nurseBody(context),
      DashboardDetailKind.pharmacistPending => _pharmacyBody(context),
      DashboardDetailKind.doctorOrders => _doctorBody(context),
    };
  }

  Widget _patientsBody(BuildContext context) {
    const demo = [
      ('Sarah Ali', 'MRN-1001 · Ward A · Allergy: penicillin', 'WB-2026-001'),
      (
        'James Anderson',
        'MRN-1002 · Ward A · No known allergies',
        'WB-2026-002',
      ),
      ('Noor Karim', 'MRN-1003 · Ward B · Allergy: NSAID', 'Not linked'),
      ('Ahmed Hassan', 'MRN-1004 · Ward B · No known allergies', 'WB-2026-004'),
      ('Omar Saleh', 'MRN-1005 · Ward C · Allergy: sulfa', 'WB-2026-005'),
      ('Emily Davis', 'MRN-1006 · Ward A · No known allergies', 'WB-2026-006'),
      (
        'Michael Brown',
        'MRN-1007 · Ward C · Allergy: penicillin',
        'Not linked',
      ),
      (
        'Fatima Mohammed',
        'MRN-1008 · Ward B · No known allergies',
        'WB-2026-008',
      ),
    ];
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Total Patients',
            v: '248',
            s: '+12% this year',
            i: Icons.people_outline,
            c: AppColors.teal,
          ),
          (
            t: 'Active',
            v: '231',
            s: 'Currently admitted',
            i: Icons.favorite_outline,
            c: AppColors.success,
          ),
          (
            t: 'With Wristband',
            v: '186',
            s: 'Linked smart wristbands',
            i: Icons.watch_outlined,
            c: AppColors.warning,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'Registered Patients',
          subtitle: 'Showing recent records — demo data until the database is connected',
          entries: [
            for (final p in demo)
              _Entry(
                icon: Icons.person_outline,
                title: p.$1,
                subtitle: p.$2,
                badgeLabel: p.$3 == 'Not linked' ? 'No wristband' : p.$3,
                badgeType: p.$3 == 'Not linked'
                    ? StatusType.error
                    : StatusType.success,
              ),
          ],
        ),
      ],
    );
  }

  Widget _medicationsBody(BuildContext context) {
    final store = TrackingStore.instance;
    const extra = [
      ('Insulin', '100 IU · Injection', 24, 2, 'Low stock'),
      ('Metformin', '500 mg · Tablet', 140, 0, 'Available'),
      ('Omeprazole', '20 mg · Capsule', 96, 4, 'Available'),
      ('Aspirin', '100 mg · Tablet', 9, 0, 'Low stock'),
    ];
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Medications',
            v: '64',
            s: 'Available medications',
            i: Icons.medication_outlined,
            c: AppColors.teal,
          ),
          (
            t: 'Low Stock',
            v: '${store.medications.where((m) => m.availableQuantity < 10).length + 2}',
            s: 'Below 10 units — reorder',
            i: Icons.warning_amber_outlined,
            c: AppColors.warning,
          ),
          (
            t: 'Reserved',
            v: '${store.medications.fold<int>(0, (a, m) => a + m.reservedQuantity)}',
            s: 'Confirmed treatments',
            i: Icons.inventory_outlined,
            c: AppColors.success,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'Medication Stock',
          subtitle: 'Available vs reserved quantities (demo data)',
          entries: [
            for (final m in store.medications)
              _Entry(
                icon: Icons.medication_outlined,
                title: '${m.name} ${m.strength}',
                subtitle:
                    '${m.form} · Available ${m.availableQuantity} · Reserved ${m.reservedQuantity}',
                badgeLabel: m.availableQuantity < 10
                    ? 'Low stock'
                    : 'Available',
                badgeType: m.availableQuantity < 10
                    ? StatusType.warning
                    : StatusType.success,
              ),
            for (final m in extra)
              _Entry(
                icon: Icons.medication_outlined,
                title: '${m.$1} ${m.$2.split(' · ').first}',
                subtitle:
                    '${m.$2.split(' · ').last} · Available ${m.$3} · Reserved ${m.$4}',
                badgeLabel: m.$5 == 'Available' ? 'Available' : 'Low stock',
                badgeType: m.$5 == 'Available'
                    ? StatusType.success
                    : StatusType.warning,
              ),
          ],
        ),
      ],
    );
  }

  Widget _successfulBody(BuildContext context) {
    const rows = [
      ('Sarah Ali', 'Paracetamol 500 mg · Nurse Emily Carter'),
      ('James Anderson', 'Amoxicillin 500 mg · Nurse Emily Carter'),
      ('Noor Karim', 'Insulin 100 IU · Nurse Emily Carter'),
      ('Ahmed Hassan', 'Metformin 500 mg · Nurse Emily Carter'),
      ('Omar Saleh', 'Aspirin 100 mg · Nurse Emily Carter'),
      ('Emily Davis', 'Omeprazole 20 mg · Nurse Emily Carter'),
    ];
    const times = ['09:42', '09:30', '09:15', '08:55', '08:40', '08:22'];
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Successful Checks',
            v: '1,284',
            s: 'Verified successfully',
            i: Icons.verified_outlined,
            c: AppColors.success,
          ),
          (
            t: 'Success Rate',
            v: '93.9%',
            s: 'Of all checks',
            i: Icons.insights_outlined,
            c: AppColors.teal,
          ),
          (
            t: 'Avg. Response',
            v: '1.8 sec',
            s: 'Average check time',
            i: Icons.speed_outlined,
            c: AppColors.warning,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'Recent Successful Administrations',
          subtitle:
              'Each confirmation turns the wristband green until the next dose',
          entries: [
            for (var i = 0; i < rows.length; i++)
              _Entry(
                icon: Icons.check_circle_outline,
                title: rows[i].$1,
                subtitle: rows[i].$2,
                badgeLabel: 'Administered',
                badgeType: StatusType.success,
                trailing: times[i],
              ),
          ],
        ),
      ],
    );
  }

  Widget _failedBody(BuildContext context) {
    const names = [
      'Noor Karim',
      'Ahmed Hassan',
      'Sarah Ali',
      'Omar Saleh',
      'James Anderson',
      'Emily Davis',
      'Michael Brown',
      'Fatima Mohammed',
      'Ali Hussein',
      'Layla Omar',
      'Hassan Tariq',
      'Maha Salman',
    ];
    const meds = [
      'Insulin 100 IU',
      'Amoxicillin 250 mg',
      'Metformin 500 mg',
      'Aspirin 100 mg',
      'Ibuprofen 400 mg',
      'Omeprazole 20 mg',
      'Paracetamol 500 mg',
      'Insulin 100 IU',
      'Amoxicillin 500 mg',
      'Metformin 850 mg',
      'Aspirin 100 mg',
      'Ibuprofen 400 mg',
    ];
    const reasons = [
      'Mismatch — doctor review',
      'Verification pending',
      'Awaiting confirmation',
      'Dose refused — follow-up',
      'Dose missed — follow-up',
      'Mismatch — doctor review',
      'Verification pending',
      'Dose refused — follow-up',
      'Awaiting confirmation',
      'Dose missed — follow-up',
      'Mismatch — doctor review',
      'Dose refused — follow-up',
    ];
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Failed Checks',
            v: '12',
            s: 'Requires attention',
            i: Icons.gpp_bad_outlined,
            c: AppColors.error,
          ),
          (
            t: 'Refused / Missed',
            v: '6',
            s: 'Doctor follow-up needed',
            i: Icons.block,
            c: AppColors.warning,
          ),
          (
            t: 'Mismatch',
            v: '3',
            s: 'Medication review needed',
            i: Icons.error_outline,
            c: AppColors.teal,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'Cases Requiring Attention',
          subtitle: 'All 12 current failed checks (demo data)',
          entries: [
            for (var i = 0; i < names.length; i++)
              _Entry(
                icon: Icons.warning_amber_outlined,
                title: names[i],
                subtitle: meds[i],
                badgeLabel: reasons[i],
                badgeType: reasons[i].startsWith('Mismatch')
                    ? StatusType.error
                    : StatusType.warning,
                trailing: 'Case ${i + 1}',
              ),
          ],
        ),
      ],
    );
  }

  Widget _activityBody(BuildContext context) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const successful = [85, 110, 96, 135, 120, 155, 170];
    const failed = [8, 12, 7, 15, 9, 6, 10];
    final totalS = successful.fold<int>(0, (a, b) => a + b);
    final totalF = failed.fold<int>(0, (a, b) => a + b);
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Successful (Week)',
            v: '$totalS',
            s: 'Successful and failed checks this week',
            i: Icons.check_circle_outline,
            c: AppColors.success,
          ),
          (
            t: 'Failed (Week)',
            v: '$totalF',
            s: 'Successful and failed checks this week',
            i: Icons.cancel_outlined,
            c: AppColors.warning,
          ),
          (
            t: 'Best Day',
            v: 'Sunday',
            s: '170 successful checks',
            i: Icons.emoji_events_outlined,
            c: AppColors.teal,
          ),
        ]),
        const SizedBox(height: 18),
        _sectionCard(
          context,
          title: 'Daily Breakdown',
          subtitle: 'Successful vs failed per day — bar length is proportional',
          child: Column(
            children: [
              for (var i = 0; i < days.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 44,
                        child: Text(
                          days[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _primary(context),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            LinearProgressIndicator(
                              value: successful[i] / 180,
                              color: AppColors.teal,
                              backgroundColor: _tint(context),
                              minHeight: 8,
                            ),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: failed[i] / 180,
                              color: AppColors.warning,
                              backgroundColor: _tint(context),
                              minHeight: 8,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${successful[i]} / ${failed[i]}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _primary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                if (i != days.length - 1)
                  Divider(height: 1, color: _border(context)),
              ],
              const SizedBox(height: 10),
              Text(
                'Teal bar = successful · Amber bar = failed · Totals: $totalS successful, $totalF failed this week.',
                style: TextStyle(fontSize: 11, color: _secondary(context)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _resultsBody(BuildContext context) {
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Success Rate',
            v: '93.9%',
            s: 'Distribution of verification outcomes',
            i: Icons.insights_outlined,
            c: AppColors.success,
          ),
          (
            t: 'Total Checks',
            v: '1,367',
            s: 'Successful + pending + mismatch',
            i: Icons.fact_check_outlined,
            c: AppColors.teal,
          ),
          (
            t: 'Pending Review',
            v: '4.1%',
            s: 'Waiting for doctor/pharmacy review',
            i: Icons.hourglass_top_outlined,
            c: AppColors.warning,
          ),
        ]),
        const SizedBox(height: 18),
        _kvSection(
          context,
          title: 'Outcome Distribution',
          subtitle: 'Percentages with matching counts (demo data)',
          rows: const [
            ('Successful', '93.9% — 1,284 checks', AppColors.teal),
            ('Pending review', '4.1% — 56 checks', AppColors.warning),
            ('Mismatch', '2.0% — 27 checks', AppColors.error),
          ],
        ),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'What Each Outcome Means',
          subtitle: 'How the workflow treats each result',
          entries: const [
            _Entry(
              icon: Icons.check_circle_outline,
              title: 'Successful',
              subtitle: 'Pharmacy confirmed and nurse administered. The wristband turns green until the next dose.',
              badgeLabel: '93.9%',
              badgeType: StatusType.success,
            ),
            _Entry(
              icon: Icons.hourglass_top_outlined,
              title: 'Pending review',
              subtitle: 'Prescription is with pharmacy or waiting for a nurse confirmation.',
              badgeLabel: '4.1%',
              badgeType: StatusType.warning,
            ),
            _Entry(
              icon: Icons.error_outline,
              title: 'Mismatch',
              subtitle: 'A problem was detected (refused, missed or wrong item). Doctor follow-up is required.',
              badgeLabel: '2.0%',
              badgeType: StatusType.error,
            ),
          ],
        ),
      ],
    );
  }

  Widget _systemBody(BuildContext context) {
    const values = [45, 65, 52, 88, 72, 110, 96, 130, 115, 145, 125, 160];
    const labels = [
      '08:00',
      '09:00',
      '10:00',
      '11:00',
      '12:00',
      '13:00',
      '14:00',
      '15:00',
      '16:00',
      '17:00',
      '18:00',
      '19:00',
    ];
    final total = values.fold<int>(0, (a, b) => a + b);
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Total Checks',
            v: '1,284',
            s: 'Verification volume throughout the day',
            i: Icons.fact_check_outlined,
            c: AppColors.teal,
          ),
          (
            t: 'Avg. Response',
            v: '1.8 sec',
            s: 'Average check time today',
            i: Icons.speed_outlined,
            c: AppColors.success,
          ),
          (
            t: 'Peak Hour',
            v: '19:00',
            s: '160 checks in one hour',
            i: Icons.show_chart_outlined,
            c: AppColors.warning,
          ),
        ]),
        const SizedBox(height: 18),
        _sectionCard(
          context,
          title: 'Hourly Volume',
          subtitle: 'Checks per hour today — total of listed hours: $total',
          child: Column(
            children: [
              for (var i = 0; i < labels.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 52,
                        child: Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _primary(context),
                          ),
                        ),
                      ),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: values[i] / 170,
                          color: AppColors.teal,
                          backgroundColor: _tint(context),
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${values[i]}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _primary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                if (i != labels.length - 1)
                  Divider(height: 1, color: _border(context)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _priorityBody(BuildContext context) {
    const cases = [
      ('Noor Karim', 'Insulin 100 IU', 'Medication mismatch', 'High', true),
      (
        'Ahmed Hassan',
        'Amoxicillin 250 mg',
        'Verification pending',
        'Review',
        false,
      ),
      (
        'Sarah Ali',
        'Metformin 500 mg',
        'Awaiting confirmation',
        'Review',
        false,
      ),
      (
        'Omar Saleh',
        'Aspirin 100 mg',
        'Dose refused — doctor notified',
        'High',
        true,
      ),
      (
        'Layla Omar',
        'Ibuprofen 400 mg',
        'Dose missed — follow-up',
        'Review',
        false,
      ),
    ];
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Open Cases',
            v: '3 Cases',
            s: 'Cases requiring attention',
            i: Icons.priority_high_outlined,
            c: AppColors.error,
          ),
          (
            t: 'High Severity',
            v: '2',
            s: 'Act on these first',
            i: Icons.warning_amber_outlined,
            c: AppColors.warning,
          ),
          (
            t: 'Review',
            v: '3',
            s: 'Waiting for confirmation',
            i: Icons.hourglass_top_outlined,
            c: AppColors.teal,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'All Priority Cases',
          subtitle: 'Full queue — demo data until the backend is connected',
          entries: [
            for (final c in cases)
              _Entry(
                icon: Icons.person_outline,
                title: c.$1,
                subtitle: '${c.$2} · ${c.$3}',
                badgeLabel: c.$4,
                badgeType: c.$5 ? StatusType.error : StatusType.warning,
              ),
          ],
        ),
      ],
    );
  }

  Widget _recentBody(BuildContext context) {
    const rows = [
      (
        'Sarah Ali',
        'Metformin 500 mg',
        'Verified',
        true,
        '17 Dec · 09:42',
        'WB-2026-001',
      ),
      (
        'Ahmed Hassan',
        'Amoxicillin 250 mg',
        'Verified',
        true,
        '17 Dec · 09:30',
        'WB-2026-001',
      ),
      (
        'Noor Karim',
        'Insulin 100 IU',
        'Mismatch',
        false,
        '17 Dec · 09:15',
        'WB-2026-002',
      ),
      (
        'Omar Saleh',
        'Aspirin 100 mg',
        'Verified',
        true,
        '17 Dec · 08:55',
        'WB-2026-001',
      ),
      (
        'Emily Davis',
        'Omeprazole 20 mg',
        'Verified',
        true,
        '17 Dec · 08:41',
        'WB-2026-006',
      ),
      (
        'Michael Brown',
        'Ibuprofen 400 mg',
        'Mismatch',
        false,
        '17 Dec · 08:20',
        'WB-2026-007',
      ),
      (
        'Fatima Mohammed',
        'Paracetamol 500 mg',
        'Verified',
        true,
        '17 Dec · 08:05',
        'WB-2026-008',
      ),
      (
        'Ali Hussein',
        'Amoxicillin 500 mg',
        'Verified',
        true,
        '17 Dec · 07:52',
        'WB-2026-009',
      ),
    ];
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Today',
            v: '8',
            s: 'Latest treatment tracking activity',
            i: Icons.history,
            c: AppColors.teal,
          ),
          (
            t: 'Successful',
            v: '6',
            s: 'Verified in this list',
            i: Icons.check_circle_outline,
            c: AppColors.success,
          ),
          (
            t: 'Mismatch',
            v: '2',
            s: 'Need doctor review',
            i: Icons.error_outline,
            c: AppColors.error,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'All Recent Activity',
          subtitle:
              'Newest first — patient, medication, result, time, wristband',
          entries: [
            for (final r in rows)
              _Entry(
                icon: Icons.person_outline,
                title: r.$1,
                subtitle: '${r.$2} · Wristband ${r.$6}',
                badgeLabel: r.$3,
                badgeType: r.$4 ? StatusType.success : StatusType.error,
                trailing: r.$5,
              ),
          ],
        ),
      ],
    );
  }

  Widget _wristbandsBody(BuildContext context) {
    final store = TrackingStore.instance;
    final now = DateTime.now();
    final connected = store.wristbands.where((b) => b.connected).length;
    final green = store.lightCount(WristbandLight.doseGivenGreen, now);
    final low = store.wristbands.where((b) => b.batteryPercent < 20).length;
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Total Wristbands',
            v: '${store.wristbands.length}',
            s: 'One smart wristband per patient',
            i: Icons.watch_outlined,
            c: AppColors.teal,
          ),
          (
            t: 'Connected',
            v: '$connected',
            s: 'Currently online (simulation)',
            i: Icons.wifi,
            c: AppColors.success,
          ),
          (
            t: 'Low Battery',
            v: '$low',
            s: 'Below 20% — charge soon',
            i: Icons.battery_alert_outlined,
            c: AppColors.warning,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'Every Wristband',
          subtitle:
              'Green now: $green band(s) — green means dose given until next dose',
          entries: [
            for (final band in store.wristbands)
              _Entry(
                icon: Icons.watch_outlined,
                title: band.serialNumber,
                subtitle:
                    'Patient: ${store.patientById(band.patientId)?.fullName ?? 'Unassigned'} · '
                    'Light: ${store.patientById(band.patientId) == null ? 'Off' : store.lightForPatient(band.patientId!, now).label} · '
                    'Battery ${band.batteryPercent}% · '
                    '${band.connected ? 'Connected' : 'Disconnected'}'
                    '${band.lastSeenAt == null ? '' : ' · Last seen ${trackingFormatDateTime(band.lastSeenAt!)}'}',
                badgeLabel: band.connected ? 'Connected' : 'Disconnected',
                badgeType: band.connected
                    ? StatusType.success
                    : StatusType.error,
              ),
          ],
        ),
      ],
    );
  }

  Widget _nurseBody(BuildContext context) {
    final store = TrackingStore.instance;
    final now = DateTime.now();
    final queue = store.nurseQueue;
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'With Nurse',
            v: '${queue.length}',
            s: 'Confirmed — ready to give',
            i: Icons.verified_user_outlined,
            c: AppColors.teal,
          ),
          (
            t: 'Green Now',
            v: '${store.lightCount(WristbandLight.doseGivenGreen, now)}',
            s: 'Dose given — green until next dose',
            i: Icons.watch_outlined,
            c: AppColors.success,
          ),
          (
            t: 'Overdue',
            v: '${queue.where((o) => TrackingStore.isDoseOverdue(o, now)).length}',
            s: 'More than 30 min past due time',
            i: Icons.error_outline,
            c: AppColors.error,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'Treatments Waiting for the Nurse',
          subtitle:
              'Pharmacy confirmed — nurse administration is the final step',
          entries: [
            if (queue.isEmpty)
              const _Entry(
                icon: Icons.check_circle_outline,
                title: 'Nothing waiting',
                subtitle: 'No treatments are currently with the nurse.',
              )
            else
              for (final order in queue)
                _Entry(
                  icon: Icons.medication_outlined,
                  title:
                      '${store.patientById(order.patientId)?.fullName ?? order.patientId} — ${store.medicationById(order.medicationId)?.name ?? ''} ${order.doseAmount}',
                  subtitle:
                      '${order.id} · ${order.dosesGiven}/${order.quantityTotal} given · '
                      'Next dose ${trackingFormatDateTime(order.nextDoseAt)} (${trackingRelative(order.nextDoseAt, now)})',
                  badgeLabel: TrackingStore.lightForOrder(order, now).label,
                  badgeType: StatusType.info,
                ),
          ],
        ),
      ],
    );
  }

  Widget _pharmacyBody(BuildContext context) {
    final store = TrackingStore.instance;
    final now = DateTime.now();
    final queue = store.pharmacyQueue;
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'At Pharmacy',
            v: '${queue.length}',
            s: 'Waiting for confirmation',
            i: Icons.hourglass_top_outlined,
            c: AppColors.warning,
          ),
          (
            t: 'Overdue SLA',
            v: '${queue.where((o) => TrackingStore.isPharmacyOverdue(o, now)).length}',
            s: 'STAT 5m · Urgent 15m · Routine 30m',
            i: Icons.timer_off_outlined,
            c: AppColors.error,
          ),
          (
            t: 'With Nurse',
            v: '${store.nurseQueue.length}',
            s: 'Already confirmed by pharmacy',
            i: Icons.verified_user_outlined,
            c: AppColors.success,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'Waiting for Pharmacy Confirmation',
          subtitle: 'Doctor prescribed — wristband is amber until confirmed',
          entries: [
            if (queue.isEmpty)
              const _Entry(
                icon: Icons.check_circle_outline,
                title: 'Queue is clear',
                subtitle: 'No prescriptions are waiting at the pharmacy.',
              )
            else
              for (final order in queue)
                _Entry(
                  icon: Icons.inventory_outlined,
                  title:
                      '${order.id} — ${store.medicationById(order.medicationId)?.name ?? ''} ${order.doseAmount}',
                  subtitle:
                      'Patient: ${store.patientById(order.patientId)?.fullName ?? order.patientId} · '
                      '${order.quantityTotal} doses · ${order.frequencyLabel} · '
                      'Waiting ${trackingRelative(order.createdAt, now)}',
                  badgeLabel: order.priority,
                  badgeType: order.priority == 'STAT'
                      ? StatusType.error
                      : order.priority == 'Urgent'
                      ? StatusType.warning
                      : StatusType.info,
                ),
          ],
        ),
      ],
    );
  }

  Widget _doctorBody(BuildContext context) {
    final store = TrackingStore.instance;
    final now = DateTime.now();
    StatusType typeFor(TreatmentStatus s) => switch (s) {
      TreatmentStatus.atPharmacy => StatusType.warning,
      TreatmentStatus.withNurse => StatusType.info,
      TreatmentStatus.onHold => StatusType.neutral,
      TreatmentStatus.completed => StatusType.success,
      TreatmentStatus.cancelled => StatusType.error,
    };
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'My Orders',
            v: '${store.orders.length}',
            s: 'Latest orders in the demo set',
            i: Icons.assignment_outlined,
            c: AppColors.teal,
          ),
          (
            t: 'At Pharmacy',
            v: '${store.pharmacyQueue.length}',
            s: 'Waiting for pharmacist confirmation',
            i: Icons.hourglass_top_outlined,
            c: AppColors.warning,
          ),
          (
            t: 'With Nurse',
            v: '${store.nurseQueue.length}',
            s: 'Confirmed — being administered',
            i: Icons.verified_user_outlined,
            c: AppColors.success,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'All Prescriptions',
          subtitle: 'Doctor → pharmacy → nurse, with current status',
          entries: [
            for (final order in store.orders)
              _Entry(
                icon: Icons.assignment_outlined,
                title:
                    '${order.id} — ${store.medicationById(order.medicationId)?.name ?? ''} ${order.doseAmount}',
                subtitle:
                    'Patient: ${store.patientById(order.patientId)?.fullName ?? order.patientId} · '
                    '${order.dosesGiven}/${order.quantityTotal} given · '
                    'Next: ${trackingFormatDateTime(order.nextDoseAt)} (${trackingRelative(order.nextDoseAt, now)})',
                badgeLabel: order.status.label,
                badgeType: typeFor(order.status),
              ),
          ],
        ),
      ],
    );
  }

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isDark(context)
          ? AppColors.darkCanvas
          : AppColors.canvas,
      appBar: AppBar(
        backgroundColor: _surface(context),
        foregroundColor: _primary(context),
        elevation: 0,
        title: Row(
          children: [
            Icon(_icon, color: AppColors.teal, size: 22),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                _title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: _primary(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _subtitle,
              style: TextStyle(fontSize: 13, color: _secondary(context)),
            ),
            const SizedBox(height: 8),
            Text(
              'Demo data — will be replaced by database/backend data.',
              style: TextStyle(fontSize: 11, color: _secondary(context)),
            ),
            const SizedBox(height: 22),
            _body(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _Entry {
  final IconData? icon;
  final String title;
  final String subtitle;
  final String? badgeLabel;
  final StatusType? badgeType;
  final String? trailing;

  const _Entry({
    this.icon,
    required this.title,
    required this.subtitle,
    this.badgeLabel,
    this.badgeType,
    this.trailing,
  });
}
