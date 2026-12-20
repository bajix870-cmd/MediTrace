import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  final List<_Device> _devices = [
    _Device(
      name: 'MediTrace RFID Hub 01',
      id: 'MT-ESP32-001',
      type: 'ESP32 Controller',
      status: 'Connected',
      readerStatus: 'Ready',
      location: 'Main Pharmacy',
      lastConnected: 'Dec 18, 2026 · 02:40 PM',
      signal: 92,
      battery: 100,
    ),
    _Device(
      name: 'MediTrace RFID Hub 02',
      id: 'MT-ESP32-002',
      type: 'ESP32 Controller',
      status: 'Disconnected',
      readerStatus: 'Offline',
      location: 'Emergency Department',
      lastConnected: 'Dec 17, 2026 · 09:15 AM',
      signal: 0,
      battery: 78,
    ),
  ];

  String _selectedFilter = 'All';

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _canvas => _isDark ? AppColors.darkCanvas : AppColors.canvas;
  Color get _surface => _isDark ? AppColors.darkSurface : AppColors.surface;
  Color get _subtle => _isDark ? AppColors.darkSubtle : AppColors.subtle;
  Color get _border => _isDark ? AppColors.darkBorder : AppColors.border;
  Color get _textPrimary =>
      _isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get _textSecondary =>
      _isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
  Color get _brand => _isDark ? AppColors.teal : AppColors.navy;
  Color get _brandTint => _isDark ? AppColors.darkTealTint : AppColors.tealTint;

  int get _connectedCount =>
      _devices.where((device) => device.status == 'Connected').length;

  int get _disconnectedCount =>
      _devices.where((device) => device.status == 'Disconnected').length;

  List<_Device> get _filteredDevices {
    if (_selectedFilter == 'All') return _devices;

    return _devices
        .where((device) => device.status == _selectedFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildStatistics(),
          const SizedBox(height: 28),
          _buildDeviceSection(),
          const SizedBox(height: 24),
          _buildConnectionInformation(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;

        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Devices',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Monitor and manage connected RFID devices.',
              style: TextStyle(fontSize: 13, color: _textSecondary),
            ),
          ],
        );

        final actions = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _refreshDevices,
              icon: const Icon(Icons.refresh, size: 17),
              label: const Text('Refresh'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _brand,
                side: BorderSide(color: _border),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: _showAddDeviceDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Device'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ],
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, const SizedBox(height: 16), actions],
          );
        }

        return Row(
          children: [
            Expanded(child: title),
            actions,
          ],
        );
      },
    );
  }

  Widget _buildStatistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 650;
        final width = compact
            ? constraints.maxWidth
            : (constraints.maxWidth - 24) / 3;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: width,
              child: _buildStatCard(
                title: 'Total Devices',
                subtitle: 'Registered in system',
                value: '${_devices.length}',
                icon: Icons.devices_outlined,
                color: _brand,
              ),
            ),
            SizedBox(
              width: width,
              child: _buildStatCard(
                title: 'Connected',
                subtitle: 'Currently online',
                value: '$_connectedCount',
                icon: Icons.wifi,
                color: AppColors.success,
              ),
            ),
            SizedBox(
              width: width,
              child: _buildStatCard(
                title: 'Disconnected',
                subtitle: 'Currently offline',
                value: '$_disconnectedCount',
                icon: Icons.wifi_off,
                color: AppColors.error,
              ),
            ),
          ],
        );
      },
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
                  title,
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
                  subtitle,
                  style: TextStyle(fontSize: 10, color: _textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceSection() {
    final devices = _filteredDevices;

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
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 480;

              final heading = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Registered Devices',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${devices.length} device${devices.length == 1 ? '' : 's'} displayed',
                    style: TextStyle(fontSize: 12, color: _textSecondary),
                  ),
                ],
              );

              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading,
                    const SizedBox(height: 12),
                    _buildFilter(),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: heading),
                  _buildFilter(),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          if (devices.isEmpty)
            _buildEmptyState()
          else
            ...devices.map(_buildDeviceCard),
        ],
      ),
    );
  }

  Widget _buildFilter() {
    return PopupMenuButton<String>(
      initialValue: _selectedFilter,
      color: _surface,
      onSelected: (value) {
        setState(() => _selectedFilter = value);
      },
      itemBuilder: (context) => [
        _filterItem('All', 'All Devices'),
        _filterItem('Connected', 'Connected'),
        _filterItem('Disconnected', 'Disconnected'),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(AppRadius.medium),
          color: _canvas,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.filter_list, size: 17, color: _textSecondary),
            const SizedBox(width: 6),
            Text(
              _selectedFilter == 'All' ? 'All Devices' : _selectedFilter,
              style: TextStyle(fontSize: 12, color: _textPrimary),
            ),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down, size: 16, color: _textSecondary),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _filterItem(String value, String label) {
    return PopupMenuItem(
      value: value,
      child: Text(label, style: TextStyle(color: _textPrimary)),
    );
  }

  Widget _buildDeviceCard(_Device device) {
    final connected = device.status == 'Connected';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _isDark ? _canvas : _surface,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: _border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 570;

          final deviceInfo = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _brandTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.memory_outlined,
                  color: AppColors.teal,
                  size: 27,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${device.id} · ${device.type}',
                      style: TextStyle(fontSize: 11, color: _textSecondary),
                    ),
                    const SizedBox(height: 8),
                    _buildStatusBadge(device.status),
                  ],
                ),
              ),
            ],
          );

          final actions = Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () => _showDeviceDetails(device),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _brand,
                  side: BorderSide(color: _border),
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                ),
                child: const Text('Details'),
              ),
              IconButton(
                tooltip: connected ? 'Disconnect' : 'Connect',
                onPressed: () => _toggleConnection(device),
                icon: Icon(
                  connected ? Icons.link_off : Icons.link,
                  color: connected ? AppColors.error : AppColors.success,
                ),
              ),
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (compact) ...[
                deviceInfo,
                const SizedBox(height: 12),
                actions,
              ] else
                Row(
                  children: [
                    Expanded(child: deviceInfo),
                    actions,
                  ],
                ),
              Divider(height: 28, color: _border),
              Wrap(
                spacing: 24,
                runSpacing: 16,
                children: [
                  _buildDeviceMetric(
                    icon: Icons.sensors_outlined,
                    label: 'RFID Reader',
                    value: device.readerStatus,
                    color: connected ? AppColors.success : AppColors.error,
                  ),
                  _buildDeviceMetric(
                    icon: Icons.location_on_outlined,
                    label: 'Location',
                    value: device.location,
                  ),
                  _buildDeviceMetric(
                    icon: Icons.access_time,
                    label: 'Last Connected',
                    value: device.lastConnected,
                  ),
                  _buildDeviceMetric(
                    icon: Icons.battery_full_outlined,
                    label: 'Battery',
                    value: '${device.battery}%',
                    color: _batteryColor(device.battery),
                  ),
                ],
              ),
              if (connected) ...[
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      'Signal Strength',
                      style: TextStyle(fontSize: 11, color: _textSecondary),
                    ),
                    const Spacer(),
                    Text(
                      '${device.signal}%',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (device.signal.clamp(0, 100)) / 100,
                    minHeight: 6,
                    backgroundColor: _subtle,
                    color: _signalColor(device.signal),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final connected = status == 'Connected';
    final color = connected ? AppColors.success : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            connected ? Icons.check_circle : Icons.cancel,
            size: 13,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            status,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceMetric({
    required IconData icon,
    required String label,
    required String value,
    Color? color,
  }) {
    return SizedBox(
      width: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color ?? _textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 10, color: _textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color ?? _textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionInformation() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _brandTint,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.teal, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Device Integration',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _brand,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Device connection controls are currently simulated. '
                  'Live ESP32 communication, RFID scanning and BLE '
                  'connectivity will be implemented during hardware integration.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: _textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.devices_other,
              size: 42,
              color: _textSecondary.withValues(alpha: 0.65),
            ),
            const SizedBox(height: 12),
            Text(
              'No devices found',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Add a device or change the selected filter.',
              style: TextStyle(fontSize: 12, color: _textSecondary),
            ),
            const SizedBox(height: 14),
            TextButton(
              onPressed: () => setState(() => _selectedFilter = 'All'),
              child: const Text('Show all devices'),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleConnection(_Device device) {
    setState(() {
      if (device.status == 'Connected') {
        device.status = 'Disconnected';
        device.readerStatus = 'Offline';
        device.signal = 0;
      } else {
        device.status = 'Connected';
        device.readerStatus = 'Ready';
        device.signal = 85;
        device.lastConnected = 'Just now';
      }
    });

    _showMessage(
      device.status == 'Connected'
          ? '${device.name} connected (simulation).'
          : '${device.name} disconnected (simulation).',
    );
  }

  void _refreshDevices() {
    setState(() {});
    _showMessage('Device list refreshed.');
  }

  void _showDeviceDetails(_Device device) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.large),
            side: BorderSide(color: _border),
          ),
          title: Text(
            'Device Details',
            style: TextStyle(fontWeight: FontWeight.w700, color: _textPrimary),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusBadge(device.status),
                  const SizedBox(height: 18),
                  _detailRow('Device Name', device.name),
                  _detailRow('Device ID', device.id),
                  _detailRow('Type', device.type),
                  _detailRow('RFID Reader', device.readerStatus),
                  _detailRow('Location', device.location),
                  _detailRow('Last Connected', device.lastConnected),
                  _detailRow('Signal', '${device.signal}%'),
                  _detailRow('Battery', '${device.battery}%'),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: TextStyle(fontSize: 11, color: _textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDeviceDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final idController = TextEditingController();
    final locationController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.large),
            side: BorderSide(color: _border),
          ),
          title: Text(
            'Add New Device',
            style: TextStyle(fontWeight: FontWeight.w700, color: _textPrimary),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _dialogField(
                      nameController,
                      'Device Name',
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter the device name.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _dialogField(
                      idController,
                      'Device ID',
                      validator: (value) {
                        final id = value?.trim() ?? '';

                        if (id.isEmpty) return 'Enter the device ID.';

                        final duplicate = _devices.any(
                          (device) =>
                              device.id.toLowerCase() == id.toLowerCase(),
                        );

                        if (duplicate) return 'This Device ID already exists.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _dialogField(
                      locationController,
                      'Location',
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter the device location.';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;

                setState(() {
                  _devices.add(
                    _Device(
                      name: nameController.text.trim(),
                      id: idController.text.trim(),
                      type: 'ESP32 Controller',
                      status: 'Disconnected',
                      readerStatus: 'Offline',
                      location: locationController.text.trim(),
                      lastConnected: 'Never',
                      signal: 0,
                      battery: 100,
                    ),
                  );
                });

                Navigator.pop(dialogContext);
                _showMessage('Device added successfully.');
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
              ),
              child: const Text('Add Device'),
            ),
          ],
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      idController.dispose();
      locationController.dispose();
    });
  }

  Widget _dialogField(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      style: TextStyle(color: _textPrimary, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _textSecondary),
        errorStyle: const TextStyle(fontSize: 11),
        filled: true,
        fillColor: _canvas,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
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

  Color _batteryColor(int battery) {
    if (battery <= 20) return AppColors.error;
    if (battery <= 40) return AppColors.warning;
    return AppColors.success;
  }

  Color _signalColor(int signal) {
    if (signal < 30) return AppColors.error;
    if (signal < 60) return AppColors.warning;
    return AppColors.teal;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }
}

class _Device {
  final String name;
  final String id;
  final String type;
  String status;
  String readerStatus;
  final String location;
  String lastConnected;
  int signal;
  final int battery;

  _Device({
    required this.name,
    required this.id,
    required this.type,
    required this.status,
    required this.readerStatus,
    required this.location,
    required this.lastConnected,
    required this.signal,
    required this.battery,
  });
}
