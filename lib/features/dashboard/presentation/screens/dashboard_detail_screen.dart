import 'package:flutter/material.dart';

import '../../../../core/localization/app_language.dart';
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
    DashboardDetailKind.successfulChecks => 'Doses Administered — Details',
    DashboardDetailKind.failedChecks => 'Needs Follow-up — Details',
    DashboardDetailKind.activityChart => 'Medication Activity — Details',
    DashboardDetailKind.resultsChart => 'Medication Results — Details',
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
      'Doses that need doctor follow-up (refused / missed / overdue)',
    DashboardDetailKind.activityChart =>
      'Doses given and follow-ups per day this week',
    DashboardDetailKind.resultsChart => 'How dose outcomes are distributed',
    DashboardDetailKind.systemActivity =>
      'Tracking events per hour today and peak times',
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
                  title.tr,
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
                  subtitle.tr,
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
            title.tr,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _primary(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle.tr,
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
                      entry.title.tr,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _primary(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.subtitle.tr,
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
                      rows[i].$1.tr,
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
    // Matches the six patients shown on the Patients page.
    const demo = [
      ('Sarah Ali', 'PT-001 · O+ · 28 yrs / Female', 'Active'),
      ('Ahmed Hassan', 'PT-002 · A+ · 42 yrs / Male', 'Active'),
      ('Noor Karim', 'PT-003 · B+ · 35 yrs / Female', 'Inactive'),
      ('Omar Saleh', 'PT-004 · AB+ · 51 yrs / Male', 'Active'),
      ('Mohammed Kareem', 'PT-005 · O- · 39 yrs / Male', 'Active'),
      ('Layla Ahmed', 'PT-006 · A- · 24 yrs / Female', 'Inactive'),
    ];
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Total Patients',
            v: '6',
            s: 'Patients in the patients page',
            i: Icons.people_outline,
            c: AppColors.teal,
          ),
          (
            t: 'Active',
            v: '4',
            s: 'Currently active',
            i: Icons.favorite_outline,
            c: AppColors.success,
          ),
          (
            t: 'Inactive',
            v: '2',
            s: 'Marked inactive',
            i: Icons.person_off_outlined,
            c: AppColors.warning,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'Registered Patients',
          subtitle: 'The same six demo patients as the Patients page',
          entries: [
            for (final patient in demo)
              _Entry(
                icon: Icons.person_outline,
                title: patient.$1,
                subtitle: patient.$2,
                badgeLabel: patient.$3,
                badgeType: patient.$3 == 'Active'
                    ? StatusType.success
                    : StatusType.warning,
              ),
          ],
        ),
      ],
    );
  }

  Widget _medicationsBody(BuildContext context) {
    // Matches the six medications shown on the Medications page.
    const meds = [
      ('Paracetamol', '500 mg', 'Tablet', 450, 100, 'Pfizer', 'Available'),
      ('Amoxicillin', '500 mg', 'Capsule', 75, 100, 'GSK', 'Low Stock'),
      ('Ibuprofen', '400 mg', 'Tablet', 0, 50, 'Abbott', 'Out of Stock'),
      ('Omeprazole', '20 mg', 'Capsule', 230, 80, 'AstraZeneca', 'Available'),
      ('Metformin', '850 mg', 'Tablet', 180, 100, 'Merck', 'Available'),
      ('Cetirizine', '10 mg', 'Tablet', 35, 50, 'UCB', 'Low Stock'),
    ];
    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Medications',
            v: '6',
            s: 'Medications in the inventory page',
            i: Icons.medication_outlined,
            c: AppColors.teal,
          ),
          (
            t: 'Low / Out',
            v: '${meds.where((m) => m.$4 <= m.$5).length}',
            s: 'At or below minimum stock',
            i: Icons.warning_amber_outlined,
            c: AppColors.warning,
          ),
          (
            t: 'Available',
            v: '${meds.where((m) => m.$4 > m.$5).length}',
            s: 'Above minimum stock',
            i: Icons.inventory_outlined,
            c: AppColors.success,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'Medication Stock',
          subtitle: 'The same six demo medications as the Medications page',
          entries: [
            for (final m in meds)
              _Entry(
                icon: Icons.medication_outlined,
                title: '${m.$1} ${m.$2}',
                subtitle:
                    '${m.$3} · ${'Stock'.tr} ${m.$4} (${'min'.tr} ${m.$5}) · ${m.$6}',
                badgeLabel: m.$7,
                badgeType: m.$7 == 'Available'
                    ? StatusType.success
                    : m.$7 == 'Low Stock'
                    ? StatusType.warning
                    : StatusType.error,
              ),
          ],
        ),
      ],
    );
  }

  Widget _successfulBody(BuildContext context) {
    final store = TrackingStore.instance;
    final administeredSteps = store.steps
        .where((s) => s.action == TreatmentAction.doseAdministered)
        .toList();
    final given = store.orders.fold<int>(0, (sum, o) => sum + o.dosesGiven);
    final skipped = store.orders.fold<int>(0, (sum, o) => sum + o.dosesSkipped);
    final totalOutcomes = given + skipped;
    final rate = totalOutcomes == 0
        ? '—'
        : '${(given / totalOutcomes * 100).round()}%';

    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Doses Administered',
            v: '$given',
            s: 'Confirmed by nurses',
            i: Icons.verified_outlined,
            c: AppColors.success,
          ),
          (
            t: 'Refused / Missed',
            v: '$skipped',
            s: 'Recorded in medication tracking',
            i: Icons.block,
            c: AppColors.warning,
          ),
          (
            t: 'Dose Success',
            v: rate,
            s: 'Of recorded dose outcomes',
            i: Icons.insights_outlined,
            c: AppColors.teal,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'Recent Administrations',
          subtitle:
              'Each confirmation turns the wristband green until the next dose',
          entries: [
            for (final step in administeredSteps)
              _Entry(
                icon: Icons.check_circle_outline,
                title:
                    store
                        .patientById(store.orderById(step.orderId)?.patientId)
                        ?.fullName ??
                    step.orderId,
                subtitle:
                    '${store.medicationById(store.orderById(step.orderId)?.medicationId)?.name ?? ''} '
                    '${store.orderById(step.orderId)?.doseAmount ?? ''} · ${step.actorRoleName} ${step.actorId}',
                badgeLabel: 'Administered',
                badgeType: StatusType.success,
                trailing: trackingFormatDateTime(step.createdAt),
              ),
          ],
        ),
      ],
    );
  }

  Widget _failedBody(BuildContext context) {
    final store = TrackingStore.instance;
    final now = DateTime.now();
    final followOrders = store.orders.where((o) => o.needsFollowUp).toList();
    final refusedMissed = store.steps
        .where(
          (s) =>
              s.action == TreatmentAction.doseRefused ||
              s.action == TreatmentAction.doseMissed,
        )
        .toList();
    final overdue = store.orders
        .where((o) => TrackingStore.isDoseOverdue(o, now))
        .toList();

    String patientName(String? orderId) =>
        store.patientById(store.orderById(orderId)?.patientId)?.fullName ??
        orderId ??
        '';
    String medLabel(String? orderId) {
      final order = store.orderById(orderId);
      if (order == null) return '';
      final med = store.medicationById(order.medicationId);
      return '${med?.name ?? order.medicationId} ${order.doseAmount}';
    }

    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Needs Follow-up',
            v: '${followOrders.length}',
            s: 'Doctor review required',
            i: Icons.gpp_bad_outlined,
            c: AppColors.error,
          ),
          (
            t: 'Refused / Missed',
            v: '${refusedMissed.length}',
            s: 'Recorded in medication tracking',
            i: Icons.block,
            c: AppColors.warning,
          ),
          (
            t: 'Overdue Doses',
            v: '${overdue.length}',
            s: 'More than 30 minutes late',
            i: Icons.alarm_outlined,
            c: AppColors.teal,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'Cases Requiring Attention',
          subtitle: 'Live follow-up cases from medication tracking',
          entries: [
            for (final order in followOrders)
              _Entry(
                icon: Icons.warning_amber_outlined,
                title: patientName(order.id),
                subtitle: medLabel(order.id),
                badgeLabel: 'Follow-up needed',
                badgeType: StatusType.error,
                trailing: order.id,
              ),
            for (final step in refusedMissed)
              _Entry(
                icon: Icons.warning_amber_outlined,
                title: patientName(step.orderId),
                subtitle: medLabel(step.orderId),
                badgeLabel: step.action.label,
                badgeType: StatusType.warning,
                trailing: trackingFormatDateTime(step.createdAt),
              ),
            for (final order in overdue)
              _Entry(
                icon: Icons.alarm_outlined,
                title: patientName(order.id),
                subtitle: medLabel(order.id),
                badgeLabel: 'Dose overdue',
                badgeType: StatusType.warning,
                trailing: trackingFormatDateTime(order.nextDoseAt),
              ),
          ],
        ),
      ],
    );
  }

  Widget _activityBody(BuildContext context) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final successful = List<int>.filled(7, 0);
    final failed = List<int>.filled(7, 0);
    for (final step in TrackingStore.instance.steps) {
      final day = step.createdAt.weekday - 1;
      if (step.action == TreatmentAction.doseAdministered) {
        successful[day]++;
      } else if (step.action == TreatmentAction.doseRefused ||
          step.action == TreatmentAction.doseMissed) {
        failed[day]++;
      }
    }
    final totalS = successful.fold<int>(0, (a, b) => a + b);
    final totalF = failed.fold<int>(0, (a, b) => a + b);
    final scale = (totalS > totalF ? totalS : totalF) == 0
        ? 1
        : (totalS > totalF ? totalS : totalF);
    var bestDay = 0;
    for (var i = 1; i < successful.length; i++) {
      if (successful[i] > successful[bestDay]) bestDay = i;
    }

    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Dose Given (Week)',
            v: '$totalS',
            s: 'Doses administered this week',
            i: Icons.check_circle_outline,
            c: AppColors.success,
          ),
          (
            t: 'Follow-up (Week)',
            v: '$totalF',
            s: 'Refused or missed doses',
            i: Icons.cancel_outlined,
            c: AppColors.warning,
          ),
          (
            t: 'Best Day',
            v: totalS == 0 ? '—' : days[bestDay],
            s: totalS == 0
                ? 'No doses recorded yet'
                : '${successful[bestDay]} doses given',
            i: Icons.emoji_events_outlined,
            c: AppColors.teal,
          ),
        ]),
        const SizedBox(height: 18),
        _sectionCard(
          context,
          title: 'Daily Breakdown',
          subtitle: 'Teal bar = dose given · Amber bar = follow-up',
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
                              value: successful[i] / scale,
                              color: AppColors.teal,
                              backgroundColor: _tint(context),
                              minHeight: 8,
                            ),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: failed[i] / scale,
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
                '${'Totals:'.tr} $totalS ${'doses given,'.tr} $totalF ${'follow-ups this week.'.tr}',
                style: TextStyle(fontSize: 11, color: _secondary(context)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _resultsBody(BuildContext context) {
    final store = TrackingStore.instance;
    final given = store.orders.fold<int>(0, (sum, o) => sum + o.dosesGiven);
    final skipped = store.orders.fold<int>(0, (sum, o) => sum + o.dosesSkipped);
    final awaiting = store.orders
        .where((o) => o.status == TreatmentStatus.withNurse)
        .fold<int>(0, (sum, o) => sum + o.dosesRemaining);
    final totalAll = given + skipped + awaiting;

    double pct(int value) => totalAll == 0 ? 0 : value / totalAll * 100;
    final givenPct = pct(given);
    final followPct = pct(skipped);
    final awaitingPct = pct(awaiting);

    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Dose Success',
            v: '${givenPct.round()}%',
            s: 'Given of all tracked doses',
            i: Icons.insights_outlined,
            c: AppColors.success,
          ),
          (
            t: 'Total Outcomes',
            v: '${given + skipped}',
            s: 'Given + follow-up doses',
            i: Icons.fact_check_outlined,
            c: AppColors.teal,
          ),
          (
            t: 'Awaiting Dose',
            v: '$awaiting',
            s: 'Doses still to give with the nurse',
            i: Icons.hourglass_top_outlined,
            c: AppColors.warning,
          ),
        ]),
        const SizedBox(height: 18),
        _kvSection(
          context,
          title: 'Outcome Distribution',
          subtitle: 'Percentages with matching counts (live tracking data)',
          rows: [
            (
              'Dose given',
              '${givenPct.round()}% — $given doses',
              AppColors.teal,
            ),
            (
              'Follow-up needed',
              '${followPct.round()}% — $skipped doses',
              AppColors.warning,
            ),
            (
              'Awaiting dose',
              '${awaitingPct.round()}% — $awaiting doses',
              AppColors.navy,
            ),
          ],
        ),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'What Each Outcome Means',
          subtitle: 'How the workflow treats each result',
          entries: [
            _Entry(
              icon: Icons.check_circle_outline,
              title: 'Dose given',
              subtitle: 'Nurse administered the dose. The wristband turns green until the next dose.',
              badgeLabel: '${givenPct.round()}%',
              badgeType: StatusType.success,
            ),
            _Entry(
              icon: Icons.hourglass_top_outlined,
              title: 'Awaiting dose',
              subtitle: 'Pharmacy confirmed the treatment and the next dose is scheduled with the nurse.',
              badgeLabel: '${awaitingPct.round()}%',
              badgeType: StatusType.warning,
            ),
            _Entry(
              icon: Icons.error_outline,
              title: 'Follow-up needed',
              subtitle: 'The patient refused or missed a dose. Doctor follow-up is required.',
              badgeLabel: '${followPct.round()}%',
              badgeType: StatusType.error,
            ),
          ],
        ),
      ],
    );
  }

  Widget _systemBody(BuildContext context) {
    final store = TrackingStore.instance;
    final now = DateTime.now();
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
    final values = List<int>.filled(labels.length, 0);
    var todayEvents = 0;
    var doseEvents = 0;
    for (final step in store.steps) {
      final at = step.createdAt;
      if (at.year == now.year && at.month == now.month && at.day == now.day) {
        todayEvents++;
        if (step.action == TreatmentAction.doseAdministered) doseEvents++;
        if (at.hour >= 8 && at.hour < 20) values[at.hour - 8]++;
      }
    }
    var peakIndex = 0;
    for (var i = 1; i < values.length; i++) {
      if (values[i] > values[peakIndex]) peakIndex = i;
    }
    final peakCount = values[peakIndex];
    final scale = peakCount == 0 ? 1 : peakCount;

    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Total Events',
            v: '$todayEvents',
            s: 'Prescriptions, confirmations and doses today',
            i: Icons.fact_check_outlined,
            c: AppColors.teal,
          ),
          (
            t: 'Dose Events',
            v: '$doseEvents',
            s: 'Administrations recorded today',
            i: Icons.verified_outlined,
            c: AppColors.success,
          ),
          (
            t: 'Peak Hour',
            v: todayEvents == 0 ? '—' : labels[peakIndex],
            s: todayEvents == 0
                ? 'No events recorded today'
                : '$peakCount events in that hour',
            i: Icons.show_chart_outlined,
            c: AppColors.warning,
          ),
        ]),
        const SizedBox(height: 18),
        _sectionCard(
          context,
          title: 'Hourly Tracking Events',
          subtitle: 'Events per hour today — from the live audit trail',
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
                          value: values[i] / scale,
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
    final store = TrackingStore.instance;
    final now = DateTime.now();

    String patientName(TreatmentOrder order) =>
        store.patientById(order.patientId)?.fullName ?? order.patientId;
    String medLabel(TreatmentOrder order) =>
        '${store.medicationById(order.medicationId)?.name ?? order.medicationId} '
        '${order.doseAmount}';

    final cases = <(String, String, String, String, bool)>[
      for (final order in store.orders.where((o) => o.needsFollowUp))
        (patientName(order), medLabel(order), 'Follow-up needed', 'High', true),
      for (final order in store.orders.where(
        (o) => TrackingStore.isDoseOverdue(o, now),
      ))
        (patientName(order), medLabel(order), 'Dose overdue', 'High', true),
      for (final order in store.pharmacyQueue.where(
        (o) => TrackingStore.isPharmacyOverdue(o, now),
      ))
        (
          patientName(order),
          medLabel(order),
          'Waiting at pharmacy',
          'Review',
          false,
        ),
    ];
    final highCount = cases.where((c) => c.$5).length;

    return Column(
      children: [
        _summaries(context, [
          (
            t: 'Open Cases',
            v: '${cases.length} Cases',
            s: 'Cases requiring attention',
            i: Icons.priority_high_outlined,
            c: AppColors.error,
          ),
          (
            t: 'High Severity',
            v: '$highCount',
            s: 'Act on these first',
            i: Icons.warning_amber_outlined,
            c: AppColors.warning,
          ),
          (
            t: 'Review',
            v: '${cases.length - highCount}',
            s: 'Waiting for pharmacy confirmation',
            i: Icons.hourglass_top_outlined,
            c: AppColors.teal,
          ),
        ]),
        const SizedBox(height: 18),
        _listSection(
          context,
          title: 'All Priority Cases',
          subtitle: 'Live priority cases from medication tracking',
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
                subtitle: '${r.$2} · ${'Wristband'.tr} ${r.$6}',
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
                    '${'Patient:'.tr} ${store.patientById(band.patientId)?.fullName ?? 'Unassigned'} · '
                    '${'Light:'.tr} ${store.patientById(band.patientId) == null ? 'Off'.tr : store.lightForPatient(band.patientId!, now).label} · '
                    '${'Battery'.tr} ${band.batteryPercent}% · '
                    '${band.connected ? 'Connected'.tr : 'Disconnected'.tr}'
                    '${band.lastSeenAt == null ? '' : ' · ${'Last seen'.tr} ${trackingFormatDateTime(band.lastSeenAt!)}'}',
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
                      '${order.id} · ${order.dosesGiven}/${order.quantityTotal} ${'given'.tr} · '
                      '${'Next dose'.tr} ${trackingFormatDateTime(order.nextDoseAt)} (${trackingRelative(order.nextDoseAt, now)})',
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
                      '${'Patient:'.tr} ${store.patientById(order.patientId)?.fullName ?? order.patientId} · '
                      '${order.quantityTotal} ${'doses'.tr} · ${order.frequencyLabel.tr} · '
                      '${'Waiting'.tr} ${trackingRelative(order.createdAt, now)}',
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
                    '${'Patient:'.tr} ${store.patientById(order.patientId)?.fullName ?? order.patientId} · '
                    '${order.dosesGiven}/${order.quantityTotal} ${'given'.tr} · '
                    '${'Next:'.tr} ${trackingFormatDateTime(order.nextDoseAt)} (${trackingRelative(order.nextDoseAt, now)})',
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
    return AnimatedBuilder(
      animation: LanguageController.instance,
      builder: (context, _) => _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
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
                _title.tr,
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
              _title.tr,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: _primary(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _subtitle.tr,
              style: TextStyle(fontSize: 13, color: _secondary(context)),
            ),
            const SizedBox(height: 8),
            Text(
              'Demo data — will be replaced by database/backend data.'.tr,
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
