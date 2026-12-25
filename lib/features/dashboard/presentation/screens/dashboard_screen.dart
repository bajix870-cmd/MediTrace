import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/auth/auth_guard.dart';
import '../../../../core/auth/user_role.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../medication_tracking/data/tracking_store.dart';
import 'dashboard_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback? onNewVerification;
  final VoidCallback? onAddPatient;
  final VoidCallback? onAddMedication;
  final VoidCallback? onOpenWristbands;

  const DashboardScreen({
    super.key,
    this.onNewVerification,
    this.onAddPatient,
    this.onAddMedication,
    this.onOpenWristbands,
  });

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color _primaryText(BuildContext context) =>
      _isDark(context) ? AppColors.darkTextPrimary : AppColors.textPrimary;

  Color _secondaryText(BuildContext context) =>
      _isDark(context) ? AppColors.darkTextSecondary : AppColors.textSecondary;

  Color _surface(BuildContext context) =>
      _isDark(context) ? AppColors.darkSurface : AppColors.surface;

  Color _canvas(BuildContext context) =>
      _isDark(context) ? AppColors.darkCanvas : AppColors.canvas;

  Color _border(BuildContext context) =>
      _isDark(context) ? AppColors.darkBorder : AppColors.border;

  Color _tint(BuildContext context) =>
      _isDark(context) ? AppColors.darkTealTint : AppColors.tealTint;

  /// Every dashboard card/stat opens its full-detail page here.
  void _openDetail(BuildContext context, DashboardDetailKind kind) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DashboardDetailScreen(kind: kind),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final roleSections = _roleSections(context);

        return SingleChildScrollView(
          padding: EdgeInsets.all(width < 600 ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, width),
              const SizedBox(height: 26),
              _buildStatistics(context, width),
              const SizedBox(height: 24),
              _buildAnalytics(context, width),
              const SizedBox(height: 24),
              _buildMonitoring(context, width),
              if (roleSections.isNotEmpty) ...[
                const SizedBox(height: 24),
                ...roleSections,
              ],
              const SizedBox(height: 24),
              _buildBottomSection(context, width),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader(BuildContext context, double width) {
    final greeting = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome to MediTrace'.tr,
          style: TextStyle(
            color: _primaryText(context),
            fontSize: 23,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Track prescriptions from doctor to pharmacy to nurse.'.tr,
          style: TextStyle(color: _secondaryText(context), fontSize: 12),
        ),
      ],
    );

    final status = GestureDetector(
      onTap: () => _openDetail(context, DashboardDetailKind.systemActivity),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: _tint(context),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: AppColors.teal.withValues(alpha: 0.22)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'System Operational'.tr,
              style: TextStyle(
                color: _primaryText(context),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );

    if (width < 650) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [greeting, const SizedBox(height: 15), status],
      );
    }

    return Row(
      children: [
        Expanded(child: greeting),
        status,
      ],
    );
  }

  // =========================================================
  // STATISTICS
  // =========================================================

  Widget _buildStatistics(BuildContext context, double width) {
    // Displayed counts stay in sync with the demo data shown on the
    // operational pages (6 patients / 6 medications in their seed
    // lists) and with the live medication-tracking store.
    final tracking = TrackingStore.instance;
    final administered = tracking.orders.fold<int>(
      0,
      (sum, order) => sum + order.dosesGiven,
    );
    final followUps = tracking.orders
        .where((order) => order.needsFollowUp)
        .length;

    final stats = [
      const _StatData(
        title: 'Total Patients',
        value: '6',
        subtitle: 'Patients in the patients page',
        icon: Icons.people_outline,
        trend: 'Demo ward',
        detail: DashboardDetailKind.patients,
      ),
      const _StatData(
        title: 'Medications',
        value: '6',
        subtitle: 'Medications in inventory',
        icon: Icons.medication_outlined,
        trend: 'Demo stock',
        detail: DashboardDetailKind.medications,
      ),
      _StatData(
        title: 'Doses Administered',
        value: '$administered',
        subtitle: 'Confirmed by nurses',
        icon: Icons.verified_outlined,
        trend: 'Live tracking',
        detail: DashboardDetailKind.successfulChecks,
      ),
      _StatData(
        title: 'Needs Follow-up',
        value: '$followUps',
        subtitle: 'Refused or missed doses',
        icon: Icons.gpp_bad_outlined,
        alert: followUps > 0,
        trend: followUps == 0 ? 'None' : 'Review',
        detail: DashboardDetailKind.failedChecks,
      ),
    ];

    final columns = width < 600
        ? 1
        : width < 1000
        ? 2
        : 4;

    const spacing = 14.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: stats.map((stat) {
            return SizedBox(
              width: cardWidth,
              child: _StatCard(
                data: stat,
                onTap: () => _openDetail(context, stat.detail),
                surface: _surface(context),
                border: _border(context),
                primary: _primaryText(context),
                secondary: _secondaryText(context),
                tint: _tint(context),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // =========================================================
  // ANALYTICS
  // =========================================================

  Widget _buildAnalytics(BuildContext context, double width) {
    if (width < 950) {
      return Column(
        children: [
          _buildVerificationBars(context),
          const SizedBox(height: 18),
          _buildResultDistribution(context),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 7, child: _buildVerificationBars(context)),
        const SizedBox(width: 18),
        Expanded(flex: 4, child: _buildResultDistribution(context)),
      ],
    );
  }

  // ---------------------------------------------------------
  // VERIFICATION BAR CHART
  // ---------------------------------------------------------

  Widget _buildVerificationBars(BuildContext context) {
    // Live weekly buckets from the medication-tracking audit trail.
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

    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return _DashboardCard(
      title: 'Medication Activity',
      onTap: () => _openDetail(context, DashboardDetailKind.activityChart),
      subtitle: 'Doses given and follow-ups this week',
      trailing: _PeriodLabel(
        label: 'This Week',
        icon: Icons.calendar_today_outlined,
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Row(
            children: [
              _LegendItem(color: AppColors.teal, label: 'Dose Given'),
              const SizedBox(width: 18),
              _LegendItem(color: AppColors.warning, label: 'Follow-up'),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 210,
            width: double.infinity,
            child: CustomPaint(
              painter: _BarChartPainter(
                successful: successful,
                failed: failed,
                labels: days,
                gridColor: _border(context),
                textColor: _secondaryText(context),
                successColor: AppColors.teal,
                failedColor: AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // RESULT DISTRIBUTION
  // ---------------------------------------------------------

  Widget _buildResultDistribution(BuildContext context) {
    final store = TrackingStore.instance;
    final given = store.orders.fold<int>(0, (sum, o) => sum + o.dosesGiven);
    final skipped = store.orders.fold<int>(0, (sum, o) => sum + o.dosesSkipped);
    final awaiting = store.orders
        .where((o) => o.status == TreatmentStatus.withNurse)
        .fold<int>(0, (sum, o) => sum + o.dosesRemaining);
    final totalAll = given + skipped + awaiting;
    final givenPct = totalAll == 0 ? 0.0 : given / totalAll * 100;
    final followPct = totalAll == 0 ? 0.0 : skipped / totalAll * 100;
    final awaitingPct = totalAll == 0 ? 0.0 : awaiting / totalAll * 100;

    return _DashboardCard(
      title: 'Medication Results',
      onTap: () => _openDetail(context, DashboardDetailKind.resultsChart),
      subtitle: 'Distribution of dose outcomes',
      trailing: _PeriodLabel(label: 'Overview', icon: Icons.insights_outlined),
      child: Column(
        children: [
          const SizedBox(height: 20),
          SizedBox(
            height: 165,
            child: Center(
              child: SizedBox(
                width: 155,
                height: 155,
                child: CustomPaint(
                  painter: _DonutChartPainter(
                    values: [givenPct, followPct, awaitingPct],
                    colors: const [
                      AppColors.teal,
                      AppColors.warning,
                      AppColors.navy,
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${givenPct.round()}%',
                          style: TextStyle(
                            color: _primaryText(context),
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Dose success'.tr,
                          style: TextStyle(
                            color: _secondaryText(context),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _DistributionRow(
            color: AppColors.teal,
            label: 'Dose given',
            value: '${givenPct.round()}%',
            primary: _primaryText(context),
            secondary: _secondaryText(context),
          ),
          const SizedBox(height: 12),
          _DistributionRow(
            color: AppColors.warning,
            label: 'Follow-up needed',
            value: '${followPct.round()}%',
            primary: _primaryText(context),
            secondary: _secondaryText(context),
          ),
          const SizedBox(height: 12),
          _DistributionRow(
            color: AppColors.navy,
            label: 'Awaiting dose',
            value: '${awaitingPct.round()}%',
            primary: _primaryText(context),
            secondary: _secondaryText(context),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MONITORING
  // =========================================================

  Widget _buildMonitoring(BuildContext context, double width) {
    if (width < 950) {
      return Column(
        children: [
          _buildMonitoringTrend(context),
          const SizedBox(height: 18),
          _buildPriorityQueue(context),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 7, child: _buildMonitoringTrend(context)),
        const SizedBox(width: 18),
        Expanded(flex: 4, child: _buildPriorityQueue(context)),
      ],
    );
  }

  // ---------------------------------------------------------
  // MONITORING TREND
  // ---------------------------------------------------------

  Widget _buildMonitoringTrend(BuildContext context) {
    final store = TrackingStore.instance;
    final now = DateTime.now();
    final values = List<int>.filled(12, 0);
    var todayEvents = 0;
    for (final step in store.steps) {
      final at = step.createdAt;
      if (at.year == now.year && at.month == now.month && at.day == now.day) {
        todayEvents++;
        if (at.hour >= 8 && at.hour < 20) values[at.hour - 8]++;
      }
    }
    final openTreatments = store.orders
        .where(
          (o) =>
              o.status != TreatmentStatus.completed &&
              o.status != TreatmentStatus.cancelled,
        )
        .length;

    const labels = [
      '08',
      '09',
      '10',
      '11',
      '12',
      '13',
      '14',
      '15',
      '16',
      '17',
      '18',
      '19',
    ];

    return _DashboardCard(
      title: 'System Activity',
      onTap: () => _openDetail(context, DashboardDetailKind.systemActivity),
      subtitle: 'Tracking events throughout the day',
      trailing: _PeriodLabel(label: 'Today', icon: Icons.schedule_outlined),
      child: Column(
        children: [
          const SizedBox(height: 20),
          SizedBox(
            height: 195,
            width: double.infinity,
            child: CustomPaint(
              painter: _LineChartPainter(
                values: values,
                labels: labels,
                lineColor: AppColors.teal,
                gridColor: _border(context),
                textColor: _secondaryText(context),
                fillColor: _tint(context),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Divider(height: 1, color: _border(context)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MiniMetric(
                  label: 'Tracking Events',
                  value: '$todayEvents',
                  icon: Icons.fact_check_outlined,
                  color: AppColors.teal,
                  primary: _primaryText(context),
                  secondary: _secondaryText(context),
                ),
              ),
              Container(width: 1, height: 35, color: _border(context)),
              Expanded(
                child: _MiniMetric(
                  label: 'Open Treatments',
                  value: '$openTreatments',
                  icon: Icons.monitor_heart_outlined,
                  color: AppColors.success,
                  primary: _primaryText(context),
                  secondary: _secondaryText(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // PRIORITY QUEUE
  // ---------------------------------------------------------

  Widget _buildPriorityQueue(BuildContext context) {
    final store = TrackingStore.instance;
    final now = DateTime.now();

    String patientName(String id) => store.patientById(id)?.fullName ?? id;
    String medLabel(TreatmentOrder order) =>
        '${store.medicationById(order.medicationId)?.name ?? order.medicationId} '
        '${order.doseAmount}';

    final items = <_PriorityItem>[
      for (final order in store.orders.where((o) => o.needsFollowUp))
        _PriorityItem(
          patient: patientName(order.patientId),
          detail: medLabel(order),
          reason: 'Follow-up needed',
          severity: 'High',
          high: true,
        ),
      for (final order in store.orders.where(
        (o) => TrackingStore.isDoseOverdue(o, now),
      ))
        _PriorityItem(
          patient: patientName(order.patientId),
          detail: medLabel(order),
          reason: 'Dose overdue',
          severity: 'High',
          high: true,
        ),
      for (final order in store.pharmacyQueue.where(
        (o) => TrackingStore.isPharmacyOverdue(o, now),
      ))
        _PriorityItem(
          patient: patientName(order.patientId),
          detail: medLabel(order),
          reason: 'Waiting at pharmacy',
          severity: 'Review',
          high: false,
        ),
    ];
    final visibleItems = items.take(3).toList();

    return _DashboardCard(
      title: 'Priority Queue',
      onTap: () => _openDetail(context, DashboardDetailKind.priorityQueue),
      subtitle: 'Cases requiring attention',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: _isDark(context)
              ? const Color(0xFF482A31)
              : const Color(0xFFFCEBED),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          '${items.length} ${'Cases'.tr}',
          style: const TextStyle(
            color: AppColors.error,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          ...visibleItems.map(
            (item) => _PriorityTile(
              item: item,
              primary: _primaryText(context),
              secondary: _secondaryText(context),
              border: _border(context),
            ),
          ),
          if (visibleItems.isEmpty)
            Text(
              'No cases need attention right now.'.tr,
              style: TextStyle(color: _secondaryText(context), fontSize: 12),
            ),
        ],
      ),
    );
  }

  // =========================================================
  // ROLE SECTIONS
  // One shared dashboard; each role only adds its own section here.
  // =========================================================

  List<Widget> _roleSections(BuildContext context) {
    return switch (AuthGuard.currentUser?.role) {
      UserRole.nurse => [_buildNurseDueSection(context)],
      UserRole.pharmacist => [_buildPharmacistPendingSection(context)],
      UserRole.doctor => [_buildDoctorOrdersSection(context)],
      _ => const [],
    };
  }

  Widget _buildNurseDueSection(BuildContext context) {
    final store = TrackingStore.instance;
    final queue = store.nurseQueue.take(3).toList();

    String clock(DateTime d) =>
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

    return _DashboardCard(
      title: 'Due Now',
      onTap: () => _openDetail(context, DashboardDetailKind.nurseDue),
      subtitle: 'Treatments waiting for nurse administration',
      trailing: TextButton.icon(
        onPressed: onNewVerification,
        icon: const Icon(Icons.fact_check_outlined, size: 16),
        label: Text('Medication Tracking'.tr),
        style: TextButton.styleFrom(foregroundColor: AppColors.teal),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          for (var i = 0; i < queue.length; i++) ...[
            if (i > 0) Divider(height: 18, color: _border(context)),
            _roleTaskRow(
              context,
              icon: Icons.person_outline,
              title:
                  store.patientById(queue[i].patientId)?.fullName ??
                  queue[i].patientId,
              subtitle:
                  '${store.medicationById(queue[i].medicationId)?.name ?? queue[i].medicationId} '
                  '${queue[i].doseAmount} — ${queue[i].route.tr}',
              trailingText: clock(queue[i].nextDoseAt),
              trailingColor: AppColors.teal,
            ),
          ],
          if (queue.isEmpty)
            Text(
              'No treatments are waiting for the nurse right now.'.tr,
              style: TextStyle(color: _secondaryText(context), fontSize: 12),
            ),
        ],
      ),
    );
  }

  Widget _buildPharmacistPendingSection(BuildContext context) {
    final store = TrackingStore.instance;
    final queue = store.pharmacyQueue.take(3).toList();

    return _DashboardCard(
      title: 'Pending Orders',
      onTap: () => _openDetail(context, DashboardDetailKind.pharmacistPending),
      subtitle: 'Orders waiting for pharmacy review and dispensing',
      child: Column(
        children: [
          const SizedBox(height: 12),
          for (var i = 0; i < queue.length; i++) ...[
            if (i > 0) Divider(height: 18, color: _border(context)),
            _roleTaskRow(
              context,
              icon: Icons.assignment_outlined,
              title:
                  '${queue[i].id} — '
                  '${store.patientById(queue[i].patientId)?.fullName ?? queue[i].patientId}',
              subtitle:
                  '${store.medicationById(queue[i].medicationId)?.name ?? queue[i].medicationId} '
                  '${queue[i].doseAmount}, ${queue[i].frequencyLabel.tr}',
              trailingText: queue[i].priority == 'Routine'
                  ? 'Pending'
                  : queue[i].priority,
              trailingColor: AppColors.warning,
            ),
          ],
          if (queue.isEmpty)
            Text(
              'The pharmacy queue is empty.'.tr,
              style: TextStyle(color: _secondaryText(context), fontSize: 12),
            ),
        ],
      ),
    );
  }

  Widget _buildDoctorOrdersSection(BuildContext context) {
    final store = TrackingStore.instance;
    final userId = AuthGuard.currentUser?.id;
    final mine = store.orders
        .where((o) => o.prescribedById == userId)
        .take(3)
        .toList();

    return _DashboardCard(
      title: 'Your Orders',
      onTap: () => _openDetail(context, DashboardDetailKind.doctorOrders),
      subtitle: 'Latest orders and their pharmacy status',
      child: Column(
        children: [
          const SizedBox(height: 12),
          for (var i = 0; i < mine.length; i++) ...[
            if (i > 0) Divider(height: 18, color: _border(context)),
            _roleTaskRow(
              context,
              icon: Icons.assignment_outlined,
              title:
                  '${mine[i].id} — '
                  '${store.medicationById(mine[i].medicationId)?.name ?? mine[i].medicationId} '
                  '${mine[i].doseAmount}',
              subtitle:
                  '${store.patientById(mine[i].patientId)?.fullName ?? mine[i].patientId}'
                  ' — ${mine[i].frequencyLabel.tr}',
              trailingText: switch (mine[i].status) {
                TreatmentStatus.atPharmacy => 'At pharmacy',
                TreatmentStatus.withNurse => 'With nurse',
                TreatmentStatus.completed => 'Completed',
                TreatmentStatus.cancelled => 'Cancelled',
                TreatmentStatus.onHold => 'On hold',
              },
              trailingColor: switch (mine[i].status) {
                TreatmentStatus.atPharmacy ||
                TreatmentStatus.onHold => AppColors.warning,
                TreatmentStatus.withNurse => AppColors.success,
                TreatmentStatus.completed => AppColors.teal,
                TreatmentStatus.cancelled => _secondaryText(context),
              },
            ),
          ],
          if (mine.isEmpty)
            Text(
              'No prescriptions yet.'.tr,
              style: TextStyle(color: _secondaryText(context), fontSize: 12),
            ),
        ],
      ),
    );
  }

  Widget _roleTaskRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String trailingText,
    required Color trailingColor,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _tint(context),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 19, color: AppColors.teal),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.tr,
                style: TextStyle(
                  color: _primaryText(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle.tr,
                style: TextStyle(color: _secondaryText(context), fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          trailingText.tr,
          style: TextStyle(
            color: trailingColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // BOTTOM SECTION
  // =========================================================

  Widget _buildBottomSection(BuildContext context, double width) {
    if (width < 1050) {
      return Column(
        children: [
          _buildRecentActivity(context),
          const SizedBox(height: 18),
          _buildWristbandStatus(context),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 7, child: _buildRecentActivity(context)),
        const SizedBox(width: 18),
        Expanded(flex: 4, child: _buildWristbandStatus(context)),
      ],
    );
  }

  // =========================================================
  // RECENT ACTIVITY
  // =========================================================

  Widget _buildRecentActivity(BuildContext context) {
    final activities = [
      const _Activity(
        patient: 'Sarah Ali',
        medication: 'Metformin 500 mg',
        result: 'Verified',
        date: '17 Dec · 09:42',
        device: 'WB-2026-001',
        success: true,
      ),
      const _Activity(
        patient: 'Ahmed Hassan',
        medication: 'Amoxicillin 250 mg',
        result: 'Verified',
        date: '17 Dec · 09:30',
        device: 'WB-2026-001',
        success: true,
      ),
      const _Activity(
        patient: 'Noor Karim',
        medication: 'Insulin 100 IU',
        result: 'Mismatch',
        date: '17 Dec · 09:15',
        device: 'WB-2026-002',
        success: false,
      ),
      const _Activity(
        patient: 'Omar Saleh',
        medication: 'Aspirin 100 mg',
        result: 'Verified',
        date: '17 Dec · 08:55',
        device: 'WB-2026-001',
        success: true,
      ),
    ];

    return _DashboardCard(
      title: 'Recent Activity',
      subtitle: 'Latest treatment tracking activity',
      onTap: () => _openDetail(context, DashboardDetailKind.recentActivity),
      trailing: TextButton(
        onPressed: () =>
            _openDetail(context, DashboardDetailKind.recentActivity),
        child: Text(
          'View All'.tr,
          style: TextStyle(
            color: AppColors.teal,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 40,
              dataRowMinHeight: 52,
              dataRowMaxHeight: 58,
              horizontalMargin: 12,
              columnSpacing: 22,
              headingTextStyle: TextStyle(
                color: _secondaryText(context),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              dataTextStyle: TextStyle(
                color: _primaryText(context),
                fontSize: 11,
              ),
              columns: [
                DataColumn(label: Text('PATIENT'.tr)),
                DataColumn(label: Text('MEDICATION'.tr)),
                DataColumn(label: Text('RESULT'.tr)),
                DataColumn(label: Text('TIME'.tr)),
                DataColumn(label: Text('WRISTBAND'.tr)),
              ],
              rows: activities.map((activity) {
                return DataRow(
                  cells: [
                    DataCell(Text(activity.patient)),
                    DataCell(Text(activity.medication)),
                    DataCell(
                      _ResultBadge(
                        result: activity.result,
                        success: activity.success,
                      ),
                    ),
                    DataCell(Text(activity.date)),
                    DataCell(Text(activity.device)),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // WRISTBAND STATUS
  // =========================================================

  Widget _buildWristbandStatus(BuildContext context) {
    final store = TrackingStore.instance;
    final now = DateTime.now();
    final connected = store.wristbands.where((b) => b.connected).length;
    final green = store.lightCount(WristbandLight.doseGivenGreen, now);
    final lowBattery = store.wristbands
        .where((b) => b.batteryPercent < 20)
        .length;

    return _DashboardCard(
      title: 'Wristbands Status',
      onTap: () => _openDetail(context, DashboardDetailKind.wristbands),
      subtitle: 'One smart wristband per patient',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$connected/${store.wristbands.length} ${'online'.tr}',
            style: const TextStyle(
              color: AppColors.success,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: _canvas(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _border(context)),
            ),
            child: Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: _tint(context),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.watch_outlined,
                    color: AppColors.teal,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Smart wristbands'.tr,
                        style: TextStyle(
                          color: _primaryText(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Light follows the treatment workflow (simulation)'.tr,
                        style: TextStyle(
                          color: _secondaryText(context),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          _DeviceInfoRow(
            label: 'Connected',
            value: '$connected of ${store.wristbands.length}',
          ),
          const SizedBox(height: 13),
          _DeviceInfoRow(
            label: 'Green now (dose given)',
            value: '$green',
            valueColor: AppColors.success,
          ),
          const SizedBox(height: 13),
          _DeviceInfoRow(
            label: 'Low battery',
            value: lowBattery == 0 ? 'None below 20%' : '$lowBattery below 20%',
            valueColor: lowBattery == 0 ? null : AppColors.warning,
          ),
          if (AuthGuard.can(Permission.manageWristbands)) ...[
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 39,
              child: OutlinedButton.icon(
                onPressed: onOpenWristbands,
                icon: const Icon(Icons.watch_outlined, size: 15),
                label: Text(
                  'View Wristbands'.tr,
                  style: TextStyle(fontSize: 11),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _primaryText(context),
                  side: BorderSide(color: _border(context)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<int> values;
  final List<String> labels;
  final Color lineColor;
  final Color gridColor;
  final Color textColor;
  final Color fillColor;

  _LineChartPainter({
    required this.values,
    required this.labels,
    required this.lineColor,
    required this.gridColor,
    required this.textColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.isEmpty) return;

    const left = 8.0;
    const right = 8.0;
    const top = 15.0;
    const bottom = 25.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;

    final maxValue = values.reduce(math.max).toDouble();
    final minValue = values.reduce(math.min).toDouble();

    final range = (maxValue - minValue).abs() < 0.001
        ? 1.0
        : maxValue - minValue;

    // Grid
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.55)
      ..strokeWidth = 0.8;

    for (int i = 0; i < 4; i++) {
      final y = top + chartHeight * i / 3;

      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );
    }

    // Calculate chart points
    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = left + chartWidth * i / (values.length - 1);

      final normalizedValue = (values[i] - minValue) / range;

      final y = top + chartHeight - normalizedValue * chartHeight;

      points.add(Offset(x, y));
    }

    // Smooth line path
    final path = Path()..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];

      final middleX = (previous.dx + current.dx) / 2;

      path.cubicTo(
        middleX,
        previous.dy,
        middleX,
        current.dy,
        current.dx,
        current.dy,
      );
    }

    // Area fill
    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, top + chartHeight)
      ..lineTo(points.first.dx, top + chartHeight)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.20),
          fillColor.withValues(alpha: 0.03),
        ],
      ).createShader(Offset(0, top) & Size(size.width, chartHeight));

    canvas.drawPath(fillPath, fillPaint);

    // Main line
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);

    // Data points
    final pointBorderPaint = Paint()..color = fillColor;

    final pointPaint = Paint()..color = lineColor;

    for (final point in points) {
      canvas.drawCircle(point, 4.5, pointBorderPaint);
      canvas.drawCircle(point, 2.8, pointPaint);
    }

    // Bottom labels
    final labelCount = math.min(labels.length, values.length);

    final labelStyle = TextStyle(
      color: textColor,
      fontSize: 9,
      fontWeight: FontWeight.w500,
    );

    for (int i = 0; i < labelCount; i++) {
      final painter = TextPainter(
        text: TextSpan(text: labels[i], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      final x = points[i].dx - painter.width / 2;

      painter.paint(canvas, Offset(x, size.height - 16));
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.labels != labels ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.textColor != textColor ||
        oldDelegate.fillColor != fillColor;
  }
}

// =============================================================
// DASHBOARD CARD
// =============================================================

class _DashboardCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Widget child;
  final VoidCallback? onTap;

  const _DashboardCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
    this.onTap,
  });

  @override
  State<_DashboardCard> createState() => _DashboardCardState();
}

class _DashboardCardState extends State<_DashboardCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primary = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    final surface = isDark ? AppColors.darkSurface : AppColors.surface;

    final border = isDark ? AppColors.darkBorder : AppColors.border;

    return MouseRegion(
      cursor: widget.onTap == null
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: double.infinity,
          padding: const EdgeInsets.all(19),
          transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: _isHovered
                  ? AppColors.teal.withValues(alpha: 0.45)
                  : border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: isDark
                      ? (_isHovered ? 0.20 : 0.12)
                      : (_isHovered ? 0.09 : 0.045),
                ),
                blurRadius: _isHovered ? 22 : 14,
                offset: Offset(0, _isHovered ? 7 : 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title.tr,
                          style: TextStyle(
                            color: primary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: LanguageController.instance.isArabic
                                ? 0
                                : -0.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          widget.subtitle.tr,
                          style: TextStyle(color: secondary, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  if (widget.trailing != null) widget.trailing!,
                ],
              ),
              widget.child,
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================
// PERIOD LABEL
// =============================================================

class _PeriodLabel extends StatelessWidget {
  final String label;
  final IconData icon;

  const _PeriodLabel({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;

    final border = isDark ? AppColors.darkBorder : AppColors.border;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCanvas : AppColors.canvas,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: textColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// STATISTICS MODEL
// =============================================================

class _StatData {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final bool alert;
  final String trend;
  final DashboardDetailKind detail;

  const _StatData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.trend,
    required this.detail,
    this.alert = false,
  });
}

// =============================================================
// STAT CARD
// =============================================================

class _StatCard extends StatefulWidget {
  final _StatData data;
  final Color surface;
  final Color border;
  final Color primary;
  final Color secondary;
  final Color tint;
  final VoidCallback? onTap;

  const _StatCard({
    required this.data,
    required this.surface,
    required this.border,
    required this.primary,
    required this.secondary,
    required this.tint,
    this.onTap,
  });

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final accent = data.alert ? AppColors.warning : AppColors.teal;

    final iconBackground = data.alert
        ? (isDark ? const Color(0xFF40372B) : const Color(0xFFF7F0E3))
        : widget.tint;

    return MouseRegion(
      cursor: widget.onTap == null
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: widget.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: _isHovered ? accent.withValues(alpha: 0.5) : widget.border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: isDark
                      ? (_isHovered ? 0.22 : 0.13)
                      : (_isHovered ? 0.10 : 0.045),
                ),
                blurRadius: _isHovered ? 23 : 15,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    height: _isHovered ? 4 : 3,
                    color: accent.withValues(alpha: _isHovered ? 1 : 0.65),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(17, 19, 17, 17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              data.title.tr,
                              style: TextStyle(
                                color: widget.secondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: iconBackground,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(data.icon, color: accent, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 17),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              data.value,
                              style: TextStyle(
                                color: widget.primary,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.8,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              data.trend.tr,
                              style: TextStyle(
                                color: accent,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data.subtitle.tr,
                        style: TextStyle(color: widget.secondary, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================
// BAR CHART PAINTER
// =============================================================

class _BarChartPainter extends CustomPainter {
  final List<int> successful;
  final List<int> failed;
  final List<String> labels;
  final Color gridColor;
  final Color textColor;
  final Color successColor;
  final Color failedColor;

  _BarChartPainter({
    required this.successful,
    required this.failed,
    required this.labels,
    required this.gridColor,
    required this.textColor,
    required this.successColor,
    required this.failedColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const left = 32.0;
    const right = 8.0;
    const top = 14.0;
    const bottom = 28.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;
    final dataMax = [...successful, ...failed].reduce(math.max);
    final maxValue = dataMax == 0 ? 1.0 : dataMax.toDouble();

    // Grid
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.75)
      ..strokeWidth = 0.8;

    final labelStyle = TextStyle(
      color: textColor,
      fontSize: 9,
      fontWeight: FontWeight.w500,
    );

    for (int i = 0; i <= 4; i++) {
      final y = top + chartHeight * i / 4;

      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );

      final painter = TextPainter(
        text: TextSpan(
          text: (maxValue * (4 - i) / 4).round().toString(),
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      painter.paint(canvas, Offset(0, y - 6));
    }

    final groupWidth = chartWidth / labels.length;
    final barWidth = math.min(13.0, groupWidth * 0.24);

    for (int i = 0; i < labels.length; i++) {
      final centerX = left + groupWidth * (i + 0.5);

      final successHeight = successful[i] / maxValue * chartHeight;

      final failedHeight = failed[i] / maxValue * chartHeight;

      final successRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX - barWidth - 2,
          top + chartHeight - successHeight,
          barWidth,
          successHeight,
        ),
        const Radius.circular(5),
      );

      final failedRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX + 2,
          top + chartHeight - failedHeight,
          barWidth,
          failedHeight,
        ),
        const Radius.circular(5),
      );

      final successPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [successColor, successColor.withValues(alpha: 0.65)],
        ).createShader(successRect.outerRect);

      final failedPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [failedColor, failedColor.withValues(alpha: 0.65)],
        ).createShader(failedRect.outerRect);

      canvas.drawRRect(successRect, successPaint);
      canvas.drawRRect(failedRect, failedPaint);

      final labelPainter = TextPainter(
        text: TextSpan(text: labels[i], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      labelPainter.paint(
        canvas,
        Offset(centerX - labelPainter.width / 2, size.height - 18),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) {
    return oldDelegate.successful != successful ||
        oldDelegate.failed != failed ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.successColor != successColor ||
        oldDelegate.failedColor != failedColor;
  }
}

// =============================================================
// DONUT CHART PAINTER
// =============================================================

class _DonutChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _DonutChartPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final radius = math.min(size.width, size.height) / 2 - 10;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Background track
    final trackPaint = Paint()
      ..color = colors.first.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17;

    canvas.drawCircle(center, radius, trackPaint);

    // Segments
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.butt
      ..isAntiAlias = true;

    final total = values.fold<double>(0, (sum, value) => sum + value);

    if (total <= 0 || values.length != colors.length) return;

    const gap = 0.035;
    var startAngle = -math.pi / 2;

    for (int i = 0; i < values.length; i++) {
      final sweepAngle = (values[i] / total) * math.pi * 2;

      final visibleSweep = math.max(0.0, sweepAngle - gap);

      paint.color = colors[i];

      canvas.drawArc(rect, startAngle, visibleSweep, false, paint);

      startAngle += sweepAngle;
    }

    // Inner subtle circle
    final innerPaint = Paint()
      ..color = colors.first.withValues(alpha: 0.035)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius - 10, innerPaint);
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.colors != colors;
  }
}

// =============================================================
// LEGEND
// =============================================================

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Text(
          label.tr,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

// =============================================================
// DISTRIBUTION ROW
// =============================================================

class _DistributionRow extends StatelessWidget {
  final Color color;
  final String label;
  final String value;
  final Color primary;
  final Color secondary;

  const _DistributionRow({
    required this.color,
    required this.label,
    required this.value,
    required this.primary,
    required this.secondary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            label.tr,
            style: TextStyle(color: secondary, fontSize: 10),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: primary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// =============================================================
// MINI METRIC
// =============================================================

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color primary;
  final Color secondary;

  const _MiniMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.primary,
    required this.secondary,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.tr, style: TextStyle(color: secondary, fontSize: 9)),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// PRIORITY ITEM MODEL
// =============================================================

class _PriorityItem {
  final String patient;
  final String detail;
  final String reason;
  final String severity;
  final bool high;

  const _PriorityItem({
    required this.patient,
    required this.detail,
    required this.reason,
    required this.severity,
    required this.high,
  });
}

// =============================================================
// PRIORITY TILE
// =============================================================

class _PriorityTile extends StatelessWidget {
  final _PriorityItem item;
  final Color primary;
  final Color secondary;
  final Color border;

  const _PriorityTile({
    required this.item,
    required this.primary,
    required this.secondary,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    final accent = item.high ? AppColors.error : AppColors.warning;

    final background = item.high
        ? (_isDark(context) ? const Color(0xFF482A31) : const Color(0xFFFCEBED))
        : (_isDark(context)
              ? const Color(0xFF40372B)
              : const Color(0xFFF7F0E3));

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              item.high ? Icons.error_outline : Icons.schedule_outlined,
              color: accent,
              size: 17,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.patient,
                  style: TextStyle(
                    color: primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.detail,
                  style: TextStyle(color: secondary, fontSize: 9),
                ),
                const SizedBox(height: 5),
                Text(
                  item.reason.tr,
                  style: TextStyle(color: secondary, fontSize: 9),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              item.severity.tr,
              style: TextStyle(
                color: accent,
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
}

// =============================================================
// ACTIVITY MODEL
// =============================================================

class _Activity {
  final String patient;
  final String medication;
  final String result;
  final String date;
  final String device;
  final bool success;

  const _Activity({
    required this.patient,
    required this.medication,
    required this.result,
    required this.date,
    required this.device,
    required this.success,
  });
}

// =============================================================
// RESULT BADGE
// =============================================================

class _ResultBadge extends StatelessWidget {
  final String result;
  final bool success;

  const _ResultBadge({required this.result, required this.success});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final color = success ? AppColors.success : AppColors.error;

    final background = success
        ? (isDark ? const Color(0xFF1D4037) : const Color(0xFFE8F5ED))
        : (isDark ? const Color(0xFF482A31) : const Color(0xFFFCEBED));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            success ? Icons.check_circle_outline : Icons.error_outline,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            result,
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// DEVICE INFO ROW
// =============================================================

class _DeviceInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DeviceInfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primary = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return Row(
      children: [
        Expanded(
          child: Text(
            label.tr,
            style: TextStyle(color: secondary, fontSize: 10),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? primary,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
