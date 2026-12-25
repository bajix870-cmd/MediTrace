import 'package:flutter/material.dart';

import '../../../../core/auth/auth_guard.dart';
import '../../../../core/auth/user_role.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/tracking_store.dart';

/// Medication tracking — replaces the old RFID verification scan.
///
/// A treatment is tracked end to end:
///   1. the doctor prescribes (dose, quantity, frequency),
///   2. the pharmacist confirms and the wristband turns amber
///      ("at pharmacy") until availability is confirmed,
///   3. the nurse confirms administration — the patient's wristband
///      turns green and stays green until the next scheduled dose.
/// There is no device scan and no admin confirmation step: the
/// nurse's confirmation is the final step before the dose is given.
class MedicationTrackingScreen extends StatefulWidget {
  const MedicationTrackingScreen({super.key});

  @override
  State<MedicationTrackingScreen> createState() =>
      _MedicationTrackingScreenState();
}

class _MedicationTrackingScreenState extends State<MedicationTrackingScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedOrderId;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _surface => _isDark ? AppColors.darkSurface : AppColors.surface;
  Color get _border => _isDark ? AppColors.darkBorder : AppColors.border;
  Color get _brandTint => _isDark ? AppColors.darkTealTint : AppColors.tealTint;
  Color get _textPrimary =>
      _isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get _textSecondary =>
      _isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

  TrackingStore get _store => TrackingStore.instance;

  bool get _isDoctor =>
      AuthGuard.isDoctor && AuthGuard.can(Permission.createMedicationOrder);
  bool get _isPharmacist =>
      AuthGuard.isPharmacist && AuthGuard.can(Permission.dispenseMedication);
  bool get _isNurse =>
      AuthGuard.isNurse && AuthGuard.can(Permission.administerMedication);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _statusColor(TreatmentStatus status) => switch (status) {
    TreatmentStatus.atPharmacy => AppColors.warning,
    TreatmentStatus.withNurse => AppColors.teal,
    TreatmentStatus.onHold => Colors.blueGrey,
    TreatmentStatus.completed => AppColors.success,
    TreatmentStatus.cancelled => AppColors.error,
  };

  StatusType _statusType(TreatmentStatus status) => switch (status) {
    TreatmentStatus.atPharmacy => StatusType.warning,
    TreatmentStatus.withNurse => StatusType.info,
    TreatmentStatus.onHold => StatusType.neutral,
    TreatmentStatus.completed => StatusType.success,
    TreatmentStatus.cancelled => StatusType.error,
  };

  Color _lightColor(WristbandLight light) => switch (light) {
    WristbandLight.off => _textSecondary,
    WristbandLight.atPharmacy || WristbandLight.dueSoon => AppColors.warning,
    WristbandLight.readyForNurse => AppColors.teal,
    WristbandLight.doseGivenGreen => AppColors.success,
    WristbandLight.overdue || WristbandLight.followUp => AppColors.error,
  };

  Widget _lightChip(WristbandLight light) {
    final color = _lightColor(light);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: _isDark ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(
            light.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<String?> _askReason(String title, String hint) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title.tr),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Reason'.tr,
            hintText: hint.tr,
          ),
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              Navigator.pop(dialogContext, value.trim());
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Back'.tr),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) Navigator.pop(dialogContext, text);
            },
            child: Text('Confirm'.tr),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  String get _actorId => AuthGuard.currentUser?.id ?? 'unknown';
  String get _actorRole => AuthGuard.currentUser?.role.displayName ?? '';

  // ------------------------------------------------------------ actions

  void _confirmPharmacy(TreatmentOrder order) {
    final ok = _store.confirmPharmacy(
      order.id,
      actorId: _actorId,
      actorRoleName: _actorRole,
    );
    if (!mounted) return;
    AppToast.show(
      context,
      message: ok
          ? 'Pharmacy confirmed — ${order.quantityTotal} doses reserved. '
                'Wristband: ready for nurse.'
          : 'Insufficient available stock for ${order.quantityTotal} doses.',
      type: ok ? ToastType.success : ToastType.error,
    );
  }

  Future<void> _holdOrder(TreatmentOrder order) async {
    final reason = await _askReason(
      'Request clarification',
      'e.g. Dose amount unclear',
    );
    if (reason == null || !mounted) return;
    _store.putOnHold(
      order.id,
      reason,
      actorId: _actorId,
      actorRoleName: _actorRole,
    );
    AppToast.show(
      context,
      message: 'Sent back to the doctor for clarification.',
    );
  }

  Future<void> _cancelOrder(TreatmentOrder order) async {
    final reason = await _askReason(
      'Cancel treatment',
      'e.g. Prescription changed',
    );
    if (reason == null || !mounted) return;
    _store.cancelTreatment(
      order.id,
      reason,
      actorId: _actorId,
      actorRoleName: _actorRole,
    );
    AppToast.show(context, message: 'Treatment cancelled.');
  }

  Future<void> _recordDose(TreatmentOrder order, DoseOutcome outcome) async {
    String? reason;
    if (outcome != DoseOutcome.administered) {
      reason = await _askReason(
        outcome == DoseOutcome.refused ? 'Dose refused' : 'Dose missed',
        'e.g. Patient refused',
      );
      if (reason == null || !mounted) return;
    }
    _store.recordDose(
      order.id,
      outcome,
      reason: reason,
      actorId: _actorId,
      actorRoleName: _actorRole,
    );
    if (!mounted) return;
    final updated = _store.orderById(order.id);
    AppToast.show(
      context,
      message: outcome == DoseOutcome.administered
          ? 'Dose administered. The wristband is now GREEN and stays '
                'green until the next dose'
                '${updated == null ? '' : ' (${trackingFormatDateTime(updated.nextDoseAt)})'}.'
          : 'Recorded. Wristband: needs follow-up — doctor notified.',
      type: outcome == DoseOutcome.administered
          ? ToastType.success
          : ToastType.warning,
    );
  }

  void _showNewTreatment() {
    showDialog<void>(
      context: context,
      builder: (_) => const _NewTreatmentDialog(),
    );
  }

  // ------------------------------------------------------------ pieces

  Widget _statCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.tr,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle.tr,
                  style: TextStyle(fontSize: 10, color: _textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label.tr,
              style: TextStyle(fontSize: 12, color: _textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value.tr,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderCard(TreatmentOrder order, DateTime now, bool selected) {
    final patient = _store.patientById(order.patientId);
    final medication = _store.medicationById(order.medicationId);
    final light = TrackingStore.lightForOrder(order, now);
    final open =
        order.status != TreatmentStatus.completed &&
        order.status != TreatmentStatus.cancelled;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: selected ? _brandTint.withValues(alpha: 0.55) : _surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(
          color: selected ? AppColors.teal : _border,
          width: selected ? 1.4 : 1,
        ),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        leading: Icon(
          Icons.medication_outlined,
          color: _statusColor(order.status),
        ),
        title: Text(
          '${order.id} — ${medication?.name ?? ''} ${order.doseAmount}',
          style: TextStyle(fontWeight: FontWeight.w700, color: _textPrimary),
        ),
        subtitle: Text(
          '${patient?.fullName ?? order.patientId}'
          ' · ${order.frequencyLabel.tr} · ${order.dosesGiven}/${order.quantityTotal} ${'given'.tr}'
          '${open ? ' · Next ${trackingFormatDateTime(order.nextDoseAt)} (${trackingRelative(order.nextDoseAt, now)})' : ''}'
          '${order.status == TreatmentStatus.atPharmacy ? ' · waiting ${trackingRelative(order.createdAt, now)}' : ''}',
        ),
        trailing: Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (patient?.wristbandId != null) _lightChip(light),
            StatusBadge(
              label: order.status.label,
              type: _statusType(order.status),
            ),
          ],
        ),
        onTap: () => setState(() => _selectedOrderId = order.id),
      ),
    );
  }

  Widget _detailCard(TreatmentOrder order, DateTime now) {
    final patient = _store.patientById(order.patientId);
    final medication = _store.medicationById(order.medicationId);
    final band = patient == null
        ? null
        : _store.wristbandForPatient(patient.id);
    final light = TrackingStore.lightForOrder(order, now);
    final steps = _store.stepsForOrder(order.id);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${medication?.name ?? ''} ${order.doseAmount}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
              ),
              _lightChip(light),
              const SizedBox(width: 8),
              StatusBadge(
                label: order.status.label,
                type: _statusType(order.status),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(order.id, style: TextStyle(fontSize: 12, color: _textSecondary)),
          const SizedBox(height: 14),
          _detailRow('Patient', patient?.fullName ?? order.patientId),
          _detailRow(
            'Allergies',
            (patient?.allergies.isEmpty ?? true)
                ? 'None recorded'
                : patient!.allergies.join(', '),
          ),
          _detailRow(
            'Regimen',
            '${order.quantityTotal} ${'doses'.tr} · ${order.frequencyLabel.tr} · ${order.route.tr}',
          ),
          _detailRow(
            'Progress',
            '${order.dosesGiven} ${'given'.tr} · ${order.dosesSkipped} ${'skipped'.tr} · '
                '${'next dose'.tr} ${order.dosesRemaining <= 0 ? '—' : '${order.nextDoseNumber} ${'of'.tr} ${order.quantityTotal}'}',
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: order.quantityTotal == 0
                        ? 0
                        : (order.dosesGiven + order.dosesSkipped) /
                              order.quantityTotal,
                    minHeight: 8,
                    color: AppColors.teal,
                    backgroundColor: _isDark
                        ? AppColors.darkSubtle
                        : AppColors.subtle,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${order.dosesGiven}/${order.quantityTotal} ${'given'.tr}',
                style: TextStyle(fontSize: 12, color: _textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _detailRow('Priority', order.priority),
          _detailRow(
            'Next dose',
            order.status == TreatmentStatus.withNurse
                ? '${trackingFormatDateTime(order.nextDoseAt)} (${trackingRelative(order.nextDoseAt, now)})'
                : '—',
          ),
          _detailRow('Prescribed by', order.prescribedById),
          _detailRow(
            'Pharmacy confirmed',
            order.pharmacyConfirmedAt == null
                ? 'Not yet'
                : trackingFormatDateTime(order.pharmacyConfirmedAt!),
          ),
          _detailRow(
            'Wristband',
            band == null
                ? 'Not linked'
                : '${band.serialNumber} · battery ${band.batteryPercent}% · '
                      '${band.connected ? 'connected' : 'disconnected (simulation)'}',
          ),
          if (order.notes.isNotEmpty) _detailRow('Notes', order.notes),
          if (light == WristbandLight.doseGivenGreen) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadius.medium),
                border: Border.all(color: AppColors.success),
              ),
              child: Text(
                '${'The wristband is GREEN — the dose was given and it will stay green until the next dose at'.tr} ${trackingFormatDateTime(order.nextDoseAt)}.',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _isDark ? const Color(0xFF55C99A) : AppColors.success,
                ),
              ),
            ),
          ],
          if (order.needsFollowUp) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadius.medium),
                border: Border.all(color: AppColors.error),
              ),
              child: Text(
                'Needs doctor follow-up — a dose was refused or missed (wristband red steady).'
                    .tr,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _isDark ? const Color(0xFFFF777F) : AppColors.error,
                ),
              ),
            ),
          ],
          const Divider(height: 28),
          Text(
            'Journey Timeline'.tr,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          for (final step in steps)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.fiber_manual_record,
                    size: 10,
                    color: AppColors.teal,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${step.action.label} — ${step.actorRoleName} (${step.actorId}) · '
                      '${trackingFormatDateTime(step.createdAt)}'
                      '${step.reason == null ? '' : '\n${'Reason:'.tr} ${step.reason}'}',
                      style: TextStyle(fontSize: 12, color: _textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          _actionButtons(order),
        ],
      ),
    );
  }

  Widget _actionButtons(TreatmentOrder order) {
    final buttons = <Widget>[];

    // Doctor steps: resume a held treatment, cancel a treatment.
    if (_isDoctor && order.status == TreatmentStatus.onHold) {
      buttons.add(
        OutlinedButton.icon(
          onPressed: () {
            _store.resumeTreatment(
              order.id,
              actorId: _actorId,
              actorRoleName: _actorRole,
            );
            AppToast.show(
              context,
              message: 'Treatment resumed — back at pharmacy.',
            );
          },
          icon: const Icon(Icons.play_circle_outline),
          label: Text('Resume Prescription'.tr),
        ),
      );
    }
    if (_isDoctor &&
        order.status != TreatmentStatus.completed &&
        order.status != TreatmentStatus.cancelled) {
      buttons.add(
        OutlinedButton.icon(
          onPressed: () => _cancelOrder(order),
          icon: const Icon(Icons.cancel_outlined),
          label: Text('Cancel Treatment'.tr),
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
        ),
      );
    }

    // Pharmacist steps: confirm availability / reserve, or clarify.
    if (_isPharmacist &&
        (order.status == TreatmentStatus.atPharmacy ||
            order.status == TreatmentStatus.onHold)) {
      buttons.add(
        OutlinedButton.icon(
          onPressed: () => _holdOrder(order),
          icon: const Icon(Icons.pause_circle_outline),
          label: Text('Request Clarification'.tr),
        ),
      );
      buttons.add(
        FilledButton.icon(
          onPressed: () => _confirmPharmacy(order),
          icon: const Icon(Icons.inventory_outlined),
          label: Text('Confirm & Reserve Stock'.tr),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.teal,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      );
    }

    // Nurse steps: the final confirmation — administer / refused / missed.
    if (_isNurse && order.status == TreatmentStatus.withNurse) {
      buttons.add(
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _recordDose(order, DoseOutcome.refused),
                icon: const Icon(Icons.block),
                label: Text('Refused'.tr),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _recordDose(order, DoseOutcome.missed),
                icon: const Icon(Icons.schedule),
                label: Text('Missed'.tr),
              ),
            ),
          ],
        ),
      );
      buttons.add(
        FilledButton.icon(
          onPressed: () => _recordDose(order, DoseOutcome.administered),
          icon: const Icon(Icons.check_circle_outline),
          label: Text('Confirm Administered — Give Dose'.tr),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.success,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    if (buttons.isEmpty) {
      return Text(
        order.status == TreatmentStatus.completed
            ? 'Course completed.'
            : order.status == TreatmentStatus.cancelled
            ? 'Treatment cancelled.'
            : 'No action available for your role at this step. '
                  'Waiting for: '
                  '${order.status == TreatmentStatus.atPharmacy
                      ? 'pharmacy confirmation'
                      : order.status == TreatmentStatus.onHold
                      ? 'doctor to resume'
                      : 'the nurse'} — '
                  'no admin approval is required.',
        style: TextStyle(fontSize: 13, color: _textSecondary),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final button in buttons) ...[button, const SizedBox(height: 10)],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final now = DateTime.now();
        final filtered =
            _store.orders.where((order) {
              if (_query.isEmpty) return true;
              final q = _query.toLowerCase();
              final patient = _store.patientById(order.patientId);
              final medication = _store.medicationById(order.medicationId);
              return order.id.toLowerCase().contains(q) ||
                  (patient?.fullName.toLowerCase().contains(q) ?? false) ||
                  (medication?.name.toLowerCase().contains(q) ?? false) ||
                  order.status.label.toLowerCase().contains(q);
            }).toList()..sort((a, b) {
              int rank(TreatmentStatus s) => switch (s) {
                TreatmentStatus.atPharmacy => 0,
                TreatmentStatus.withNurse => 1,
                TreatmentStatus.onHold => 2,
                TreatmentStatus.completed => 3,
                TreatmentStatus.cancelled => 4,
              };
              final byStatus = rank(a.status).compareTo(rank(b.status));
              return byStatus != 0
                  ? byStatus
                  : a.nextDoseAt.compareTo(b.nextDoseAt);
            });

        final selectedId = filtered.any((o) => o.id == _selectedOrderId)
            ? _selectedOrderId
            : (filtered.isEmpty ? null : filtered.first.id);
        final selected = selectedId == null
            ? null
            : _store.orderById(selectedId);

        final overdueCount = _store.nurseQueue
            .where((o) => TrackingStore.isDoseOverdue(o, now))
            .length;

        final listColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (filtered.isEmpty)
              const EmptyState(
                icon: Icons.assignment_outlined,
                title: 'No treatments found',
                description: 'Treatments will appear here.',
              )
            else
              for (final order in filtered)
                _orderCard(order, now, order.id == selectedId),
          ],
        );

        final detail = selected == null
            ? const EmptyState(
                icon: Icons.touch_app_outlined,
                title: 'Select a treatment',
                description: 'Choose a treatment to see its journey.',
              )
            : _detailCard(selected, now);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 700;
                  final titleBlock = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Medication Tracking'.tr,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Doctor prescribes → pharmacist confirms availability → nurse confirms administration. The wristband turns GREEN after the dose and stays green until the next dose.'
                            .tr,
                        style: TextStyle(fontSize: 13, color: _textSecondary),
                      ),
                    ],
                  );
                  final newButton = _isDoctor
                      ? FilledButton.icon(
                          onPressed: _showNewTreatment,
                          icon: const Icon(Icons.add, size: 18),
                          label: Text('New Prescription'.tr),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.teal,
                            foregroundColor: Colors.white,
                          ),
                        )
                      : null;
                  if (compact || newButton == null) return titleBlock;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: titleBlock),
                      const SizedBox(width: 16),
                      newButton,
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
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
                      SizedBox(
                        width: width,
                        child: _statCard(
                          title: 'At Pharmacy',
                          value: '${_store.pharmacyQueue.length}',
                          subtitle: 'Waiting for confirmation',
                          icon: Icons.hourglass_top_outlined,
                          color: AppColors.warning,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _statCard(
                          title: 'With Nurse',
                          value: '${_store.nurseQueue.length}',
                          subtitle: 'Confirmed — ready to give',
                          icon: Icons.verified_user_outlined,
                          color: AppColors.teal,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _statCard(
                          title: 'Overdue Doses',
                          value: '$overdueCount',
                          subtitle:
                              '${_store.lightCount(WristbandLight.doseGivenGreen, now)} ${'bands green now'.tr}',
                          icon: Icons.error_outline,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Search treatments'.tr,
                  hintText: 'Treatment ID, patient, medication, or status'.tr,
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => _query = value.trim()),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 1100 && selected != null) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: listColumn),
                        const SizedBox(width: 20),
                        Expanded(flex: 6, child: detail),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [listColumn, const SizedBox(height: 20), detail],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------
// New prescription (doctor) dialog
// ---------------------------------------------------------------------

class _NewTreatmentDialog extends StatefulWidget {
  const _NewTreatmentDialog();

  @override
  State<_NewTreatmentDialog> createState() => _NewTreatmentDialogState();
}

class _NewTreatmentDialogState extends State<_NewTreatmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _doseController = TextEditingController();
  final _quantityController = TextEditingController(text: '8');
  final _notesController = TextEditingController();

  String? _patientId;
  String? _medicationId;
  String _intervalKey = '8';
  String _route = 'Oral';
  String _priority = 'Routine';
  late DateTime _firstDoseAt;

  static const _intervals = <String, String>{
    '4': 'Every 4 hours',
    '6': 'Every 6 hours',
    '8': 'Every 8 hours',
    '12': 'Every 12 hours',
    '24': 'Once daily',
  };

  TrackingStore get _store => TrackingStore.instance;

  @override
  void initState() {
    super.initState();
    _patientId = _store.patients.isEmpty ? null : _store.patients.first.id;
    _medicationId = _store.medications.isEmpty
        ? null
        : _store.medications.first.id;
    _doseController.text = _store.medicationById(_medicationId)?.strength ?? '';
    _firstDoseAt = DateTime.now().add(const Duration(hours: 1));
  }

  @override
  void dispose() {
    _doseController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  TrackedPatient? get _patient => _store.patientById(_patientId);
  TrackedMedication? get _medication => _store.medicationById(_medicationId);

  bool get _allergyConflict {
    final patient = _patient;
    final medication = _medication;
    return patient != null &&
        medication != null &&
        patient.hasAllergyTo(medication.allergenGroup);
  }

  int get _intervalHours => int.tryParse(_intervalKey) ?? 8;
  String get _frequencyLabel =>
      _intervals[_intervalKey] ?? 'Every $_intervalHours hours';

  Future<void> _pickFirstDose() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _firstDoseAt,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_firstDoseAt),
    );
    if (time == null || !mounted) return;
    setState(() {
      _firstDoseAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final patient = _patient;
    final medication = _medication;
    if (patient == null || medication == null) {
      AppToast.show(
        context,
        message: 'Please select a patient and a medication.',
        type: ToastType.error,
      );
      return;
    }
    if (_allergyConflict) {
      AppToast.show(
        context,
        message: 'Allergy conflict — prescription blocked.',
        type: ToastType.error,
      );
      return;
    }
    final user = AuthGuard.currentUser;
    final order = _store.createTreatment(
      patientId: patient.id,
      medicationId: medication.id,
      doseAmount: _doseController.text.trim(),
      quantityTotal: int.parse(_quantityController.text.trim()),
      intervalHours: _intervalHours,
      frequencyLabel: _frequencyLabel,
      route: _route,
      priority: _priority,
      firstDoseAt: _firstDoseAt,
      notes: _notesController.text.trim(),
      actorId: user?.id ?? 'unknown',
      actorRoleName: user?.role.displayName ?? '',
    );
    if (!mounted) return;
    Navigator.pop(context);
    AppToast.show(
      context,
      message:
          '${'Prescription'.tr} ${order.id} ${'sent to pharmacy — wristband: at pharmacy (amber).'.tr}',
      type: ToastType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;
    final lastDose = quantity > 1
        ? _firstDoseAt.add(Duration(hours: _intervalHours * (quantity - 1)))
        : _firstDoseAt;

    return AlertDialog(
      title: Text('New Prescription'.tr),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_patient != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          (_patient!.allergies.isEmpty
                                  ? AppColors.teal
                                  : AppColors.error)
                              .withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(
                        color: _patient!.allergies.isEmpty
                            ? AppColors.teal
                            : AppColors.error,
                      ),
                    ),
                    child: Text(
                      '${_patient!.fullName} · ${_patient!.mrn} · ${_patient!.wardId}\n'
                      '${_patient!.allergies.isEmpty ? 'No recorded allergies' : 'ALLERGIES: ${_patient!.allergies.join(', ')}'}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: primaryText,
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _patientId,
                  decoration: InputDecoration(
                    labelText: 'Patient'.tr,
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  items: [
                    for (final patient in _store.patients.where(
                      (p) => p.isActive,
                    ))
                      DropdownMenuItem(
                        value: patient.id,
                        child: Text(
                          '${patient.fullName} · ${patient.mrn} · ${patient.wardId}',
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _patientId = value),
                  validator: (value) =>
                      value == null ? 'Select a patient'.tr : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _medicationId,
                  decoration: InputDecoration(
                    labelText: 'Medication'.tr,
                    prefixIcon: Icon(Icons.medication_outlined),
                  ),
                  items: [
                    for (final medication in _store.medications)
                      DropdownMenuItem(
                        value: medication.id,
                        child: Text(
                          '${medication.name} ${medication.strength} (${medication.form})',
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _medicationId = value;
                      final selected = _store.medicationById(value);
                      if (selected != null) {
                        _doseController.text = selected.strength;
                      }
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Select a medication'.tr : null,
                ),
                if (_medication != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${'Available:'.tr} ${_medication!.availableQuantity} · '
                    '${'Reserved:'.tr} ${_medication!.reservedQuantity}',
                    style: TextStyle(
                      fontSize: 12,
                      color: primaryText.withValues(alpha: 0.65),
                    ),
                  ),
                ],
                if (_allergyConflict) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(color: AppColors.error),
                    ),
                    child: Text(
                      '${'ALLERGY CONFLICT:'.tr} ${_patient?.fullName ?? 'Patient'} ${'is allergic to'.tr} '
                      '${_medication?.allergenGroup}. ${'This prescription is blocked.'.tr}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFFFF777F)
                            : AppColors.error,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _doseController,
                        decoration: InputDecoration(
                          labelText: 'Dose amount'.tr,
                          hintText: 'e.g. 500 mg'.tr,
                        ),
                        validator: (value) => (value?.trim().isEmpty ?? true)
                            ? 'Enter the dose amount'.tr
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Quantity (doses)'.tr,
                        ),
                        validator: (value) {
                          final n = int.tryParse(value?.trim() ?? '');
                          return (n == null || n <= 0)
                              ? 'Enter a valid quantity'.tr
                              : null;
                        },
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _intervalKey,
                        decoration: InputDecoration(labelText: 'Frequency'.tr),
                        items: [
                          for (final entry in _intervals.entries)
                            DropdownMenuItem(
                              value: entry.key,
                              child: Text(entry.value),
                            ),
                        ],
                        onChanged: (value) =>
                            setState(() => _intervalKey = value ?? '8'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _route,
                        decoration: InputDecoration(labelText: 'Route'.tr),
                        items: [
                          DropdownMenuItem(
                            value: 'Oral',
                            child: Text('Oral'.tr),
                          ),
                          DropdownMenuItem(
                            value: 'IV',
                            child: Text('Intravenous'.tr),
                          ),
                          DropdownMenuItem(
                            value: 'IM',
                            child: Text('Intramuscular'.tr),
                          ),
                          DropdownMenuItem(
                            value: 'SC',
                            child: Text('Subcutaneous'.tr),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _route = value ?? 'Oral'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _priority,
                        decoration: InputDecoration(labelText: 'Priority'.tr),
                        items: [
                          DropdownMenuItem(
                            value: 'Routine',
                            child: Text('Routine'.tr),
                          ),
                          DropdownMenuItem(
                            value: 'Urgent',
                            child: Text('Urgent'.tr),
                          ),
                          DropdownMenuItem(
                            value: 'STAT',
                            child: Text('STAT'.tr),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _priority = value ?? 'Routine'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: _pickFirstDose,
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'First dose'.tr,
                            prefixIcon: Icon(Icons.calendar_month_outlined),
                          ),
                          child: Text(trackingFormatDateTime(_firstDoseAt)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(labelText: 'Notes (optional)'.tr),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                Text(
                  '${'Course:'.tr} $quantity ${'doses'.tr} · ${'first'.tr} '
                  '${trackingFormatDateTime(_firstDoseAt)} · ${'last'.tr} '
                  '${trackingFormatDateTime(lastDose)} · ${'pharmacy SLA'.tr} '
                  '${_priority == 'STAT'
                      ? '5 minutes'.tr
                      : _priority == 'Urgent'
                      ? '15 minutes'.tr
                      : '30 minutes'.tr}',
                  style: TextStyle(
                    fontSize: 12,
                    color: primaryText.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'.tr),
        ),
        FilledButton(
          onPressed: _allergyConflict ? null : _submit,
          child: Text(
            _allergyConflict
                ? 'Blocked — allergy conflict'
                : 'Send to Pharmacy',
          ),
        ),
      ],
    );
  }
}
