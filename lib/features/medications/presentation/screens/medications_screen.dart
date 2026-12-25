import 'package:flutter/material.dart';

import '../../../../core/auth/auth_guard.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/status_badge.dart';

class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({super.key});

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedFilter = 'All';

  final List<_Medication> medications = [
    _Medication(
      name: 'Paracetamol',
      genericName: 'Acetaminophen',
      category: 'Analgesic',
      dosage: '500 mg',
      form: 'Tablet',
      stock: 450,
      minimumStock: 100,
      manufacturer: 'Pfizer',
      expiryDate: DateTime(2027, 8, 15),
    ),
    _Medication(
      name: 'Amoxicillin',
      genericName: 'Amoxicillin',
      category: 'Antibiotic',
      dosage: '500 mg',
      form: 'Capsule',
      stock: 75,
      minimumStock: 100,
      manufacturer: 'GSK',
      expiryDate: DateTime(2027, 5, 20),
    ),
    _Medication(
      name: 'Ibuprofen',
      genericName: 'Ibuprofen',
      category: 'Anti-inflammatory',
      dosage: '400 mg',
      form: 'Tablet',
      stock: 0,
      minimumStock: 50,
      manufacturer: 'Abbott',
      expiryDate: DateTime(2027, 11, 10),
    ),
    _Medication(
      name: 'Omeprazole',
      genericName: 'Omeprazole',
      category: 'Gastrointestinal',
      dosage: '20 mg',
      form: 'Capsule',
      stock: 230,
      minimumStock: 80,
      manufacturer: 'AstraZeneca',
      expiryDate: DateTime(2028, 2, 12),
    ),
    _Medication(
      name: 'Metformin',
      genericName: 'Metformin',
      category: 'Antidiabetic',
      dosage: '850 mg',
      form: 'Tablet',
      stock: 180,
      minimumStock: 100,
      manufacturer: 'Merck',
      expiryDate: DateTime(2027, 9, 25),
    ),
    _Medication(
      name: 'Cetirizine',
      genericName: 'Cetirizine',
      category: 'Antihistamine',
      dosage: '10 mg',
      form: 'Tablet',
      stock: 35,
      minimumStock: 50,
      manufacturer: 'UCB',
      expiryDate: DateTime(2027, 4, 18),
    ),
  ];

  // --------------------------------------------------
  // THEME
  // --------------------------------------------------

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

  // --------------------------------------------------
  // FILTERING
  // --------------------------------------------------

  List<_Medication> get filteredMedications {
    final query = searchController.text.trim().toLowerCase();

    return medications.where((medication) {
      final searchableText = [
        medication.name,
        medication.genericName,
        medication.category,
        medication.dosage,
        medication.form,
        medication.manufacturer,
      ].join(' ').toLowerCase();

      final matchesSearch = query.isEmpty || searchableText.contains(query);

      final matchesFilter = switch (selectedFilter) {
        'Available' => medication.stock > medication.minimumStock,
        'Low Stock' =>
          medication.stock > 0 && medication.stock <= medication.minimumStock,
        'Out of Stock' => medication.stock == 0,
        _ => true,
      };

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get totalMedications => medications.length;

  int get availableCount =>
      medications.where((m) => m.stock > m.minimumStock).length;

  int get lowStockCount =>
      medications.where((m) => m.stock > 0 && m.stock <= m.minimumStock).length;

  int get outOfStockCount => medications.where((m) => m.stock == 0).length;

  bool get hasActiveFilters =>
      searchController.text.trim().isNotEmpty || selectedFilter != 'All';

  void _resetFilters() {
    setState(() {
      searchController.clear();
      selectedFilter = 'All';
    });
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _canvas(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.contentPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 24),
            _buildStatistics(context),
            const SizedBox(height: 24),
            _buildToolbar(context),
            const SizedBox(height: 18),
            _buildMedicationTable(context),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;

        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Medications'.tr,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: _primaryText(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Manage medication inventory and availability.'.tr,
              style: TextStyle(fontSize: 13, color: _secondaryText(context)),
            ),
          ],
        );

        final button = ElevatedButton.icon(
          onPressed: AuthGuard.can(Permission.manageMedications)
              ? () => _showMedicationDialog()
              : null,
          icon: const Icon(Icons.add, size: 18),
          label: Text('Add Medication'.tr),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.teal,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, const SizedBox(height: 16), button],
          );
        }

        return Row(
          children: [
            Expanded(child: title),
            button,
          ],
        );
      },
    );
  }

  // --------------------------------------------------
  // STATISTICS
  // --------------------------------------------------

  Widget _buildStatistics(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final columns = width >= 1000
            ? 4
            : width >= 550
            ? 2
            : 1;

        final cards = [
          _StatData(
            title: 'Total Medications',
            subtitle: 'Registered medications',
            value: totalMedications.toString(),
            icon: Icons.medication_outlined,
            color: AppColors.navy,
          ),
          _StatData(
            title: 'Available',
            subtitle: 'Sufficient stock',
            value: availableCount.toString(),
            icon: Icons.check_circle_outline,
            color: AppColors.success,
          ),
          _StatData(
            title: 'Low Stock',
            subtitle: 'Requires restocking',
            value: lowStockCount.toString(),
            icon: Icons.warning_amber_rounded,
            color: AppColors.warning,
          ),
          _StatData(
            title: 'Out of Stock',
            subtitle: 'Currently unavailable',
            value: outOfStockCount.toString(),
            icon: Icons.remove_circle_outline,
            color: AppColors.error,
          ),
        ];

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: 112,
          ),
          itemBuilder: (context, index) {
            return _buildStatCard(context, cards[index]);
          },
        );
      },
    );
  }

  Widget _buildStatCard(BuildContext context, _StatData data) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(data.icon, color: data.color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.value,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: _primaryText(context),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  data.title.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _primaryText(context),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  data.subtitle.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: _secondaryText(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // TOOLBAR
  // --------------------------------------------------

  Widget _buildToolbar(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 650;

        final search = TextField(
          controller: searchController,
          onChanged: (_) => setState(() {}),
          style: TextStyle(color: _primaryText(context), fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Search name, category, manufacturer...'.tr,
            hintStyle: TextStyle(color: _secondaryText(context)),
            prefixIcon: Icon(Icons.search, color: _secondaryText(context)),
            suffixIcon: searchController.text.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      setState(() => searchController.clear());
                    },
                    icon: Icon(
                      Icons.close,
                      size: 18,
                      color: _secondaryText(context),
                    ),
                    tooltip: 'Clear search'.tr,
                  )
                : null,
            filled: true,
            fillColor: _surface(context),
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
              borderSide: BorderSide(color: _border(context)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
              borderSide: BorderSide(color: _border(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
              borderSide: const BorderSide(color: AppColors.teal, width: 1.5),
            ),
          ),
        );

        final filter = DropdownButtonFormField<String>(
          initialValue: selectedFilter,
          dropdownColor: _surface(context),
          style: TextStyle(color: _primaryText(context), fontSize: 13),
          decoration: InputDecoration(
            labelText: 'Stock Status'.tr,
            labelStyle: TextStyle(color: _secondaryText(context)),
            filled: true,
            fillColor: _surface(context),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
              borderSide: BorderSide(color: _border(context)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
              borderSide: BorderSide(color: _border(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
              borderSide: const BorderSide(color: AppColors.teal, width: 1.5),
            ),
          ),
          items: [
            DropdownMenuItem(value: 'All', child: Text('All Medications'.tr)),
            DropdownMenuItem(value: 'Available', child: Text('Available'.tr)),
            DropdownMenuItem(value: 'Low Stock', child: Text('Low Stock'.tr)),
            DropdownMenuItem(
              value: 'Out of Stock',
              child: Text('Out of Stock'.tr),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedFilter = value);
            }
          },
        );

        final resetButton = OutlinedButton.icon(
          onPressed: hasActiveFilters ? _resetFilters : null,
          icon: const Icon(Icons.restart_alt, size: 17),
          label: Text('Reset'.tr),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.teal,
            side: BorderSide(color: _border(context)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              search,
              const SizedBox(height: 12),
              filter,
              const SizedBox(height: 10),
              Align(alignment: Alignment.centerRight, child: resetButton),
            ],
          );
        }

        return Row(
          children: [
            Expanded(flex: 3, child: search),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: filter),
            const SizedBox(width: 10),
            resetButton,
          ],
        );
      },
    );
  }

  // --------------------------------------------------
  // MEDICATION TABLE
  // --------------------------------------------------

  Widget _buildMedicationTable(BuildContext context) {
    final items = filteredMedications;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Medication Inventory'.tr,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _primaryText(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Monitor medication stock and expiry dates.'.tr,
                        style: TextStyle(
                          fontSize: 11,
                          color: _secondaryText(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.teal.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${items.length} ${'records'.tr}',
                    style: const TextStyle(
                      color: AppColors.teal,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: _border(context)),
          if (items.isEmpty)
            _buildEmptyState(context)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      headingRowHeight: 48,
                      dataRowMinHeight: 66,
                      dataRowMaxHeight: 76,
                      columnSpacing: 26,
                      horizontalMargin: 20,
                      headingTextStyle: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _secondaryText(context),
                      ),
                      dataTextStyle: TextStyle(
                        fontSize: 13,
                        color: _primaryText(context),
                      ),
                      columns: [
                        DataColumn(label: Text('MEDICATION'.tr)),
                        DataColumn(label: Text('CATEGORY'.tr)),
                        DataColumn(label: Text('DOSAGE'.tr)),
                        DataColumn(label: Text('FORM'.tr)),
                        DataColumn(label: Text('MANUFACTURER'.tr)),
                        DataColumn(label: Text('STOCK'.tr)),
                        DataColumn(label: Text('EXPIRY DATE'.tr)),
                        DataColumn(label: Text('STATUS'.tr)),
                        DataColumn(label: Text('ACTIONS'.tr)),
                      ],
                      rows: items.map((medication) {
                        return DataRow(
                          cells: [
                            DataCell(
                              SizedBox(
                                width: 150,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      medication.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: _primaryText(context),
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      medication.genericName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: _secondaryText(context),
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            DataCell(Text(medication.category)),
                            DataCell(Text(medication.dosage)),
                            DataCell(Text(medication.form)),
                            DataCell(Text(medication.manufacturer)),
                            DataCell(
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${medication.stock} ${'units'.tr}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${'Min:'.tr} ${medication.minimumStock}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: _secondaryText(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(Text(_formatDate(medication.expiryDate))),
                            DataCell(_buildStockBadge(medication)),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _actionButton(
                                    context,
                                    Icons.visibility_outlined,
                                    'View',
                                    () => _showDetails(medication),
                                  ),
                                  if (AuthGuard.can(
                                    Permission.manageMedications,
                                  ))
                                    _actionButton(
                                      context,
                                      Icons.edit_outlined,
                                      'Edit',
                                      () => _showMedicationDialog(
                                        medication: medication,
                                      ),
                                    ),
                                  if (AuthGuard.can(
                                    Permission.manageMedications,
                                  ))
                                    _actionButton(
                                      context,
                                      Icons.delete_outline,
                                      'Delete',
                                      () => _confirmDelete(medication),
                                      color: AppColors.error,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          Divider(height: 1, color: _border(context)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${'Showing'.tr} ${items.length} ${'of'.tr} ${medications.length} ${'medications'.tr}',
              style: TextStyle(color: _secondaryText(context), fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // EMPTY STATE
  // --------------------------------------------------

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 42),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.medication_outlined,
              size: 42,
              color: _secondaryText(context),
            ),
            const SizedBox(height: 12),
            Text(
              'No medications found'.tr,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _primaryText(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try changing your search or filter criteria.'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: _secondaryText(context)),
            ),
            if (hasActiveFilters) ...[
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: _resetFilters,
                icon: const Icon(Icons.restart_alt, size: 17),
                label: Text('Reset Filters'.tr),
                style: TextButton.styleFrom(foregroundColor: AppColors.teal),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // STOCK BADGE
  // --------------------------------------------------

  Widget _buildStockBadge(_Medication medication) {
    if (medication.stock == 0) {
      return const StatusBadge(label: 'Out of Stock', type: StatusType.error);
    }

    if (medication.stock <= medication.minimumStock) {
      return const StatusBadge(label: 'Low Stock', type: StatusType.warning);
    }

    return const StatusBadge(label: 'Available', type: StatusType.success);
  }

  // --------------------------------------------------
  // ACTION BUTTON
  // --------------------------------------------------

  Widget _actionButton(
    BuildContext context,
    IconData icon,
    String tooltip,
    VoidCallback onPressed, {
    Color? color,
  }) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 18, color: color ?? _secondaryText(context)),
      visualDensity: VisualDensity.compact,
    );
  }

  // --------------------------------------------------
  // ADD / EDIT MEDICATION
  // --------------------------------------------------

  Future<void> _showMedicationDialog({_Medication? medication}) async {
    final isEditing = medication != null;

    final nameController = TextEditingController(text: medication?.name ?? '');

    final genericController = TextEditingController(
      text: medication?.genericName ?? '',
    );

    final dosageController = TextEditingController(
      text: medication?.dosage ?? '',
    );

    final stockController = TextEditingController(
      text: medication?.stock.toString() ?? '',
    );

    final minimumController = TextEditingController(
      text: medication?.minimumStock.toString() ?? '',
    );

    final manufacturerController = TextEditingController(
      text: medication?.manufacturer ?? '',
    );

    String category = medication?.category ?? 'Analgesic';
    String form = medication?.form ?? 'Tablet';

    DateTime expiryDate =
        medication?.expiryDate ?? DateTime.now().add(const Duration(days: 365));

    final formKey = GlobalKey<FormState>();

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, refreshDialog) {
              return AlertDialog(
                backgroundColor: _surface(dialogContext),
                surfaceTintColor: Colors.transparent,
                title: Text(
                  isEditing ? 'Edit Medication' : 'Add New Medication',
                  style: TextStyle(
                    color: _primaryText(dialogContext),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                content: SizedBox(
                  width: 460,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.65,
                    ),
                    child: SingleChildScrollView(
                      child: Form(
                        key: formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _input(
                              dialogContext,
                              nameController,
                              'Medication Name',
                              required: true,
                              minimumLength: 2,
                            ),
                            _input(
                              dialogContext,
                              genericController,
                              'Generic Name',
                              required: true,
                              minimumLength: 2,
                            ),
                            _input(
                              dialogContext,
                              dosageController,
                              'Dosage (e.g. 500 mg)',
                              required: true,
                            ),
                            const SizedBox(height: 8),
                            _dropdown(
                              dialogContext,
                              label: 'Category',
                              value: category,
                              values: const [
                                'Analgesic',
                                'Antibiotic',
                                'Anti-inflammatory',
                                'Antidiabetic',
                                'Antihistamine',
                                'Gastrointestinal',
                                'Cardiovascular',
                                'Other',
                              ],
                              onChanged: (value) {
                                refreshDialog(() => category = value);
                              },
                            ),
                            const SizedBox(height: 12),
                            _dropdown(
                              dialogContext,
                              label: 'Form',
                              value: form,
                              values: const [
                                'Tablet',
                                'Capsule',
                                'Syrup',
                                'Injection',
                                'Cream',
                                'Drops',
                                'Other',
                              ],
                              onChanged: (value) {
                                refreshDialog(() => form = value);
                              },
                            ),
                            const SizedBox(height: 12),
                            _input(
                              dialogContext,
                              stockController,
                              'Current Stock',
                              required: true,
                              numeric: true,
                            ),
                            _input(
                              dialogContext,
                              minimumController,
                              'Minimum Stock Level',
                              required: true,
                              numeric: true,
                            ),
                            _input(
                              dialogContext,
                              manufacturerController,
                              'Manufacturer',
                              required: true,
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () async {
                                final selected = await showDatePicker(
                                  context: dialogContext,
                                  initialDate: expiryDate,
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2040),
                                );

                                if (selected != null) {
                                  refreshDialog(() {
                                    expiryDate = selected;
                                  });
                                }
                              },
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: 'Expiry Date'.tr,
                                  labelStyle: TextStyle(
                                    color: _secondaryText(dialogContext),
                                  ),
                                  suffixIcon: const Icon(Icons.calendar_month),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.medium,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  _formatDate(expiryDate),
                                  style: TextStyle(
                                    color: _primaryText(dialogContext),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Expiry date must be in the future.'.tr,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _secondaryText(dialogContext),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: Text('Cancel'.tr),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;

                      final stock = int.tryParse(stockController.text.trim());

                      final minimum = int.tryParse(
                        minimumController.text.trim(),
                      );

                      if (stock == null || minimum == null) return;

                      final today = DateUtils.dateOnly(DateTime.now());

                      if (!expiryDate.isAfter(today)) {
                        _showToast(
                          'Expiry date must be in the future.',
                          isError: true,
                        );
                        return;
                      }

                      setState(() {
                        if (isEditing) {
                          medication
                            ..name = nameController.text.trim()
                            ..genericName = genericController.text.trim()
                            ..dosage = dosageController.text.trim()
                            ..category = category
                            ..form = form
                            ..stock = stock
                            ..minimumStock = minimum
                            ..manufacturer = manufacturerController.text.trim()
                            ..expiryDate = expiryDate;
                        } else {
                          medications.add(
                            _Medication(
                              name: nameController.text.trim(),
                              genericName: genericController.text.trim(),
                              category: category,
                              dosage: dosageController.text.trim(),
                              form: form,
                              stock: stock,
                              minimumStock: minimum,
                              manufacturer: manufacturerController.text.trim(),
                              expiryDate: expiryDate,
                            ),
                          );
                        }
                      });

                      Navigator.pop(dialogContext);

                      _showToast(
                        isEditing
                            ? 'Medication updated successfully.'
                            : 'Medication added successfully.',
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(isEditing ? 'Save Changes' : 'Add Medication'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      genericController.dispose();
      dosageController.dispose();
      stockController.dispose();
      minimumController.dispose();
      manufacturerController.dispose();
    }
  }

  // --------------------------------------------------
  // INPUT FIELD
  // --------------------------------------------------

  Widget _input(
    BuildContext context,
    TextEditingController controller,
    String label, {
    bool required = false,
    bool numeric = false,
    int minimumLength = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        style: TextStyle(color: _primaryText(context), fontSize: 13),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: _secondaryText(context)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
        validator: (value) {
          final text = value?.trim() ?? '';

          if (required && text.isEmpty) {
            return 'This field is required'.tr;
          }

          if (text.isEmpty) return null;

          if (numeric) {
            final number = int.tryParse(text);

            if (number == null) {
              return 'Enter a valid whole number'.tr;
            }

            if (number < 0) {
              return 'Value cannot be negative';
            }
          } else if (text.length < minimumLength) {
            return '${'Enter at least'.tr} $minimumLength ${'characters'.tr}';
          }

          return null;
        },
      ),
    );
  }

  // --------------------------------------------------
  // DROPDOWN FIELD
  // --------------------------------------------------

  Widget _dropdown(
    BuildContext context, {
    required String label,
    required String value,
    required List<String> values,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: _surface(context),
      style: TextStyle(color: _primaryText(context), fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _secondaryText(context)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
      items: values.map((item) {
        return DropdownMenuItem(value: item, child: Text(item));
      }).toList(),
      onChanged: (selected) {
        if (selected != null) onChanged(selected);
      },
    );
  }

  // --------------------------------------------------
  // MEDICATION DETAILS
  // --------------------------------------------------

  void _showDetails(_Medication medication) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surface(dialogContext),
          surfaceTintColor: Colors.transparent,
          title: Row(
            children: [
              Expanded(
                child: Text(
                  medication.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: _primaryText(dialogContext),
                  ),
                ),
              ),
              _buildStockBadge(medication),
            ],
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _detailRow(
                    dialogContext,
                    'Generic Name',
                    medication.genericName,
                  ),
                  _detailRow(dialogContext, 'Category', medication.category),
                  _detailRow(dialogContext, 'Dosage', medication.dosage),
                  _detailRow(dialogContext, 'Form', medication.form),
                  _detailRow(
                    dialogContext,
                    'Current Stock',
                    '${medication.stock} ${'units'.tr}',
                  ),
                  _detailRow(
                    dialogContext,
                    'Minimum Stock',
                    '${medication.minimumStock} ${'units'.tr}',
                  ),
                  _detailRow(
                    dialogContext,
                    'Manufacturer',
                    medication.manufacturer,
                  ),
                  _detailRow(
                    dialogContext,
                    'Expiry Date',
                    _formatDate(medication.expiryDate),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Close'.tr),
            ),
            ElevatedButton.icon(
              onPressed: AuthGuard.can(Permission.manageMedications)
                  ? () {
                      Navigator.pop(dialogContext);
                      _showMedicationDialog(medication: medication);
                    }
                  : null,
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: Text('Edit'.tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  // --------------------------------------------------
  // DETAIL ROW
  // --------------------------------------------------

  Widget _detailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label.tr,
              style: TextStyle(fontSize: 12, color: _secondaryText(context)),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value.tr,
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

  // --------------------------------------------------
  // DELETE CONFIRMATION
  // --------------------------------------------------

  Future<void> _confirmDelete(_Medication medication) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surface(dialogContext),
          surfaceTintColor: Colors.transparent,
          title: Text(
            'Delete Medication'.tr,
            style: TextStyle(
              color: _primaryText(dialogContext),
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            '${'Are you sure you want to delete'.tr} ${medication.name}?',
            style: TextStyle(color: _secondaryText(dialogContext)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text('Cancel'.tr),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                'Delete'.tr,
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (confirmed == true) {
      setState(() {
        medications.remove(medication);
      });

      _showToast('Medication deleted successfully.');
    }
  }

  // --------------------------------------------------
  // FEEDBACK
  // --------------------------------------------------

  void _showToast(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? AppColors.error : AppColors.navy,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  // --------------------------------------------------
  // DATE FORMAT
  // --------------------------------------------------

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

// --------------------------------------------------
// MEDICATION MODEL
// --------------------------------------------------

class _Medication {
  _Medication({
    required this.name,
    required this.genericName,
    required this.category,
    required this.dosage,
    required this.form,
    required this.stock,
    required this.minimumStock,
    required this.manufacturer,
    required this.expiryDate,
  });

  String name;
  String genericName;
  String category;
  String dosage;
  String form;
  int stock;
  int minimumStock;
  String manufacturer;
  DateTime expiryDate;
}

// --------------------------------------------------
// STATISTICS MODEL
// --------------------------------------------------

class _StatData {
  const _StatData({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final String value;
  final IconData icon;
  final Color color;
}
