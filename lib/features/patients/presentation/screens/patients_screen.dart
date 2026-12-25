import 'package:flutter/material.dart';

import '../../../../core/auth/auth_guard.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_language.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'All';
  int _nextPatientNumber = 7;

  final List<_Patient> _patients = [
    _Patient(
      id: 'PT-001',
      name: 'Sarah Ali',
      age: 28,
      gender: 'Female',
      bloodGroup: 'O+',
      phone: '+964 770 123 4567',
      email: 'sarah.ali@example.com',
      status: 'Active',
    ),
    _Patient(
      id: 'PT-002',
      name: 'Ahmed Hassan',
      age: 42,
      gender: 'Male',
      bloodGroup: 'A+',
      phone: '+964 771 234 5678',
      email: 'ahmed.hassan@example.com',
      status: 'Active',
    ),
    _Patient(
      id: 'PT-003',
      name: 'Noor Karim',
      age: 35,
      gender: 'Female',
      bloodGroup: 'B+',
      phone: '+964 772 345 6789',
      email: 'noor.karim@example.com',
      status: 'Inactive',
    ),
    _Patient(
      id: 'PT-004',
      name: 'Omar Saleh',
      age: 51,
      gender: 'Male',
      bloodGroup: 'AB+',
      phone: '+964 773 456 7890',
      email: 'omar.saleh@example.com',
      status: 'Active',
    ),
    _Patient(
      id: 'PT-005',
      name: 'Mohammed Kareem',
      age: 39,
      gender: 'Male',
      bloodGroup: 'O-',
      phone: '+964 774 567 8901',
      email: 'mohammed.kareem@example.com',
      status: 'Active',
    ),
    _Patient(
      id: 'PT-006',
      name: 'Layla Ahmed',
      age: 24,
      gender: 'Female',
      bloodGroup: 'A-',
      phone: '+964 775 678 9012',
      email: 'layla.ahmed@example.com',
      status: 'Inactive',
    ),
  ];

  // --------------------------------------------------
  // THEME HELPERS
  // --------------------------------------------------

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color _canvas(BuildContext context) =>
      _isDark(context) ? AppColors.darkCanvas : AppColors.canvas;

  Color _surface(BuildContext context) =>
      _isDark(context) ? AppColors.darkSurface : AppColors.surface;

  Color _subtle(BuildContext context) =>
      _isDark(context) ? AppColors.darkSubtle : AppColors.subtle;

  Color _border(BuildContext context) =>
      _isDark(context) ? AppColors.darkBorder : AppColors.border;

  Color _textPrimary(BuildContext context) =>
      _isDark(context) ? AppColors.darkTextPrimary : AppColors.textPrimary;

  Color _textSecondary(BuildContext context) =>
      _isDark(context) ? AppColors.darkTextSecondary : AppColors.textSecondary;

  Color _tealTint(BuildContext context) =>
      _isDark(context) ? AppColors.darkTealTint : AppColors.tealTint;

  Color _successTint(BuildContext context) =>
      _isDark(context) ? const Color(0xFF1B3D32) : const Color(0xFFE8F5ED);

  Color _warningTint(BuildContext context) =>
      _isDark(context) ? const Color(0xFF453821) : const Color(0xFFFFF4E2);

  // --------------------------------------------------
  // LIFECYCLE
  // --------------------------------------------------

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // FILTERED PATIENTS
  // --------------------------------------------------

  List<_Patient> get _filteredPatients {
    final query = _searchController.text.toLowerCase().trim();

    return _patients.where((patient) {
      final matchesSearch =
          patient.name.toLowerCase().contains(query) ||
          patient.id.toLowerCase().contains(query) ||
          patient.phone.toLowerCase().contains(query) ||
          patient.email.toLowerCase().contains(query);

      final matchesFilter =
          _selectedFilter == 'All' || patient.status == _selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mobile = constraints.maxWidth < 650;

        return SingleChildScrollView(
          padding: EdgeInsets.all(mobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPageHeader(context, mobile),
              const SizedBox(height: 24),
              _buildStatistics(context),
              const SizedBox(height: 24),
              _buildPatientList(context, mobile),
            ],
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // PAGE HEADER
  // --------------------------------------------------

  Widget _buildPageHeader(BuildContext context, bool mobile) {
    final title = Text(
      'Patient Management'.tr,
      style: TextStyle(
        color: _textPrimary(context),
        fontSize: 21,
        fontWeight: FontWeight.w600,
      ),
    );

    final subtitle = Text(
      'Manage and monitor registered patients.'.tr,
      style: TextStyle(color: _textSecondary(context), fontSize: 12),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (mobile) ...[
          title,
          const SizedBox(height: 6),
          subtitle,
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: _buildAddButton()),
        ] else
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [title, const SizedBox(height: 6), subtitle],
                ),
              ),
              _buildAddButton(),
            ],
          ),
      ],
    );
  }

  Widget _buildAddButton() {
    if (!AuthGuard.can(Permission.createPatient)) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 42,
      child: ElevatedButton.icon(
        onPressed: _showAddPatientDialog,
        icon: const Icon(Icons.person_add_alt_1, size: 17),
        label: Text('Add New Patient'.tr, style: TextStyle(fontSize: 12)),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.teal,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // STATISTICS
  // --------------------------------------------------

  Widget _buildStatistics(BuildContext context) {
    final total = _patients.length;
    final active = _patients.where((p) => p.status == 'Active').length;
    final inactive = _patients.where((p) => p.status == 'Inactive').length;

    final stats = [
      _PatientStat(
        title: 'Total Patients',
        value: '$total',
        subtitle: 'Registered records',
        icon: Icons.people_outline,
        color: AppColors.teal,
        background: _tealTint(context),
      ),
      _PatientStat(
        title: 'Active Patients',
        value: '$active',
        subtitle: 'Currently active',
        icon: Icons.check_circle_outline,
        color: AppColors.success,
        background: _successTint(context),
      ),
      _PatientStat(
        title: 'Inactive Patients',
        value: '$inactive',
        subtitle: 'Currently inactive',
        icon: Icons.person_off_outlined,
        color: AppColors.warning,
        background: _warningTint(context),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 600 ? 1 : 3;
        const spacing = 14.0;

        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: stats.map((stat) {
            return SizedBox(
              width: cardWidth,
              child: _buildStatCard(context, stat),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildStatCard(BuildContext context, _PatientStat stat) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(context),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: stat.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(stat.icon, color: stat.color, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stat.title.tr,
                  style: TextStyle(
                    color: _textSecondary(context),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  stat.value,
                  style: TextStyle(
                    color: _textPrimary(context),
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  stat.subtitle.tr,
                  style: TextStyle(
                    color: _textSecondary(context),
                    fontSize: 11,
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
  // PATIENT LIST
  // --------------------------------------------------

  Widget _buildPatientList(BuildContext context, bool mobile) {
    final patients = _filteredPatients;

    return Container(
      width: double.infinity,
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Registered Patients'.tr,
                  style: TextStyle(
                    color: _textPrimary(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'View and manage patient records.'.tr,
                  style: TextStyle(
                    color: _textSecondary(context),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 18),
                _buildSearchAndFilters(context, mobile),
              ],
            ),
          ),
          Divider(height: 1, color: _border(context)),
          if (patients.isEmpty)
            _buildEmptyResults(context)
          else
            _buildDataTable(context, patients),
          Divider(height: 1, color: _border(context)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${'Showing'.tr} ${patients.length} ${'of'.tr} ${_patients.length} ${'patients'.tr}',
                    style: TextStyle(
                      color: _textSecondary(context),
                      fontSize: 11,
                    ),
                  ),
                ),
                Icon(
                  Icons.people_outline,
                  size: 16,
                  color: _textSecondary(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // DATA TABLE
  // --------------------------------------------------

  Widget _buildDataTable(BuildContext context, List<_Patient> patients) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              headingRowHeight: 48,
              dataRowMinHeight: 68,
              dataRowMaxHeight: 76,
              horizontalMargin: 18,
              columnSpacing: 26,
              headingRowColor: WidgetStatePropertyAll(_subtle(context)),
              dataRowColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return _tealTint(context);
                }

                return _surface(context);
              }),
              border: TableBorder(
                horizontalInside: BorderSide(
                  color: _border(context),
                  width: 0.6,
                ),
              ),
              headingTextStyle: TextStyle(
                color: _textSecondary(context),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              columns: [
                DataColumn(label: Text('PATIENT'.tr)),
                DataColumn(label: Text('PATIENT ID'.tr)),
                DataColumn(label: Text('AGE / GENDER'.tr)),
                DataColumn(label: Text('BLOOD GROUP'.tr)),
                DataColumn(label: Text('CONTACT'.tr)),
                DataColumn(label: Text('STATUS'.tr)),
                DataColumn(label: Text('ACTIONS'.tr)),
              ],
              rows: patients.map((patient) {
                return DataRow(
                  cells: [
                    DataCell(
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 17,
                            backgroundColor: _tealTint(context),
                            child: Text(
                              patient.name[0].toUpperCase(),
                              style: TextStyle(
                                color: _isDark(context)
                                    ? AppColors.darkTextPrimary
                                    : AppColors.navy,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            patient.name,
                            style: TextStyle(
                              color: _textPrimary(context),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Text(
                        patient.id,
                        style: TextStyle(
                          color: _textSecondary(context),
                          fontSize: 13,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${patient.age} ${'yrs'.tr} / ${patient.gender.tr}',
                        style: TextStyle(
                          color: _textPrimary(context),
                          fontSize: 13,
                        ),
                      ),
                    ),
                    DataCell(_buildBloodGroup(patient)),
                    DataCell(
                      SizedBox(
                        width: 175,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.phone_outlined,
                                  size: 13,
                                  color: _textSecondary(context),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    patient.phone.isEmpty
                                        ? 'Not provided'
                                        : patient.phone,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _textPrimary(context),
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                Icon(
                                  Icons.email_outlined,
                                  size: 13,
                                  color: _textSecondary(context),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    patient.email.isEmpty
                                        ? 'Not provided'
                                        : patient.email,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _textSecondary(context),
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    DataCell(_PatientStatus(status: patient.status)),
                    DataCell(
                      Row(
                        children: [
                          _ActionIcon(
                            icon: Icons.visibility_outlined,
                            tooltip: 'View details'.tr,
                            onPressed: () => _showPatientDetails(patient),
                          ),
                          if (AuthGuard.can(Permission.updatePatient))
                            _ActionIcon(
                              icon: Icons.edit_outlined,
                              tooltip: 'Edit patient'.tr,
                              onPressed: () => _showEditPatientDialog(patient),
                            ),
                          if (AuthGuard.can(Permission.deletePatient))
                            _ActionIcon(
                              icon: Icons.delete_outline,
                              tooltip: 'Delete patient'.tr,
                              color: AppColors.error,
                              onPressed: () => _confirmDelete(patient),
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
    );
  }

  Widget _buildBloodGroup(_Patient patient) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _tealTint(context),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        patient.bloodGroup,
        style: const TextStyle(
          color: AppColors.teal,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // SEARCH AND FILTERS
  // --------------------------------------------------

  Widget _buildSearchAndFilters(BuildContext context, bool mobile) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: mobile ? double.infinity : 290,
          height: 42,
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            style: TextStyle(color: _textPrimary(context), fontSize: 12),
            decoration: InputDecoration(
              hintText: 'Search patients...'.tr,
              hintStyle: TextStyle(
                color: _textSecondary(context),
                fontSize: 11,
              ),
              prefixIcon: Icon(
                Icons.search,
                size: 18,
                color: _textSecondary(context),
              ),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search'.tr,
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: Icon(
                        Icons.close,
                        size: 16,
                        color: _textSecondary(context),
                      ),
                    ),
              filled: true,
              fillColor: _canvas(context),
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: _border(context)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: _border(context)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.teal, width: 1.4),
              ),
            ),
          ),
        ),
        _buildFilterButton(context, 'All'),
        _buildFilterButton(context, 'Active'),
        _buildFilterButton(context, 'Inactive'),
      ],
    );
  }

  Widget _buildFilterButton(BuildContext context, String filter) {
    final selected = _selectedFilter == filter;

    return SizedBox(
      height: 40,
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            _selectedFilter = filter;
          });
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? _tealTint(context) : _surface(context),
          foregroundColor: selected ? AppColors.teal : _textSecondary(context),
          side: BorderSide(color: selected ? AppColors.teal : _border(context)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 15),
        ),
        child: Text(
          filter.tr,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // EMPTY STATE
  // --------------------------------------------------

  Widget _buildEmptyResults(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 55, horizontal: 20),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _subtle(context),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_outlined,
                size: 30,
                color: _textSecondary(context),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'No patients found'.tr,
              style: TextStyle(
                color: _textPrimary(context),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try changing your search or filters.'.tr,
              style: TextStyle(color: _textSecondary(context), fontSize: 11),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () {
                _searchController.clear();

                setState(() {
                  _selectedFilter = 'All';
                });
              },
              icon: const Icon(Icons.refresh, size: 16),
              label: Text('Reset filters'.tr),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // ADD / EDIT PATIENT
  // --------------------------------------------------

  void _showAddPatientDialog() {
    _showPatientForm();
  }

  void _showEditPatientDialog(_Patient patient) {
    _showPatientForm(patient: patient);
  }

  void _showPatientForm({_Patient? patient}) {
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(text: patient?.name ?? '');

    final ageController = TextEditingController(
      text: patient == null ? '' : '${patient.age}',
    );

    final phoneController = TextEditingController(text: patient?.phone ?? '');

    final emailController = TextEditingController(text: patient?.email ?? '');

    String gender = patient?.gender ?? 'Male';
    String bloodGroup = patient?.bloodGroup ?? 'O+';
    String status = patient?.status ?? 'Active';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              backgroundColor: _surface(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              title: Text(
                patient == null ? 'Add New Patient' : 'Edit Patient',
                style: TextStyle(
                  color: _textPrimary(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              content: SizedBox(
                width: 460,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _formField(
                          context: context,
                          controller: nameController,
                          label: 'Full Name',
                          icon: Icons.person_outline,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter the patient name.'.tr;
                            }

                            if (value.trim().length < 3) {
                              return 'Name must contain at least 3 characters.'
                                  .tr;
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        _formField(
                          context: context,
                          controller: ageController,
                          label: 'Age',
                          icon: Icons.calendar_today_outlined,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final age = int.tryParse(value?.trim() ?? '');

                            if (age == null || age < 1 || age > 120) {
                              return 'Enter a valid age (1–120).'.tr;
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        _formField(
                          context: context,
                          controller: phoneController,
                          label: 'Phone Number',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 14),
                        _formField(
                          context: context,
                          controller: emailController,
                          label: 'Email Address',
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            final email = value?.trim() ?? '';

                            if (email.isEmpty) return null;

                            final emailPattern = RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            );

                            if (!emailPattern.hasMatch(email)) {
                              return 'Enter a valid email address.'.tr;
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFormDropdown(
                          context: context,
                          label: 'Gender',
                          value: gender,
                          items: const ['Male', 'Female'],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                gender = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFormDropdown(
                          context: context,
                          label: 'Blood Group',
                          value: bloodGroup,
                          items: const [
                            'A+',
                            'A-',
                            'B+',
                            'B-',
                            'AB+',
                            'AB-',
                            'O+',
                            'O-',
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                bloodGroup = value;
                              });
                            }
                          },
                        ),
                        if (patient != null) ...[
                          const SizedBox(height: 14),
                          _buildFormDropdown(
                            context: context,
                            label: 'Patient Status',
                            value: status,
                            items: const ['Active', 'Inactive'],
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() {
                                  status = value;
                                });
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: Text('Cancel'.tr),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }

                    final name = nameController.text.trim();
                    final age = int.parse(ageController.text.trim());

                    setState(() {
                      if (patient == null) {
                        final id =
                            'PT-${_nextPatientNumber.toString().padLeft(3, '0')}';

                        _nextPatientNumber++;

                        _patients.add(
                          _Patient(
                            id: id,
                            name: name,
                            age: age,
                            gender: gender,
                            bloodGroup: bloodGroup,
                            phone: phoneController.text.trim(),
                            email: emailController.text.trim(),
                            status: 'Active',
                          ),
                        );
                      } else {
                        patient.name = name;
                        patient.age = age;
                        patient.gender = gender;
                        patient.bloodGroup = bloodGroup;
                        patient.phone = phoneController.text.trim();
                        patient.email = emailController.text.trim();
                        patient.status = status;
                      }
                    });

                    Navigator.pop(dialogContext);

                    _showToast(
                      patient == null
                          ? 'Patient added successfully.'
                          : 'Patient updated successfully.',
                      AppColors.success,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(patient == null ? 'Add Patient' : 'Save Changes'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      ageController.dispose();
      phoneController.dispose();
      emailController.dispose();
    });
  }

  // --------------------------------------------------
  // FORM FIELDS
  // --------------------------------------------------

  Widget _formField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(color: _textPrimary(context), fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _textSecondary(context), fontSize: 12),
        prefixIcon: Icon(icon, size: 18, color: _textSecondary(context)),
        filled: true,
        fillColor: _canvas(context),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        errorMaxLines: 2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: _border(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: _border(context)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.teal, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildFormDropdown({
    required BuildContext context,
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: _surface(context),
      style: TextStyle(color: _textPrimary(context), fontSize: 13),
      decoration: _formDecoration(context, label),
      items: items.map((item) {
        return DropdownMenuItem(value: item, child: Text(item));
      }).toList(),
      onChanged: onChanged,
    );
  }

  InputDecoration _formDecoration(BuildContext context, String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: _textSecondary(context), fontSize: 12),
      filled: true,
      fillColor: _canvas(context),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _border(context)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _border(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.teal, width: 1.4),
      ),
    );
  }

  // --------------------------------------------------
  // PATIENT DETAILS
  // --------------------------------------------------

  void _showPatientDetails(_Patient patient) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Text(
            'Patient Details'.tr,
            style: TextStyle(
              color: _textPrimary(context),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: _tealTint(context),
                    child: Text(
                      patient.name[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: _isDark(context)
                            ? AppColors.darkTextPrimary
                            : AppColors.navy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    patient.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: _textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    patient.id,
                    style: TextStyle(
                      fontSize: 12,
                      color: _textSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _detailHighlight(
                          context,
                          icon: Icons.bloodtype_outlined,
                          label: 'Blood Group',
                          value: patient.bloodGroup,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _detailHighlight(
                          context,
                          icon: Icons.verified_user_outlined,
                          label: 'Status',
                          value: patient.status,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Divider(color: _border(context)),
                  const SizedBox(height: 8),
                  _detailRow(context, 'Age', '${patient.age} years'),
                  _detailRow(context, 'Gender', patient.gender),
                  _detailRow(
                    context,
                    'Phone',
                    patient.phone.isEmpty ? 'Not provided' : patient.phone,
                  ),
                  _detailRow(
                    context,
                    'Email',
                    patient.email.isEmpty ? 'Not provided' : patient.email,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text('Close'.tr),
            ),
            if (AuthGuard.can(Permission.updatePatient))
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _showEditPatientDialog(patient);
                },
                icon: const Icon(Icons.edit_outlined, size: 15),
                label: Text('Edit Patient'.tr),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.teal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _detailHighlight(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _subtle(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border(context)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 19, color: AppColors.teal),
          const SizedBox(height: 7),
          Text(
            label.tr,
            style: TextStyle(color: _textSecondary(context), fontSize: 10),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: _textPrimary(context),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label.tr,
              style: TextStyle(color: _textSecondary(context), fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value.tr,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: _textPrimary(context),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // DELETE PATIENT
  // --------------------------------------------------

  void _confirmDelete(_Patient patient) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _isDark(context)
                      ? const Color(0xFF482B31)
                      : const Color(0xFFFFE9EA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: AppColors.error,
                  size: 19,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Delete Patient'.tr,
                style: TextStyle(
                  color: _textPrimary(context),
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: Text(
            '${'Are you sure you want to delete'.tr} ${patient.name}?\n\n${'This action cannot be undone.'.tr}',
            style: TextStyle(
              color: _textSecondary(context),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text('Cancel'.tr),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _patients.remove(patient);
                });

                Navigator.pop(dialogContext);

                _showToast('Patient deleted successfully.', AppColors.success);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: Text('Delete Patient'.tr),
            ),
          ],
        );
      },
    );
  }

  // --------------------------------------------------
  // TOAST
  // --------------------------------------------------

  void _showToast(String message, Color background) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: background,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
  }

  // --------------------------------------------------
  // CARD DECORATION
  // --------------------------------------------------

  BoxDecoration _cardDecoration(BuildContext context) {
    return BoxDecoration(
      color: _surface(context),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _border(context), width: 1),
    );
  }
}

// --------------------------------------------------
// PATIENT MODEL
// --------------------------------------------------

class _Patient {
  final String id;

  String name;
  int age;
  String gender;
  String bloodGroup;
  String phone;
  String email;
  String status;

  _Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.bloodGroup,
    required this.phone,
    required this.email,
    required this.status,
  });
}

// --------------------------------------------------
// STATISTICS MODEL
// --------------------------------------------------

class _PatientStat {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color background;

  const _PatientStat({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.background,
  });
}

// --------------------------------------------------
// STATUS BADGE
// --------------------------------------------------

class _PatientStatus extends StatelessWidget {
  final String status;

  const _PatientStatus({required this.status});

  @override
  Widget build(BuildContext context) {
    final active = status == 'Active';

    final color = active ? AppColors.success : AppColors.warning;

    final background = active
        ? (Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1B3D32)
              : const Color(0xFFE8F5ED))
        : (Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF453821)
              : const Color(0xFFFFF4E2));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            active ? Icons.check_circle_outline : Icons.pause_circle_outline,
            color: color,
            size: 13,
          ),
          const SizedBox(width: 5),
          Text(
            status.tr,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// ACTION ICON
// --------------------------------------------------

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? color;

  const _ActionIcon({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(
        icon,
        size: 17,
        color:
            color ??
            (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
      ),
      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
      padding: EdgeInsets.zero,
    );
  }
}
