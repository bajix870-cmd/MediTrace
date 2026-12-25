import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../authentication/data/mock_auth_service.dart';
import '../../../medication_tracking/data/tracking_store.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'All';

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _canvas => _isDark ? AppColors.darkCanvas : AppColors.canvas;
  Color get _surface => _isDark ? AppColors.darkSurface : AppColors.surface;
  Color get _border => _isDark ? AppColors.darkBorder : AppColors.border;
  Color get _textPrimary =>
      _isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get _textSecondary =>
      _isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

  Color get _brandColor => _isDark ? AppColors.teal : AppColors.navy;

  /// History is now derived from the live medication-tracking audit
  /// trail, so every prescription, pharmacy confirmation and dose
  /// action taken in Medication Tracking appears here immediately.
  List<_HistoryRecord> get _records => _recordsFromTracking();

  List<_HistoryRecord> _recordsFromTracking() {
    final store = TrackingStore.instance;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    String fmtDate(DateTime d) => '${months[d.month - 1]} ${d.day}, ${d.year}';
    String fmtTime(DateTime d) {
      final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
      final minute = d.minute.toString().padLeft(2, '0');
      final suffix = d.hour < 12 ? 'AM' : 'PM';
      return '$hour:$minute $suffix';
    }

    String resultFor(TreatmentAction action) => switch (action) {
      TreatmentAction.prescribed => 'Prescribed',
      TreatmentAction.pharmacyConfirmed => 'Pharmacy Confirmed',
      TreatmentAction.doseAdministered => 'Dose Given',
      TreatmentAction.doseRefused || TreatmentAction.doseMissed => 'Follow-up',
      TreatmentAction.clarificationRequested => 'Clarification',
      TreatmentAction.resumed => 'Resumed',
      TreatmentAction.cancelled => 'Cancelled',
    };

    final records = <_HistoryRecord>[];
    for (final step in store.steps) {
      final order = store.orderById(step.orderId);
      final patient = store.patientById(order?.patientId);
      final medication = store.medicationById(order?.medicationId);
      final medLabel = order == null
          ? step.orderId
          : '${medication?.name ?? order.medicationId} ${order.doseAmount}';

      final details = switch (step.action) {
        TreatmentAction.prescribed =>
          'Doctor prescribed $medLabel — ${order?.frequencyLabel ?? ''} · ${order?.route ?? ''}.',
        TreatmentAction.pharmacyConfirmed =>
          'Pharmacy confirmed availability and reserved ${order?.quantityTotal ?? 0} doses.',
        TreatmentAction.doseAdministered => 'Nurse confirmed the dose was administered. The wristband stays green until the next scheduled dose.',
        TreatmentAction.doseRefused =>
          'The patient refused this dose.${step.reason != null ? ' Reason: ${step.reason}' : ''} Doctor follow-up is required.',
        TreatmentAction.doseMissed =>
          'This dose was missed.${step.reason != null ? ' Reason: ${step.reason}' : ''} Doctor follow-up is required.',
        TreatmentAction.clarificationRequested =>
          'Doctor requested clarification. The treatment is on hold.${step.reason != null ? ' Note: ${step.reason}' : ''}',
        TreatmentAction.resumed => 'Doctor resumed the treatment.',
        TreatmentAction.cancelled => 'Doctor cancelled the treatment.',
      };

      records.add(
        _HistoryRecord(
          id: step.orderId,
          patientName: patient?.fullName ?? order?.patientId ?? step.orderId,
          patientId: patient?.mrn ?? order?.patientId ?? '',
          medication: medLabel,
          result: resultFor(step.action),
          date: fmtDate(step.createdAt),
          time: fmtTime(step.createdAt),
          operator:
              MockAuthService.instance.userById(step.actorId)?.fullName ??
              '${step.actorRoleName} (${step.actorId})',
          details: details,
        ),
      );
    }
    return records;
  }

  @override
  void initState() {
    super.initState();
    TrackingStore.instance.addListener(_onTrackingChanged);
  }

  void _onTrackingChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    TrackingStore.instance.removeListener(_onTrackingChanged);
    _searchController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // DATA
  // --------------------------------------------------

  List<_HistoryRecord> get _filteredRecords {
    final query = _searchController.text.trim().toLowerCase();

    return _records.where((record) {
      final matchesSearch =
          query.isEmpty ||
          record.id.toLowerCase().contains(query) ||
          record.patientName.toLowerCase().contains(query) ||
          record.patientId.toLowerCase().contains(query) ||
          record.medication.toLowerCase().contains(query) ||
          record.operator.toLowerCase().contains(query) ||
          record.details.toLowerCase().contains(query) ||
          record.result.toLowerCase().contains(query) ||
          record.date.toLowerCase().contains(query);

      final matchesFilter = switch (_selectedFilter) {
        'All' => true,
        _ => record.result == _selectedFilter,
      };

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get _doseGivenCount =>
      _records.where((r) => r.result == 'Dose Given').length;

  int get _followUpCount =>
      _records.where((r) => r.result == 'Follow-up').length;

  double get _successRate =>
      _records.isEmpty ? 0 : (_doseGivenCount / _records.length) * 100;

  bool get _hasActiveFilters =>
      _selectedFilter != 'All' || _searchController.text.trim().isNotEmpty;

  void _resetFilters() {
    setState(() {
      _selectedFilter = 'All';
      _searchController.clear();
    });
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = constraints.maxWidth < 600 ? 16.0 : 24.0;

        return SingleChildScrollView(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPageHeader(),
              const SizedBox(height: 20),
              _buildClinicalNotice(),
              const SizedBox(height: 24),
              _buildStatistics(),
              const SizedBox(height: 28),
              _buildHistorySection(),
            ],
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildPageHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;

        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Medication History'.tr,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Every prescription, confirmation and dose from medication tracking.'
                  .tr,
              style: TextStyle(fontSize: 13, color: _textSecondary),
            ),
          ],
        );

        final exportButton = OutlinedButton.icon(
          onPressed: _showExportMessage,
          icon: const Icon(Icons.download_outlined, size: 18),
          label: Text('Export'.tr),
          style: OutlinedButton.styleFrom(
            foregroundColor: _brandColor,
            side: BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, const SizedBox(height: 14), exportButton],
          );
        }

        return Row(
          children: [
            Expanded(child: title),
            exportButton,
          ],
        );
      },
    );
  }

  // --------------------------------------------------
  // CLINICAL NOTICE
  // --------------------------------------------------

  Widget _buildClinicalNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.teal.withValues(alpha: _isDark ? 0.10 : 0.07),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.teal, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'A Verified result confirms that the patient, medication and medical order matched. It does not indicate that the medication was administered.'
                  .tr,
              style: TextStyle(fontSize: 12, height: 1.5, color: _textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // STATISTICS
  // --------------------------------------------------

  Widget _buildStatistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 900
            ? 4
            : width >= 520
            ? 2
            : 1;

        final spacing = 12.0;
        final cardWidth = (width - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: cardWidth,
              child: _buildStatCard(
                title: 'Total Records',
                value: '${_records.length}',
                subtitle: 'All medication tracking events',
                icon: Icons.history_rounded,
                color: _brandColor,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildStatCard(
                title: 'Doses Given',
                value: '$_doseGivenCount',
                subtitle: 'Administered by nurses',
                icon: Icons.verified_outlined,
                color: AppColors.success,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildStatCard(
                title: 'Follow-up Needed',
                value: '$_followUpCount',
                subtitle: 'Refused or missed doses',
                icon: Icons.warning_amber_rounded,
                color: AppColors.error,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildStatCard(
                title: 'Success Rate',
                value: '${_successRate.toStringAsFixed(1)}%',
                subtitle: 'Doses given of all events',
                icon: Icons.analytics_outlined,
                color: AppColors.teal,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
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
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.tr,
                  style: TextStyle(fontSize: 12, color: _textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, color: _textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // HISTORY SECTION
  // --------------------------------------------------

  Widget _buildHistorySection() {
    final records = _filteredRecords;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Verification Records'.tr,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Audit log of previous verification attempts.'.tr,
                      style: TextStyle(fontSize: 12, color: _textSecondary),
                    ),
                  ],
                ),
              ),
              _buildRecordCount(records.length),
            ],
          ),
          const SizedBox(height: 20),
          _buildFilters(),
          const SizedBox(height: 16),
          _buildSearchField(),
          const SizedBox(height: 18),
          if (records.isEmpty)
            _buildEmptyResults()
          else
            _buildRecordsList(records),
        ],
      ),
    );
  }

  Widget _buildRecordCount(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.teal.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$count ${'records'.tr}',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.teal,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // FILTERS
  // --------------------------------------------------

  Widget _buildFilters() {
    final filters = [
      'All',
      'Prescribed',
      'Pharmacy Confirmed',
      'Dose Given',
      'Follow-up',
      'Clarification',
      'Resumed',
      'Cancelled',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final selected = _selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: selected ? _brandColor : _canvas,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: selected ? _brandColor : _border),
                ),
                child: Text(
                  filter.tr,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : _textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // --------------------------------------------------
  // SEARCH
  // --------------------------------------------------

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      style: TextStyle(color: _textPrimary, fontSize: 13),
      decoration: InputDecoration(
        hintText: 'Search by patient, medication, operator or record ID...'.tr,
        hintStyle: TextStyle(color: _textSecondary, fontSize: 12),
        prefixIcon: Icon(Icons.search, size: 20, color: _textSecondary),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search'.tr,
                onPressed: () {
                  setState(() {
                    _searchController.clear();
                  });
                },
                icon: Icon(Icons.close, size: 18, color: _textSecondary),
              )
            : null,
        filled: true,
        fillColor: _canvas,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.teal, width: 1.5),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // RECORDS LIST
  // --------------------------------------------------

  Widget _buildRecordsList(List<_HistoryRecord> records) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 720) {
          return Column(children: records.map(_buildRecordCard).toList());
        }

        return _buildRecordsTable(records, constraints.maxWidth);
      },
    );
  }

  Widget _buildRecordsTable(
    List<_HistoryRecord> records,
    double availableWidth,
  ) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: availableWidth),
            child: DataTable(
              headingRowColor: WidgetStatePropertyAll(
                _isDark ? AppColors.darkCanvas : AppColors.canvas,
              ),
              headingRowHeight: 48,
              dataRowMinHeight: 66,
              dataRowMaxHeight: 78,
              horizontalMargin: 16,
              columnSpacing: 24,
              dividerThickness: 0.6,
              columns: [
                DataColumn(label: _tableHeading('Record ID')),
                DataColumn(label: _tableHeading('Patient')),
                DataColumn(label: _tableHeading('Medication')),
                DataColumn(label: _tableHeading('Date & Time')),
                DataColumn(label: _tableHeading('Operator')),
                DataColumn(label: _tableHeading('Result')),
                DataColumn(label: _tableHeading('Action')),
              ],
              rows: records.map((record) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        record.id,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _brandColor,
                        ),
                      ),
                      onTap: () => _showRecordDetails(record),
                    ),
                    DataCell(
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.patientName,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _textPrimary,
                            ),
                          ),
                          Text(
                            record.patientId,
                            style: TextStyle(
                              fontSize: 10,
                              color: _textSecondary,
                            ),
                          ),
                        ],
                      ),
                      onTap: () => _showRecordDetails(record),
                    ),
                    DataCell(
                      Text(
                        record.medication,
                        style: TextStyle(fontSize: 13, color: _textPrimary),
                      ),
                    ),
                    DataCell(
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.date,
                            style: TextStyle(fontSize: 11, color: _textPrimary),
                          ),
                          Text(
                            record.time,
                            style: TextStyle(
                              fontSize: 10,
                              color: _textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Text(
                        record.operator,
                        style: TextStyle(fontSize: 11, color: _textSecondary),
                      ),
                    ),
                    DataCell(_buildResultBadge(record.result)),
                    DataCell(
                      IconButton(
                        tooltip: 'View details'.tr,
                        onPressed: () => _showRecordDetails(record),
                        icon: Icon(
                          Icons.visibility_outlined,
                          size: 19,
                          color: _brandColor,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tableHeading(String text) {
    return Text(
      text.tr,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: _textSecondary,
      ),
    );
  }

  // --------------------------------------------------
  // RESPONSIVE RECORD CARD
  // --------------------------------------------------

  Widget _buildRecordCard(_HistoryRecord record) {
    final color = _resultColor(record.result);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _isDark ? _canvas : _surface,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(_resultIcon(record.result), color: color, size: 19),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.id,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _brandColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${record.date} • ${record.time}',
                      style: TextStyle(fontSize: 10, color: _textSecondary),
                    ),
                  ],
                ),
              ),
              _buildResultBadge(record.result),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: _border),
          const SizedBox(height: 13),
          _buildMobileRecordInfo(
            Icons.person_outline,
            record.patientName,
            record.patientId,
          ),
          const SizedBox(height: 10),
          _buildMobileRecordInfo(
            Icons.medication_outlined,
            record.medication,
            'Medication',
          ),
          const SizedBox(height: 10),
          _buildMobileRecordInfo(
            Icons.badge_outlined,
            record.operator,
            'Operator',
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _showRecordDetails(record),
              icon: const Icon(Icons.visibility_outlined, size: 16),
              label: Text('View Details'.tr),
              style: TextButton.styleFrom(foregroundColor: _brandColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileRecordInfo(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Icon(icon, size: 17, color: _textSecondary),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.tr,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
              Text(
                subtitle.tr,
                style: TextStyle(fontSize: 10, color: _textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // RESULT BADGE
  // --------------------------------------------------

  Widget _buildResultBadge(String result) {
    final color = _resultColor(result);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_resultIcon(result), size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            result.tr,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // EMPTY STATE
  // --------------------------------------------------

  Widget _buildEmptyResults() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 45),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: _canvas, shape: BoxShape.circle),
              child: Icon(
                Icons.search_off_rounded,
                size: 30,
                color: _textSecondary.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'No records found'.tr,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'No medication tracking records match your search or filter.'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: _textSecondary),
            ),
            if (_hasActiveFilters) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _resetFilters,
                icon: const Icon(Icons.refresh, size: 17),
                label: Text('Reset Filters'.tr),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _brandColor,
                  side: BorderSide(color: _border),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // RECORD DETAILS
  // --------------------------------------------------

  void _showRecordDetails(_HistoryRecord record) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: _surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.large),
            side: BorderSide(color: _border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Verification Details'.tr,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: _textPrimary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Complete verification audit record'.tr,
                              style: TextStyle(
                                fontSize: 11,
                                color: _textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: Icon(Icons.close, color: _textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: _canvas,
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(color: _border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: _resultColor(record.result)
                                .withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            _resultIcon(record.result),
                            color: _resultColor(record.result),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                record.id,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _textPrimary,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${record.date} • ${record.time}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _buildResultBadge(record.result),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildDetailSectionTitle('Patient Information'),
                  _detailRow('Patient Name', record.patientName),
                  _detailRow('Patient ID', record.patientId),
                  const SizedBox(height: 12),
                  _buildDetailSectionTitle('Medication Information'),
                  _detailRow('Medication', record.medication),
                  const SizedBox(height: 12),
                  _buildDetailSectionTitle('Verification Information'),
                  _detailRow('Record ID', record.id),
                  _detailRow('Date', record.date),
                  _detailRow('Time', record.time),
                  _detailRow('Operator', record.operator),
                  const SizedBox(height: 12),
                  _buildDetailSectionTitle('Verification Result'),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _resultColor(record.result)
                          .withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(
                        color: _resultColor(record.result)
                            .withValues(alpha: 0.20),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildResultBadge(record.result),
                        const SizedBox(height: 10),
                        Text(
                          record.details,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: _textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (record.result == 'Dose Given') ...[
                    const SizedBox(height: 12),
                    Text(
                      'Note: The wristband light stays green after an administered dose until the next scheduled dose.'
                          .tr,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.5,
                        color: _textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: Text('Close'.tr),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Text(
        title.tr,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: _brandColor,
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label.tr,
              style: TextStyle(fontSize: 11, color: _textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value.tr,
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

  // --------------------------------------------------
  // RESULT COLORS & ICONS
  // --------------------------------------------------

  Color _resultColor(String result) {
    switch (result) {
      case 'Dose Given':
      case 'Resumed':
        return AppColors.success;

      case 'Pharmacy Confirmed':
        return AppColors.teal;

      case 'Prescribed':
        return _brandColor;

      case 'Follow-up':
        return AppColors.error;

      case 'Clarification':
        return AppColors.warning;

      default:
        return _textSecondary;
    }
  }

  IconData _resultIcon(String result) {
    switch (result) {
      case 'Dose Given':
        return Icons.verified_outlined;

      case 'Pharmacy Confirmed':
        return Icons.local_pharmacy_outlined;

      case 'Prescribed':
        return Icons.assignment_outlined;

      case 'Follow-up':
        return Icons.warning_amber_outlined;

      case 'Clarification':
        return Icons.question_answer_outlined;

      case 'Resumed':
        return Icons.replay_outlined;

      case 'Cancelled':
        return Icons.cancel_outlined;

      default:
        return Icons.info_outline;
    }
  }

  // --------------------------------------------------
  // EXPORT
  // --------------------------------------------------

  void _showExportMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Export functionality will be connected in a future update.'.tr,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// --------------------------------------------------
// HISTORY MODEL
// --------------------------------------------------

class _HistoryRecord {
  final String id;
  final String patientName;
  final String patientId;
  final String medication;
  final String result;
  final String date;
  final String time;
  final String operator;
  final String details;

  const _HistoryRecord({
    required this.id,
    required this.patientName,
    required this.patientId,
    required this.medication,
    required this.result,
    required this.date,
    required this.time,
    required this.operator,
    required this.details,
  });
}
