import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:healthcare_club/core/theme/app_colors.dart';
import 'package:healthcare_club/providers/app_provider.dart';
import 'package:healthcare_club/models/vital_model.dart';
import 'package:healthcare_club/core/utils/app_constants.dart';

class VitalsScreen extends StatefulWidget {
  const VitalsScreen({super.key});

  @override
  State<VitalsScreen> createState() => _VitalsScreenState();
}

class _VitalsScreenState extends State<VitalsScreen> {
  String _selectedType = AppConstants.vitalBloodPressure;

  final _vitalTypes = [
    (AppConstants.vitalBloodPressure, Icons.favorite_rounded,
        AppColors.vitalsBloodPressure),
    (AppConstants.vitalBloodSugar, Icons.water_drop_rounded,
        AppColors.vitalsBloodSugar),
    (AppConstants.vitalTemperature, Icons.thermostat_rounded,
        AppColors.vitalsTemperature),
    (AppConstants.vitalWeight, Icons.monitor_weight_rounded,
        AppColors.vitalsWeight),
    (AppConstants.vitalSpO2, Icons.air_rounded, AppColors.info),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final filtered = provider.vitals
        .where((v) => v.type == _selectedType)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Health Vitals')),
      body: Column(
        children: [
          // Type selector chips
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: _vitalTypes.map((vt) {
                final selected = _selectedType == vt.$1;
                return GestureDetector(
                  onTap: () => setState(() => _selectedType = vt.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? vt.$3 : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? vt.$3 : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(vt.$2,
                            color: selected ? Colors.white : vt.$3, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          vt.$1,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Latest reading card
          if (filtered.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: _LatestVitalCard(
                vital: filtered.first,
                color: _colorFor(_selectedType),
                icon: _iconFor(_selectedType),
              ),
            ),
          ],

          // History list
          Expanded(
            child: filtered.isEmpty
                ? _emptyState(context)
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _VitalEntry(
                      vital: filtered[i],
                      color: _colorFor(_selectedType),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Log Reading'),
      ),
    );
  }

  Color _colorFor(String type) {
    for (final vt in _vitalTypes) {
      if (vt.$1 == type) return vt.$3;
    }
    return AppColors.primary;
  }

  IconData _iconFor(String type) {
    for (final vt in _vitalTypes) {
      if (vt.$1 == type) return vt.$2;
    }
    return Icons.monitor_heart_rounded;
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_iconFor(_selectedType),
              color: AppColors.textHint, size: 64),
          const SizedBox(height: 16),
          Text(
            'No $_selectedType readings yet',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the button below to log your first reading',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => _AddVitalDialog(
        type: _selectedType,
        unit: AppConstants.vitalUnits[_selectedType] ?? '',
      ),
    );
  }
}

class _LatestVitalCard extends StatelessWidget {
  final VitalEntry vital;
  final Color color;
  final IconData icon;

  const _LatestVitalCard(
      {required this.vital, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white70, size: 20),
              const SizedBox(width: 8),
              Text(
                vital.type,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              const Text(
                'Latest',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: Colors.white60,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                vital.value,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 42,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  vital.unit,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('dd MMM yyyy, hh:mm a').format(vital.timestamp),
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

class _VitalEntry extends StatelessWidget {
  final VitalEntry vital;
  final Color color;
  const _VitalEntry({required this.vital, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${vital.value} ${vital.unit}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (vital.notes != null)
                  Text(
                    vital.notes!,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            DateFormat('dd MMM\nhh:mm a').format(vital.timestamp),
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddVitalDialog extends StatefulWidget {
  final String type;
  final String unit;
  const _AddVitalDialog({required this.type, required this.unit});

  @override
  State<_AddVitalDialog> createState() => _AddVitalDialogState();
}

class _AddVitalDialogState extends State<_AddVitalDialog> {
  final _valueCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _valueCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String get _hintText {
    switch (widget.type) {
      case 'Blood Pressure':
        return 'e.g. 120/80';
      case 'Blood Sugar':
        return 'e.g. 95';
      case 'Temperature':
        return 'e.g. 98.6';
      case 'Weight':
        return 'e.g. 72.5';
      case 'SpO2':
        return 'e.g. 98';
      default:
        return 'Enter value';
    }
  }

  Future<void> _save() async {
    if (_valueCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please enter a value')));
      return;
    }
    setState(() => _saving = true);
    final vital = VitalEntry(
      type: widget.type,
      value: _valueCtrl.text.trim(),
      unit: widget.unit,
      notes:
          _notesCtrl.text.trim().isNotEmpty ? _notesCtrl.text.trim() : null,
    );
    await context.read<AppProvider>().addVital(vital);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Log ${widget.type}',
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _valueCtrl,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              hintText: _hintText,
              suffixText: widget.unit,
              suffixStyle: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesCtrl,
            decoration:
                const InputDecoration(hintText: 'Notes (optional)'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Save'),
        ),
      ],
    );
  }
}
