import 'package:flutter/material.dart';

import '../../../../core/auth/auth_guard.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/status_badge.dart';

class MedicationOrdersScreen extends StatefulWidget {
  const MedicationOrdersScreen({super.key});

  @override
  State<MedicationOrdersScreen> createState() => _MedicationOrdersScreenState();
}

class _MedicationOrdersScreenState extends State<MedicationOrdersScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedFilter = 'All';

  final List<_MedicationOrder> orders = [
    _MedicationOrder(
      id: 'MO-2026-001',
      patientName: 'James Anderson',
      patientId: 'PT-001',
      medication: 'Paracetamol',
      dosage: '500 mg',
      frequency: 'Every 8 hours',
      route: 'Oral',
      prescribedBy: 'Dr. Maya Chen',
      startDate: DateTime(2026, 12, 15),
      endDate: DateTime(2026, 12, 22),
      status: 'Active',
      priority: 'Normal',
      notes: 'Take after meals.',
    ),
    _MedicationOrder(
      id: 'MO-2026-002',
      patientName: 'Sarah Williams',
      patientId: 'PT-002',
      medication: 'Amoxicillin',
      dosage: '500 mg',
      frequency: 'Every 12 hours',
      route: 'Oral',
      prescribedBy: 'Dr. Robert Wilson',
      startDate: DateTime(2026, 12, 14),
      endDate: DateTime(2026, 12, 21),
      status: 'Active',
      priority: 'High',
      notes: 'Complete the prescribed course.',
    ),
    _MedicationOrder(
      id: 'MO-2026-003',
      patientName: 'Michael Brown',
      patientId: 'PT-003',
      medication: 'Ibuprofen',
      dosage: '400 mg',
      frequency: 'Every 8 hours',
      route: 'Oral',
      prescribedBy: 'Dr. Maya Chen',
      startDate: DateTime(2026, 12, 10),
      endDate: DateTime(2026, 12, 15),
      status: 'Completed',
      priority: 'Normal',
      notes: '',
    ),
    _MedicationOrder(
      id: 'MO-2026-004',
      patientName: 'Emily Davis',
      patientId: 'PT-004',
      medication: 'Omeprazole',
      dosage: '20 mg',
      frequency: 'Once daily',
      route: 'Oral',
      prescribedBy: 'Dr. Sarah Johnson',
      startDate: DateTime(2026, 12, 17),
      endDate: DateTime(2026, 12, 30),
      status: 'Pending',
      priority: 'Normal',
      notes: 'Administer before breakfast.',
    ),
    _MedicationOrder(
      id: 'MO-2026-005',
      patientName: 'Daniel Miller',
      patientId: 'PT-005',
      medication: 'Metformin',
      dosage: '850 mg',
      frequency: 'Twice daily',
      route: 'Oral',
      prescribedBy: 'Dr. Robert Wilson',
      startDate: DateTime(2026, 11, 20),
      endDate: DateTime(2026, 12, 10),
      status: 'Expired',
      priority: 'Low',
      notes: '',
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

  Color _subtle(BuildContext context) =>
      _isDark(context) ? AppColors.darkSubtle : AppColors.subtle;

  Color _border(BuildContext context) =>
      _isDark(context) ? AppColors.darkBorder : AppColors.border;

  // --------------------------------------------------
  // FILTERING
  // --------------------------------------------------

  List<_MedicationOrder> get filteredOrders {
    final query = searchController.text.trim().toLowerCase();

    return orders.where((order) {
      final searchableText = [
        order.id,
        order.patientName,
        order.patientId,
        order.medication,
        order.dosage,
        order.frequency,
        order.route,
        order.prescribedBy,
        order.status,
        order.priority,
      ].join(' ').toLowerCase();

      final matchesSearch = query.isEmpty || searchableText.contains(query);

      final matchesFilter =
          selectedFilter == 'All' || order.status == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get activeCount =>
      orders.where((order) => order.status == 'Active').length;

  int get pendingCount =>
      orders.where((order) => order.status == 'Pending').length;

  int get completedCount =>
      orders.where((order) => order.status == 'Completed').length;

  int get expiredCount =>
      orders.where((order) => order.status == 'Expired').length;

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
            _buildHeader(),
            const SizedBox(height: 24),
            _buildStatistics(),
            const SizedBox(height: 24),
            _buildToolbar(),
            const SizedBox(height: 18),
            _buildOrdersTable(),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;

        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Medication Orders'.tr,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: _primaryText(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Create and manage patient medication orders.'.tr,
              style: TextStyle(fontSize: 13, color: _secondaryText(context)),
            ),
          ],
        );

        final button = ElevatedButton.icon(
          onPressed: AuthGuard.can(Permission.createMedicationOrder)
              ? () => _showOrderDialog()
              : null,
          icon: const Icon(Icons.add, size: 18),
          label: Text('New Order'.tr),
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

  Widget _buildStatistics() {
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
            title: 'Active Orders',
            subtitle: 'Currently in progress',
            value: activeCount.toString(),
            icon: Icons.assignment_turned_in_outlined,
            color: AppColors.success,
          ),
          _StatData(
            title: 'Pending Orders',
            subtitle: 'Awaiting activation',
            value: pendingCount.toString(),
            icon: Icons.pending_actions_outlined,
            color: AppColors.warning,
          ),
          _StatData(
            title: 'Completed Orders',
            subtitle: 'Successfully completed',
            value: completedCount.toString(),
            icon: Icons.check_circle_outline,
            color: AppColors.teal,
          ),
          _StatData(
            title: 'Expired Orders',
            subtitle: 'Past their end date',
            value: expiredCount.toString(),
            icon: Icons.event_busy_outlined,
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
            return _buildStatCard(cards[index]);
          },
        );
      },
    );
  }

  Widget _buildStatCard(_StatData data) {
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
  // SEARCH AND FILTER
  // --------------------------------------------------

  Widget _buildToolbar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 650;

        final search = TextField(
          controller: searchController,
          onChanged: (_) => setState(() {}),
          style: TextStyle(color: _primaryText(context), fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Search patient, medication, doctor or order ID...'.tr,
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
          iconEnabledColor: _secondaryText(context),
          style: TextStyle(color: _primaryText(context), fontSize: 13),
          decoration: InputDecoration(
            labelText: 'Order Status'.tr,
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
            DropdownMenuItem(value: 'All', child: Text('All Orders'.tr)),
            DropdownMenuItem(value: 'Active', child: Text('Active'.tr)),
            DropdownMenuItem(value: 'Pending', child: Text('Pending'.tr)),
            DropdownMenuItem(value: 'Completed', child: Text('Completed'.tr)),
            DropdownMenuItem(value: 'Expired', child: Text('Expired'.tr)),
            DropdownMenuItem(value: 'Cancelled', child: Text('Cancelled'.tr)),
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
  // ORDERS TABLE
  // --------------------------------------------------

  Widget _buildOrdersTable() {
    final items = filteredOrders;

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
                        'Medication Order Records'.tr,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _primaryText(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Track prescriptions and treatment schedules.'.tr,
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
            _buildEmptyState()
          else
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      headingRowColor: WidgetStatePropertyAll(_subtle(context)),
                      dataRowColor: WidgetStatePropertyAll(_surface(context)),
                      dividerThickness: 0.5,
                      border: TableBorder(
                        horizontalInside: BorderSide(
                          color: _border(context),
                          width: 0.5,
                        ),
                      ),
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
                        DataColumn(label: Text('ORDER ID'.tr)),
                        DataColumn(label: Text('PATIENT'.tr)),
                        DataColumn(label: Text('MEDICATION'.tr)),
                        DataColumn(label: Text('DOSAGE'.tr)),
                        DataColumn(label: Text('FREQUENCY'.tr)),
                        DataColumn(label: Text('START DATE'.tr)),
                        DataColumn(label: Text('END DATE'.tr)),
                        DataColumn(label: Text('PRIORITY'.tr)),
                        DataColumn(label: Text('STATUS'.tr)),
                        DataColumn(label: Text('ACTIONS'.tr)),
                      ],
                      rows: items.map((order) {
                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                order.id,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.teal,
                                ),
                              ),
                            ),
                            DataCell(
                              SizedBox(
                                width: 145,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.patientName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: _primaryText(context),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      order.patientId,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: _secondaryText(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            DataCell(Text(order.medication)),
                            DataCell(Text(order.dosage)),
                            DataCell(Text(order.frequency.tr)),
                            DataCell(Text(_formatDate(order.startDate))),
                            DataCell(Text(_formatDate(order.endDate))),
                            DataCell(_buildPriorityBadge(order.priority)),
                            DataCell(_buildStatusBadge(order.status)),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _actionButton(
                                    Icons.visibility_outlined,
                                    'View',
                                    () => _showDetails(order),
                                  ),
                                  if (AuthGuard.can(
                                    Permission.manageMedicationOrders,
                                  ))
                                    _actionButton(
                                      Icons.edit_outlined,
                                      'Edit',
                                      () => _showOrderDialog(order: order),
                                    ),
                                  if (AuthGuard.can(
                                    Permission.manageMedicationOrders,
                                  ))
                                    _actionButton(
                                      Icons.delete_outline,
                                      'Delete',
                                      () => _confirmDelete(order),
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
              '${'Showing'.tr} ${items.length} ${'of'.tr} ${orders.length} ${'orders'.tr}',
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

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 42),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 42,
              color: _secondaryText(context),
            ),
            const SizedBox(height: 12),
            Text(
              'No medication orders found'.tr,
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
  // STATUS BADGE
  // --------------------------------------------------

  Widget _buildStatusBadge(String status) {
    switch (status) {
      case 'Active':
        return const StatusBadge(label: 'Active', type: StatusType.success);
      case 'Pending':
        return const StatusBadge(label: 'Pending', type: StatusType.warning);
      case 'Completed':
        return const StatusBadge(label: 'Completed', type: StatusType.info);
      case 'Expired':
        return const StatusBadge(label: 'Expired', type: StatusType.error);
      default:
        return const StatusBadge(label: 'Cancelled', type: StatusType.neutral);
    }
  }

  // --------------------------------------------------
  // PRIORITY BADGE
  // --------------------------------------------------

  Widget _buildPriorityBadge(String priority) {
    final Color color;
    final IconData icon;

    switch (priority) {
      case 'Urgent':
        color = AppColors.error;
        icon = Icons.priority_high;
        break;
      case 'High':
        color = AppColors.warning;
        icon = Icons.keyboard_double_arrow_up;
        break;
      case 'Low':
        color = AppColors.success;
        icon = Icons.keyboard_double_arrow_down;
        break;
      default:
        color = AppColors.navy;
        icon = Icons.remove;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            priority.tr,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // ACTION BUTTONS
  // --------------------------------------------------

  Widget _actionButton(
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
  // CREATE / EDIT ORDER
  // --------------------------------------------------

  Future<void> _showOrderDialog({_MedicationOrder? order}) async {
    final isEditing = order != null;

    final patientController = TextEditingController(
      text: order?.patientName ?? '',
    );

    final patientIdController = TextEditingController(
      text: order?.patientId ?? '',
    );

    final medicationController = TextEditingController(
      text: order?.medication ?? '',
    );

    final dosageController = TextEditingController(text: order?.dosage ?? '');

    final frequencyController = TextEditingController(
      text: order?.frequency ?? '',
    );

    final doctorController = TextEditingController(
      text: order?.prescribedBy ?? '',
    );

    final notesController = TextEditingController(text: order?.notes ?? '');

    String route = order?.route ?? 'Oral';
    String status = order?.status ?? 'Pending';
    String priority = order?.priority ?? 'Normal';

    DateTime startDate = order?.startDate ?? DateTime.now();

    DateTime endDate =
        order?.endDate ?? DateTime.now().add(const Duration(days: 7));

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
                  isEditing
                      ? 'Edit Medication Order'
                      : 'Create Medication Order',
                  style: TextStyle(
                    color: _primaryText(dialogContext),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                content: SizedBox(
                  width: 480,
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
                              patientController,
                              'Patient Name',
                            ),
                            _input(
                              dialogContext,
                              patientIdController,
                              'Patient ID',
                            ),
                            _input(
                              dialogContext,
                              medicationController,
                              'Medication Name',
                            ),
                            _input(dialogContext, dosageController, 'Dosage'),
                            _input(
                              dialogContext,
                              frequencyController,
                              'Frequency',
                            ),
                            _input(
                              dialogContext,
                              doctorController,
                              'Prescribed By',
                            ),
                            const SizedBox(height: 4),
                            _dropdown(
                              dialogContext,
                              label: 'Administration Route',
                              value: route,
                              values: const [
                                'Oral',
                                'Intravenous',
                                'Intramuscular',
                                'Subcutaneous',
                                'Topical',
                                'Inhalation',
                                'Other',
                              ],
                              onChanged: (value) {
                                refreshDialog(() => route = value);
                              },
                            ),
                            const SizedBox(height: 12),
                            _dropdown(
                              dialogContext,
                              label: 'Priority',
                              value: priority,
                              values: const ['Low', 'Normal', 'High', 'Urgent'],
                              onChanged: (value) {
                                refreshDialog(() => priority = value);
                              },
                            ),
                            const SizedBox(height: 12),
                            _dropdown(
                              dialogContext,
                              label: 'Order Status',
                              value: status,
                              values: const [
                                'Pending',
                                'Active',
                                'Completed',
                                'Expired',
                                'Cancelled',
                              ],
                              onChanged: (value) {
                                refreshDialog(() => status = value);
                              },
                            ),
                            const SizedBox(height: 12),
                            _dateField(
                              dialogContext,
                              label: 'Start Date',
                              date: startDate,
                              onTap: () async {
                                final selected = await _pickDate(
                                  dialogContext,
                                  startDate,
                                );

                                if (selected != null) {
                                  refreshDialog(() {
                                    startDate = selected;

                                    if (endDate.isBefore(startDate)) {
                                      endDate = startDate;
                                    }
                                  });
                                }
                              },
                            ),
                            const SizedBox(height: 12),
                            _dateField(
                              dialogContext,
                              label: 'End Date',
                              date: endDate,
                              onTap: () async {
                                final selected = await _pickDate(
                                  dialogContext,
                                  endDate,
                                  firstDate: startDate,
                                );

                                if (selected != null) {
                                  refreshDialog(() {
                                    endDate = selected;
                                  });
                                }
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: notesController,
                              maxLines: 3,
                              style: TextStyle(
                                color: _primaryText(dialogContext),
                                fontSize: 13,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Clinical Notes'.tr,
                                alignLabelWithHint: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.medium,
                                  ),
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

                      if (endDate.isBefore(startDate)) {
                        _showToast(
                          'End date cannot be before start date.',
                          isError: true,
                        );
                        return;
                      }

                      setState(() {
                        if (isEditing) {
                          order
                            ..patientName = patientController.text.trim()
                            ..patientId = patientIdController.text.trim()
                            ..medication = medicationController.text.trim()
                            ..dosage = dosageController.text.trim()
                            ..frequency = frequencyController.text.trim()
                            ..prescribedBy = doctorController.text.trim()
                            ..route = route
                            ..priority = priority
                            ..status = status
                            ..startDate = startDate
                            ..endDate = endDate
                            ..notes = notesController.text.trim();
                        } else {
                          orders.add(
                            _MedicationOrder(
                              id: _generateOrderId(),
                              patientName: patientController.text.trim(),
                              patientId: patientIdController.text.trim(),
                              medication: medicationController.text.trim(),
                              dosage: dosageController.text.trim(),
                              frequency: frequencyController.text.trim(),
                              route: route,
                              prescribedBy: doctorController.text.trim(),
                              startDate: startDate,
                              endDate: endDate,
                              status: status,
                              priority: priority,
                              notes: notesController.text.trim(),
                            ),
                          );
                        }
                      });

                      Navigator.pop(dialogContext);

                      _showToast(
                        isEditing
                            ? 'Medication order updated successfully.'
                            : 'Medication order created successfully.',
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(isEditing ? 'Save Changes' : 'Create Order'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      patientController.dispose();
      patientIdController.dispose();
      medicationController.dispose();
      dosageController.dispose();
      frequencyController.dispose();
      doctorController.dispose();
      notesController.dispose();
    }
  }

  // --------------------------------------------------
  // DATE PICKER
  // --------------------------------------------------

  Future<DateTime?> _pickDate(
    BuildContext context,
    DateTime initialDate, {
    DateTime? firstDate,
  }) {
    final theme = Theme.of(context);

    final minimumDate = firstDate ?? DateTime(2020);

    final safeInitialDate = initialDate.isBefore(minimumDate)
        ? minimumDate
        : initialDate;

    return showDatePicker(
      context: context,
      initialDate: safeInitialDate,
      firstDate: minimumDate,
      lastDate: DateTime(2040),
      builder: (context, child) {
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: AppColors.teal,
              surface: _surface(context),
              onSurface: _primaryText(context),
            ),
          ),
          child: child!,
        );
      },
    );
  }

  // --------------------------------------------------
  // GENERATE ORDER ID
  // --------------------------------------------------

  String _generateOrderId() {
    final existingNumbers = orders.map((order) {
      final parts = order.id.split('-');
      return parts.isNotEmpty ? int.tryParse(parts.last) ?? 0 : 0;
    });

    final nextNumber = existingNumbers.isEmpty
        ? 1
        : existingNumbers.reduce((a, b) => a > b ? a : b) + 1;

    final year = DateTime.now().year;

    return 'MO-$year-${nextNumber.toString().padLeft(3, '0')}';
  }

  // --------------------------------------------------
  // INPUT FIELD
  // --------------------------------------------------

  Widget _input(
    BuildContext context,
    TextEditingController controller,
    String label,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        style: TextStyle(color: _primaryText(context), fontSize: 13),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: _secondaryText(context)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'This field is required'.tr;
          }

          if (value.trim().length < 2) {
            return 'Enter at least 2 characters'.tr;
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
      iconEnabledColor: _secondaryText(context),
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
  // DATE FIELD
  // --------------------------------------------------

  Widget _dateField(
    BuildContext context, {
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: _secondaryText(context)),
          suffixIcon: Icon(
            Icons.calendar_month,
            color: _secondaryText(context),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
        child: Text(
          _formatDate(date),
          style: TextStyle(color: _primaryText(context), fontSize: 13),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // ORDER DETAILS
  // --------------------------------------------------

  void _showDetails(_MedicationOrder order) {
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
                  order.id,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                    color: _primaryText(dialogContext),
                  ),
                ),
              ),
              _buildStatusBadge(order.status),
            ],
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _detailRow(dialogContext, 'Patient', order.patientName),
                  _detailRow(dialogContext, 'Patient ID', order.patientId),
                  _detailRow(dialogContext, 'Medication', order.medication),
                  _detailRow(dialogContext, 'Dosage', order.dosage),
                  _detailRow(dialogContext, 'Frequency', order.frequency),
                  _detailRow(dialogContext, 'Route', order.route),
                  _detailRow(
                    dialogContext,
                    'Prescribed By',
                    order.prescribedBy,
                  ),
                  _detailRow(dialogContext, 'Priority', order.priority),
                  _detailRow(
                    dialogContext,
                    'Start Date',
                    _formatDate(order.startDate),
                  ),
                  _detailRow(
                    dialogContext,
                    'End Date',
                    _formatDate(order.endDate),
                  ),
                  _detailRow(
                    dialogContext,
                    'Clinical Notes',
                    order.notes.isEmpty ? 'No notes' : order.notes,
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
              onPressed: AuthGuard.can(Permission.manageMedicationOrders)
                  ? () {
                      Navigator.pop(dialogContext);
                      _showOrderDialog(order: order);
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
      padding: const EdgeInsets.symmetric(vertical: 9),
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

  Future<void> _confirmDelete(_MedicationOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surface(dialogContext),
          surfaceTintColor: Colors.transparent,
          title: Text(
            'Delete Medication Order'.tr,
            style: TextStyle(
              color: _primaryText(dialogContext),
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            '${'Are you sure you want to delete'.tr} ${order.id}?',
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
        orders.remove(order);
      });

      _showToast('Medication order deleted successfully.');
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
  // DATE FORMATTER
  // --------------------------------------------------

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

// --------------------------------------------------
// MEDICATION ORDER MODEL
// --------------------------------------------------

class _MedicationOrder {
  _MedicationOrder({
    required this.id,
    required this.patientName,
    required this.patientId,
    required this.medication,
    required this.dosage,
    required this.frequency,
    required this.route,
    required this.prescribedBy,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.priority,
    required this.notes,
  });

  String id;
  String patientName;
  String patientId;
  String medication;
  String dosage;
  String frequency;
  String route;
  String prescribedBy;
  DateTime startDate;
  DateTime endDate;
  String status;
  String priority;
  String notes;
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
