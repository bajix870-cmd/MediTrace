import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/verification_state.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  VerificationState currentState = VerificationState.waitingForScan;

  String selectedResult = 'Verified';

  String patientName = 'James Anderson';
  String patientId = 'PT-001';
  String patientRfid = 'RFID-P-001';

  String medicationName = 'Paracetamol';
  String medicationDosage = '500 mg';
  String medicationRfid = 'RFID-M-001';

  String orderId = 'MO-2026-001';
  String prescribedBy = 'Dr. Maya Chen';

  String resultMessage = 'Ready to begin patient verification.';
  String resultAction = 'Scan the patient RFID card to begin.';

  bool isProcessing = false;

  // ---------------------------------------------------------------------------
  // Theme Helpers
  // ---------------------------------------------------------------------------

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

  Color _subtle(BuildContext context) =>
      _isDark(context) ? AppColors.darkSubtle : AppColors.subtle;

  Color _border(BuildContext context) =>
      _isDark(context) ? AppColors.darkBorder : AppColors.border;

  Color _tealTint(BuildContext context) =>
      _isDark(context) ? AppColors.darkTealTint : AppColors.tealTint;

  // ---------------------------------------------------------------------------
  // Verification State
  // ---------------------------------------------------------------------------

  Color get stateColor {
    switch (currentState) {
      case VerificationState.verified:
        return AppColors.success;

      case VerificationState.mismatch:
      case VerificationState.invalidOrder:
      case VerificationState.deviceError:
        return AppColors.error;

      case VerificationState.expiredOrder:
        return AppColors.warning;

      default:
        return AppColors.teal;
    }
  }

  String get stateLabel {
    switch (currentState) {
      case VerificationState.waitingForScan:
        return 'Waiting for Scan';
      case VerificationState.scanningPatientCard:
        return 'Scanning Patient Card';
      case VerificationState.patientIdentified:
        return 'Patient Identified';
      case VerificationState.scanningMedicationCard:
        return 'Scanning Medication Card';
      case VerificationState.medicationIdentified:
        return 'Medication Identified';
      case VerificationState.checkingMedicationOrder:
        return 'Checking Medication Order';
      case VerificationState.verified:
        return 'Verified';
      case VerificationState.mismatch:
        return 'Mismatch';
      case VerificationState.invalidOrder:
        return 'Invalid Order';
      case VerificationState.expiredOrder:
        return 'Expired Order';
      case VerificationState.deviceError:
        return 'Device Error';
    }
  }

  IconData get stateIcon {
    switch (currentState) {
      case VerificationState.waitingForScan:
        return Icons.contactless_outlined;

      case VerificationState.scanningPatientCard:
      case VerificationState.scanningMedicationCard:
      case VerificationState.checkingMedicationOrder:
        return Icons.sync;

      case VerificationState.patientIdentified:
      case VerificationState.medicationIdentified:
      case VerificationState.verified:
        return Icons.check_circle_outline;

      case VerificationState.mismatch:
        return Icons.compare_arrows;

      case VerificationState.invalidOrder:
        return Icons.assignment_late_outlined;

      case VerificationState.expiredOrder:
        return Icons.event_busy_outlined;

      case VerificationState.deviceError:
        return Icons.error_outline;
    }
  }

  bool get patientIsIdentified =>
      currentState.index >= VerificationState.patientIdentified.index &&
      currentState != VerificationState.deviceError;

  bool get medicationIsIdentified =>
      currentState.index >= VerificationState.medicationIdentified.index &&
      currentState != VerificationState.deviceError;

  bool get isFinalState {
    return [
      VerificationState.verified,
      VerificationState.mismatch,
      VerificationState.invalidOrder,
      VerificationState.expiredOrder,
      VerificationState.deviceError,
    ].contains(currentState);
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _canvas(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.contentPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildMainStatus(),
            const SizedBox(height: 20),
            _buildProgress(),
            const SizedBox(height: 20),
            _buildIdentityCards(),
            const SizedBox(height: 20),
            _buildOrderCard(),
            const SizedBox(height: 20),
            _buildSimulationPanel(),
            const SizedBox(height: 20),
            _buildResultCard(),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;

        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Clinical Verification',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: _primaryText(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Verify patient identity, medication and medical order.',
              style: TextStyle(fontSize: 13, color: _secondaryText(context)),
            ),
          ],
        );

        final resetButton = OutlinedButton.icon(
          onPressed: isProcessing ? null : _resetVerification,
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Reset'),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, const SizedBox(height: 14), resetButton],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: title),
            resetButton,
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Main Status
  // ---------------------------------------------------------------------------

  Widget _buildMainStatus() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border(context)),
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: stateColor.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isProcessing
                  ? SizedBox(
                      width: 34,
                      height: 34,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: stateColor,
                      ),
                    )
                  : Icon(stateIcon, size: 38, color: stateColor),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            stateLabel,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: stateColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            resultMessage,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: _secondaryText(context)),
          ),
          const SizedBox(height: 20),
          _buildMainAction(),
        ],
      ),
    );
  }

  Widget _buildMainAction() {
    if (isProcessing) {
      return const SizedBox.shrink();
    }

    switch (currentState) {
      case VerificationState.waitingForScan:
        return _primaryButton(
          'Scan Patient Card',
          Icons.contactless,
          _scanPatient,
        );

      case VerificationState.patientIdentified:
        return _primaryButton(
          'Scan Medication Card',
          Icons.medication_outlined,
          _scanMedication,
        );

      case VerificationState.medicationIdentified:
        return _primaryButton(
          'Check Medication Order',
          Icons.fact_check_outlined,
          _checkOrder,
        );

      case VerificationState.verified:
      case VerificationState.mismatch:
      case VerificationState.invalidOrder:
      case VerificationState.expiredOrder:
      case VerificationState.deviceError:
        return _primaryButton(
          'Start New Verification',
          Icons.refresh,
          _resetVerification,
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _primaryButton(String label, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: isProcessing ? null : onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.teal.withValues(alpha: 0.5),
        disabledForegroundColor: Colors.white70,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Progress
  // ---------------------------------------------------------------------------

  Widget _buildProgress() {
    final steps = [
      ('Patient', Icons.person_outline),
      ('Medication', Icons.medication_outlined),
      ('Order', Icons.assignment_outlined),
      ('Result', Icons.verified_outlined),
    ];

    int activeStep;

    switch (currentState) {
      case VerificationState.waitingForScan:
      case VerificationState.scanningPatientCard:
        activeStep = 0;
        break;

      case VerificationState.patientIdentified:
      case VerificationState.scanningMedicationCard:
        activeStep = 1;
        break;

      case VerificationState.medicationIdentified:
      case VerificationState.checkingMedicationOrder:
        activeStep = 2;
        break;

      default:
        activeStep = 3;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border(context)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 450;

          return Row(
            children: List.generate(steps.length, (index) {
              final completed = index < activeStep;
              final active = index == activeStep;

              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: completed || active
                            ? _tealTint(context)
                            : _subtle(context),
                      ),
                      child: Icon(
                        completed ? Icons.check : steps[index].$2,
                        size: 19,
                        color: completed || active
                            ? AppColors.teal
                            : _secondaryText(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      steps[index].$1,
                      style: TextStyle(
                        fontSize: compact ? 10 : 12,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active || completed
                            ? _primaryText(context)
                            : _secondaryText(context),
                      ),
                    ),
                  ],
                ),
              );
            }),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Identity Cards
  // ---------------------------------------------------------------------------

  Widget _buildIdentityCards() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 650;

        final patientCard = _identityCard(
          title: 'Patient Identity',
          icon: Icons.person_outline,
          name: patientIsIdentified ? patientName : 'Not identified',
          subtitle: patientIsIdentified ? patientId : 'Waiting for RFID scan',
          tag: patientIsIdentified ? patientRfid : 'No card detected',
          isIdentified: patientIsIdentified,
        );

        final medicationCard = _identityCard(
          title: 'Medication Identity',
          icon: Icons.medication_outlined,
          name: medicationIsIdentified ? medicationName : 'Not identified',
          subtitle: medicationIsIdentified
              ? medicationDosage
              : 'Waiting for RFID scan',
          tag: medicationIsIdentified ? medicationRfid : 'No card detected',
          isIdentified: medicationIsIdentified,
        );

        if (compact) {
          return Column(
            children: [patientCard, const SizedBox(height: 14), medicationCard],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: patientCard),
            const SizedBox(width: 14),
            Expanded(child: medicationCard),
          ],
        );
      },
    );
  }

  Widget _identityCard({
    required String title,
    required IconData icon,
    required String name,
    required String subtitle,
    required String tag,
    required bool isIdentified,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.teal, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _primaryText(context),
                  ),
                ),
              ),
              Icon(
                isIdentified
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                size: 18,
                color: isIdentified
                    ? AppColors.success
                    : _secondaryText(context),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _primaryText(context),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: _secondaryText(context)),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: _canvas(context),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.nfc, size: 16, color: _secondaryText(context)),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    tag,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: _secondaryText(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Medication Order
  // ---------------------------------------------------------------------------

  Widget _buildOrderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.assignment_outlined,
                color: AppColors.teal,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                'Medication Order',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _primaryText(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _detailRow('Order ID', orderId),
          _detailRow('Prescribed By', prescribedBy),
          _detailRow(
            'Order Status',
            medicationIsIdentified ? 'Ready for validation' : 'Not checked',
          ),
          _detailRow(
            'Verification',
            currentState == VerificationState.verified
                ? 'Matched'
                : isFinalState
                ? 'Failed'
                : 'Not verified',
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: _secondaryText(context)),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _primaryText(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Simulation Controls
  // ---------------------------------------------------------------------------

  Widget _buildSimulationPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _tealTint(context).withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.science_outlined,
                color: AppColors.teal,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Simulation Controls',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _primaryText(context),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'DEMO',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Select a simulated verification outcome. '
            'This control will be replaced by real RFID and device responses.',
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: _secondaryText(context),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: selectedResult,
            decoration: InputDecoration(
              labelText: 'Expected Test Result',
              filled: true,
              fillColor: _surface(context),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: BorderSide(color: _border(context)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: BorderSide(color: _border(context)),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: BorderSide(color: _border(context)),
              ),
            ),
            items: const [
              DropdownMenuItem(value: 'Verified', child: Text('Verified')),
              DropdownMenuItem(value: 'Mismatch', child: Text('Mismatch')),
              DropdownMenuItem(
                value: 'Invalid Order',
                child: Text('Invalid Order'),
              ),
              DropdownMenuItem(
                value: 'Expired Order',
                child: Text('Expired Order'),
              ),
              DropdownMenuItem(
                value: 'Device Error',
                child: Text('Device Error'),
              ),
            ],
            onChanged: isProcessing
                ? null
                : (value) {
                    if (value != null) {
                      setState(() {
                        selectedResult = value;
                      });
                    }
                  },
          ),
          if (isProcessing) ...[
            const SizedBox(height: 10),
            Text(
              'Test result selection is locked while verification is running.',
              style: TextStyle(fontSize: 11, color: _secondaryText(context)),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Verification Result
  // ---------------------------------------------------------------------------

  Widget _buildResultCard() {
    if (!isFinalState) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: stateColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: stateColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(stateIcon, color: stateColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Verification Result',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: stateColor,
                  ),
                ),
              ),
              StatusBadge(label: stateLabel, type: _badgeType()),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            resultMessage,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: _primaryText(context),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            resultAction,
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: _secondaryText(context),
            ),
          ),
          if (currentState == VerificationState.verified) ...[
            const SizedBox(height: 16),
            Divider(color: _border(context)),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Verification confirms that the patient, medication '
                    'and medical order match. It does NOT record or confirm '
                    'that the medication was administered.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: _primaryText(context),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  StatusType _badgeType() {
    switch (currentState) {
      case VerificationState.verified:
        return StatusType.success;

      case VerificationState.expiredOrder:
        return StatusType.warning;

      case VerificationState.mismatch:
      case VerificationState.invalidOrder:
      case VerificationState.deviceError:
        return StatusType.error;

      default:
        return StatusType.neutral;
    }
  }

  // ---------------------------------------------------------------------------
  // Verification Process
  // ---------------------------------------------------------------------------

  Future<void> _scanPatient() async {
    if (isProcessing || currentState != VerificationState.waitingForScan) {
      return;
    }

    setState(() {
      currentState = VerificationState.scanningPatientCard;
      isProcessing = true;
      resultMessage = 'Reading patient RFID card...';
      resultAction = 'Please wait while the card is being processed.';
    });

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      currentState = VerificationState.patientIdentified;
      isProcessing = false;
      resultMessage = 'Patient identity successfully identified.';
      resultAction = 'Proceed to scan the medication RFID card.';
    });
  }

  Future<void> _scanMedication() async {
    if (isProcessing || currentState != VerificationState.patientIdentified) {
      return;
    }

    setState(() {
      currentState = VerificationState.scanningMedicationCard;
      isProcessing = true;
      resultMessage = 'Reading medication RFID card...';
      resultAction = 'Please wait while the medication card is processed.';
    });

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      currentState = VerificationState.medicationIdentified;
      isProcessing = false;
      resultMessage = 'Medication successfully identified.';
      resultAction = 'Proceed to validate the medical order.';
    });
  }

  Future<void> _checkOrder() async {
    if (isProcessing ||
        currentState != VerificationState.medicationIdentified) {
      return;
    }

    setState(() {
      currentState = VerificationState.checkingMedicationOrder;
      isProcessing = true;
      resultMessage = 'Checking medication order compatibility...';
      resultAction = 'Please wait while the order is being validated.';
    });

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      isProcessing = false;

      switch (selectedResult) {
        case 'Verified':
          currentState = VerificationState.verified;
          resultMessage =
              'Patient, medication and medical order successfully matched.';
          resultAction = 'The verification process completed successfully.';
          break;

        case 'Mismatch':
          currentState = VerificationState.mismatch;
          resultMessage =
              'The scanned medication does not match the expected medication.';
          resultAction =
              'Stop the verification process and review the patient order.';
          break;

        case 'Invalid Order':
          currentState = VerificationState.invalidOrder;
          resultMessage =
              'No valid active medication order was found for this patient.';
          resultAction =
              'Review the medical order with the prescribing clinician.';
          break;

        case 'Expired Order':
          currentState = VerificationState.expiredOrder;
          resultMessage = 'The medication order has passed its expiry date.';
          resultAction = 'Request a valid medication order before proceeding.';
          break;

        case 'Device Error':
          currentState = VerificationState.deviceError;
          resultMessage =
              'The RFID reader or device connection encountered an error.';
          resultAction =
              'Check the device connection and RFID reader, then retry.';
          break;
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Reset
  // ---------------------------------------------------------------------------

  void _resetVerification() {
    if (isProcessing) return;

    setState(() {
      currentState = VerificationState.waitingForScan;

      selectedResult = 'Verified';

      isProcessing = false;

      resultMessage = 'Ready to begin patient verification.';
      resultAction = 'Scan the patient RFID card to begin.';
    });
  }
}
