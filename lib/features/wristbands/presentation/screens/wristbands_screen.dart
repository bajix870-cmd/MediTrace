import 'package:flutter/material.dart';

import '../../../../core/auth/auth_guard.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../medication_tracking/data/tracking_store.dart';

/// Smart wristbands — one per patient. Replaces the old RFID Devices
/// page: there is no reader device anymore; the band itself carries
/// the light state derived from the treatment workflow (amber at
/// pharmacy → teal ready → green after the nurse's dose until the
/// next scheduled dose → red when overdue / needs follow-up).
class WristbandsScreen extends StatefulWidget {
  const WristbandsScreen({super.key});

  @override
  State<WristbandsScreen> createState() => _WristbandsScreenState();
}

class _WristbandsScreenState extends State<WristbandsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _filter = 'All';

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _surface => _isDark ? AppColors.darkSurface : AppColors.surface;
  Color get _border => _isDark ? AppColors.darkBorder : AppColors.border;
  Color get _textPrimary =>
      _isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get _textSecondary =>
      _isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
  Color get _brand => _isDark ? AppColors.teal : AppColors.navy;
  Color get _brandTint => _isDark ? AppColors.darkTealTint : AppColors.tealTint;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _lightColor(WristbandLight light) => switch (light) {
    WristbandLight.off => _textSecondary,
    WristbandLight.atPharmacy || WristbandLight.dueSoon => AppColors.warning,
    WristbandLight.readyForNurse => AppColors.teal,
    WristbandLight.doseGivenGreen => AppColors.success,
    WristbandLight.overdue || WristbandLight.followUp => AppColors.error,
  };

  Future<void> _linkPatient(TrackingStore store, SmartWristband band) async {
    String? selectedPatientId = band.patientId;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${'Link'.tr} ${band.serialNumber}'),
        content: StatefulBuilder(
          builder: (context, setDialogState) =>
              DropdownButtonFormField<String?>(
                initialValue: selectedPatientId,
                decoration: InputDecoration(labelText: 'Patient'.tr),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Unassigned'.tr),
                  ),
                  for (final patient in store.patients.where((p) => p.isActive))
                    DropdownMenuItem<String?>(
                      value: patient.id,
                      child: Text('${patient.fullName} · ${patient.mrn}'),
                    ),
                ],
                onChanged: (value) =>
                    setDialogState(() => selectedPatientId = value),
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel'.tr),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Save Link'.tr),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    store.linkWristband(band.id, selectedPatientId);
    AppToast.show(
      context,
      message: selectedPatientId == null
          ? '${band.serialNumber} unassigned.'
          : '${band.serialNumber} linked to '
                '${store.patientById(selectedPatientId)?.fullName ?? 'patient'}.',
      type: ToastType.success,
    );
  }

  Widget _buildStatCard({
    required String title,
    required String subtitle,
    required String value,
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

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(
              label.tr,
              style: TextStyle(fontSize: 12, color: _textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBandCard(
    BuildContext context,
    TrackingStore store,
    SmartWristband band,
    DateTime now,
  ) {
    final patient = store.patientById(band.patientId);
    final light = patient == null
        ? WristbandLight.off
        : store.lightForPatient(patient.id, now);
    final canManage = AuthGuard.can(Permission.manageWristbands);
    final lowBattery = band.batteryPercent < 20;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _brandTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.watch_outlined,
                  color: _isDark ? AppColors.teal : AppColors.navy,
                  size: 24,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      band.serialNumber,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${'Smart wristband'.tr} · ${band.id}'
                      '${patient == null ? '' : ' · ${patient.wardId}'}',
                      style: TextStyle(fontSize: 12, color: _textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        StatusBadge(
                          label: band.connected ? 'Connected' : 'Disconnected',
                          type: band.connected
                              ? StatusType.success
                              : StatusType.error,
                          icon: band.connected ? Icons.wifi : Icons.wifi_off,
                        ),
                        if (patient != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              color: _lightColor(light)
                                  .withValues(alpha: _isDark ? 0.18 : 0.10),
                              borderRadius: BorderRadius.circular(
                                AppRadius.full,
                              ),
                              border: Border.all(
                                color: _lightColor(light)
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 9,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: _lightColor(light),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  '${'Light:'.tr} ${light.label}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _lightColor(light),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: !canManage
                    ? 'No wristband permission'
                    : band.connected
                    ? 'Disconnect (simulation)'
                    : 'Connect (simulation)',
                onPressed: canManage
                    ? () {
                        store.toggleWristbandConnection(band.id);
                        AppToast.show(
                          context,
                          message: band.connected
                              ? '${band.serialNumber} disconnected (simulation).'
                              : '${band.serialNumber} connected (simulation).',
                        );
                      }
                    : null,
                icon: Icon(band.connected ? Icons.link_off : Icons.link),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          _infoRow(
            'Linked patient',
            patient == null ? 'Unassigned' : patient.fullName,
          ),
          _infoRow(
            'Light state',
            patient == null ? 'Off (unassigned)' : light.label,
          ),
          _infoRow(
            'Last seen',
            band.lastSeenAt == null
                ? 'Never'
                : trackingFormatDateTime(band.lastSeenAt!),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.battery_std_outlined,
                size: 18,
                color: lowBattery ? AppColors.error : _textSecondary,
              ),
              const SizedBox(width: 10),
              Text(
                'Battery'.tr,
                style: TextStyle(fontSize: 12, color: _textSecondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: LinearProgressIndicator(
                    value: band.batteryPercent / 100,
                    color: lowBattery ? AppColors.error : AppColors.teal,
                    backgroundColor: _brandTint.withValues(alpha: 0.55),
                    minHeight: 7,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${band.batteryPercent}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: lowBattery ? AppColors.error : _textPrimary,
                ),
              ),
              if (canManage) ...[
                const SizedBox(width: 6),
                TextButton.icon(
                  onPressed: () => _linkPatient(store, band),
                  icon: const Icon(Icons.person_add_outlined, size: 16),
                  label: Text(
                    patient == null ? 'Link patient'.tr : 'Re-link'.tr,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = TrackingStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final now = DateTime.now();
        final bands = store.wristbands.where((band) {
          if (_filter == 'Connected' && !band.connected) return false;
          if (_filter == 'Disconnected' && band.connected) return false;
          if (_filter == 'Low battery' && band.batteryPercent >= 20) {
            return false;
          }
          if (_query.isEmpty) return true;
          final q = _query.toLowerCase();
          final patient = store.patientById(band.patientId);
          return band.serialNumber.toLowerCase().contains(q) ||
              band.id.toLowerCase().contains(q) ||
              (patient?.fullName.toLowerCase().contains(q) ?? false);
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Smart Wristbands'.tr,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'One smart wristband per patient. Its light mirrors the treatment: amber at pharmacy, teal when ready, green after the nurse\'s dose until the next scheduled dose.'
                    .tr,
                style: TextStyle(fontSize: 13, color: _textSecondary),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Wristband Light Guide'.tr,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 20,
                      runSpacing: 10,
                      children: [
                        for (final item in const [
                          ('At pharmacy', AppColors.warning),
                          ('Ready for nurse', AppColors.teal),
                          ('Dose given', AppColors.success),
                          ('Follow-up / overdue', AppColors.error),
                        ])
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 13,
                                height: 13,
                                decoration: BoxDecoration(
                                  color: item.$2,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                item.$1.tr,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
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
                        child: _buildStatCard(
                          title: 'Total Wristbands',
                          subtitle: 'Registered in system',
                          value: '${store.wristbands.length}',
                          icon: Icons.watch_outlined,
                          color: _brand,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _buildStatCard(
                          title: 'Connected',
                          subtitle: 'Currently online',
                          value:
                              '${store.wristbands.where((b) => b.connected).length}',
                          icon: Icons.wifi,
                          color: AppColors.success,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _buildStatCard(
                          title: 'Low Battery',
                          subtitle: 'Below 20% — charge soon',
                          value:
                              '${store.wristbands.where((b) => b.batteryPercent < 20).length}',
                          icon: Icons.battery_alert_outlined,
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Registered Wristbands'.tr,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${bands.length} ${'wristbands displayed — connection is simulated in this phase; live BLE pairing arrives with the hardware integration.'.tr}',
                      style: TextStyle(fontSize: 12, color: _textSecondary),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: 'Search wristbands'.tr,
                        hintText: 'Serial or patient name'.tr,
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (value) =>
                          setState(() => _query = value.trim()),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final filter in const [
                          'All',
                          'Connected',
                          'Disconnected',
                          'Low battery',
                        ])
                          ChoiceChip(
                            label: Text(filter.tr),
                            selected: _filter == filter,
                            onSelected: (_) => setState(() => _filter = filter),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (bands.isEmpty)
                      EmptyState(
                        icon: Icons.watch_outlined,
                        title: 'No wristbands found'.tr,
                        description: 'Try a different search or filter.'.tr,
                      )
                    else
                      for (final band in bands)
                        _buildBandCard(context, store, band, now),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
