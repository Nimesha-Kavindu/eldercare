import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/medication_model.dart';
import '../providers/medication_provider.dart';
import '../widgets/big_action_button.dart';

/// Simple local caregiver form for adding or editing a medication, including
/// camera/gallery pill photo capture and trilingual visual descriptions.
class AddEditMedicationScreen extends StatefulWidget {
  final MedicationModel? existingMedication;

  const AddEditMedicationScreen({super.key, this.existingMedication});

  @override
  State<AddEditMedicationScreen> createState() =>
      _AddEditMedicationScreenState();
}

class _AddEditMedicationScreenState extends State<AddEditMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late TextEditingController _nameCtrl;
  late TextEditingController _descSiCtrl;
  late TextEditingController _descTaCtrl;
  late TextEditingController _descEnCtrl;
  late TextEditingController _dosageCtrl;
  late TextEditingController _stockCtrl;

  String _mealTiming = AppConstants.mealAfter;
  List<String> _scheduleTimes = ['08:00'];
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    final med = widget.existingMedication;
    _nameCtrl = TextEditingController(text: med?.name ?? '');
    _descSiCtrl = TextEditingController(text: med?.visualDescSi ?? '');
    _descTaCtrl = TextEditingController(text: med?.visualDescTa ?? '');
    _descEnCtrl = TextEditingController(text: med?.visualDescEn ?? '');
    _dosageCtrl = TextEditingController(text: med?.dosageText ?? '1 tablet');
    _stockCtrl = TextEditingController(text: (med?.stockCount ?? 30).toString());
    _mealTiming = med?.mealTiming ?? AppConstants.mealAfter;
    _scheduleTimes = List<String>.from(med?.scheduleTimes ?? ['08:00']);
    _imagePath = med?.pillImageUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descSiCtrl.dispose();
    _descTaCtrl.dispose();
    _descEnCtrl.dispose();
    _dosageCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    HapticFeedback.heavyImpact();
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        setState(() => _imagePath = picked.path);
      }
    } catch (e) {
      debugPrint('ImagePicker error: $e');
    }
  }

  Future<void> _addTimeSlot() async {
    HapticFeedback.heavyImpact();
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked == null) return;
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    if (!_scheduleTimes.contains(formatted)) {
      setState(() {
        _scheduleTimes.add(formatted);
        _scheduleTimes.sort();
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_scheduleTimes.isEmpty) {
      _scheduleTimes.add('08:00');
    }

    final provider = context.read<MedicationProvider>();
    final stock = int.tryParse(_stockCtrl.text.trim()) ?? 30;

    final med = MedicationModel(
      id: widget.existingMedication?.id ?? const Uuid().v4(),
      seniorId: provider.seniorId,
      name: _nameCtrl.text.trim(),
      visualDescSi: _descSiCtrl.text.trim(),
      visualDescTa: _descTaCtrl.text.trim(),
      visualDescEn: _descEnCtrl.text.trim(),
      pillImageUrl: _imagePath,
      dosageText: _dosageCtrl.text.trim(),
      mealTiming: _mealTiming,
      scheduleTimes: _scheduleTimes,
      stockCount: stock,
      refillThreshold: _scheduleTimes.length * AppConstants.lowStockDaysThreshold,
    );

    await provider.saveMedication(med);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicationProvider>();
    final isEditing = widget.existingMedication != null;

    return Scaffold(
      backgroundColor: AppTheme.backgroundCream,
      appBar: AppBar(
        title: Text(provider.tr('add_medicine')),
        actions: [
          if (isEditing)
            IconButton(
              tooltip: provider.tr('delete_medicine'),
              onPressed: () async {
                HapticFeedback.heavyImpact();
                await provider.deleteMedication(widget.existingMedication!.id);
                if (!context.mounted) return;
                Navigator.of(context).pop();
              },
              icon: const Icon(
                Icons.delete_rounded,
                color: AppTheme.alertRed,
                size: 30,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              // Pill Photo Picker Preview
              Center(
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceWhite,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppTheme.emeraldGreen, width: 2.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _buildPhotoPreview(),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_rounded, size: 26),
                      label: Text(
                        provider.tr('take_photo'),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_rounded, size: 26),
                      label: Text(
                        provider.tr('pick_gallery'),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Medicine Name
              TextFormField(
                controller: _nameCtrl,
                style: const TextStyle(fontSize: 22),
                decoration: InputDecoration(
                  labelText: provider.tr('med_name_label'),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Visual Descriptions (Trilingual)
              TextFormField(
                controller: _descSiCtrl,
                style: const TextStyle(fontSize: 22),
                decoration: InputDecoration(
                  labelText: provider.tr('visual_desc_si_label'),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descTaCtrl,
                style: const TextStyle(fontSize: 22),
                decoration: InputDecoration(
                  labelText: provider.tr('visual_desc_ta_label'),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descEnCtrl,
                style: const TextStyle(fontSize: 22),
                decoration: InputDecoration(
                  labelText: provider.tr('visual_desc_en_label'),
                ),
              ),
              const SizedBox(height: 16),

              // Dosage & Stock Count
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _dosageCtrl,
                      style: const TextStyle(fontSize: 22),
                      decoration: InputDecoration(
                        labelText: provider.tr('dosage_label'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _stockCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 22),
                      decoration: InputDecoration(
                        labelText: provider.tr('stock_label'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Meal Timing Selector
              Text(
                provider.tr('meal_timing_label'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final timing in [
                    AppConstants.mealBefore,
                    AppConstants.mealAfter,
                    AppConstants.mealWith,
                  ])
                    ChoiceChip(
                      label: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: Text(
                          provider.tr(timing),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: _mealTiming == timing
                                ? Colors.white
                                : AppTheme.textCharcoal,
                          ),
                        ),
                      ),
                      selected: _mealTiming == timing,
                      selectedColor: AppTheme.emeraldGreen,
                      backgroundColor: AppTheme.surfaceWhite,
                      onSelected: (_) {
                        HapticFeedback.heavyImpact();
                        setState(() => _mealTiming = timing);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // Schedule Times
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    provider.tr('schedule_times_label'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  IconButton(
                    onPressed: _addTimeSlot,
                    icon: const Icon(
                      Icons.add_alarm_rounded,
                      size: 34,
                      color: AppTheme.emeraldGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final time in _scheduleTimes)
                    Chip(
                      backgroundColor: AppTheme.calmBlueLight,
                      label: Text(
                        time,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.calmBlue,
                        ),
                      ),
                      deleteIcon: const Icon(Icons.close_rounded, size: 24),
                      onDeleted: _scheduleTimes.length > 1
                          ? () {
                              HapticFeedback.heavyImpact();
                              setState(() => _scheduleTimes.remove(time));
                            }
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 28),

              // Save Button
              BigActionButton(
                label: provider.tr('save_medicine'),
                icon: Icons.save_rounded,
                backgroundColor: AppTheme.emeraldGreen,
                onPressed: _save,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoPreview() {
    if (_imagePath != null && _imagePath!.isNotEmpty) {
      if (_imagePath!.startsWith('http')) {
        return Image.network(_imagePath!, fit: BoxFit.cover);
      }
      if (!kIsWeb) {
        return Image.file(File(_imagePath!), fit: BoxFit.cover);
      }
    }
    return const Center(
      child: Icon(
        Icons.medication_rounded,
        size: 72,
        color: AppTheme.emeraldGreen,
      ),
    );
  }
}
