import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rutinin/models/habit.dart';
import 'package:rutinin/providers/habit_provider.dart';
import 'package:rutinin/utils/category_helper.dart';
import 'package:rutinin/widgets/custom_button.dart';

class EditHabitScreen extends StatefulWidget {
  final Habit habit;

  const EditHabitScreen({super.key, required this.habit});

  @override
  State<EditHabitScreen> createState() => _EditHabitScreenState();
}

class _EditHabitScreenState extends State<EditHabitScreen> {
  late TextEditingController _nameController;
  late TextEditingController _targetController;
  late TextEditingController _targetValueController;
  late TextEditingController _unitController;

  String? _nameError;
  String? _targetError;
  String? _targetValueError;
  String? _unitError;

  late bool _isNumericTarget;
  late String _selectedCategory;
  final List<String> _categories = [
    '📚 Belajar',
    '💪 Olahraga',
    '🕌 Ibadah',
    '💧 Kesehatan',
    '🎯 Lainnya',
  ];

  late IconData _selectedIcon;
  final List<IconData> _availableIcons = [
    Icons.book,
    Icons.fitness_center,
    Icons.self_improvement,
    Icons.local_drink,
    Icons.check_circle,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit.name);
    _isNumericTarget = widget.habit.targetValue > 0.0;
    
    if (_isNumericTarget) {
      final valStr = widget.habit.targetValue.toStringAsFixed(0);
      _targetValueController = TextEditingController(text: valStr);
      
      String parsedUnit = 'Gelas';
      final fullText = widget.habit.targetText;
      if (fullText.startsWith(valStr)) {
        parsedUnit = fullText.substring(valStr.length).trim();
      } else {
        final parts = fullText.split(' ');
        if (parts.length > 1) {
          parsedUnit = parts.sublist(1).join(' ');
        }
      }
      _unitController = TextEditingController(text: parsedUnit);
      _targetController = TextEditingController();
    } else {
      _targetValueController = TextEditingController();
      _unitController = TextEditingController();
      _targetController = TextEditingController(text: widget.habit.targetText);
    }

    _selectedCategory = _categories.contains(widget.habit.category)
        ? widget.habit.category
        : '📚 Belajar';
    _selectedIcon = widget.habit.icon ?? Icons.book;

    // Parse reminderTime awal
    TimeOfDay? initialReminder;
    if (widget.habit.reminderTime != null && widget.habit.reminderTime!.contains(':')) {
      final parts = widget.habit.reminderTime!.split(':');
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour != null && minute != null) {
        initialReminder = TimeOfDay(hour: hour, minute: minute);
      }
    }
    _reminderTime = initialReminder;
  }

  TimeOfDay? _reminderTime;

  void _handleSave() {
    final name = _nameController.text.trim();
    final target = _targetController.text.trim();
    final targetValText = _targetValueController.text.trim();
    final unit = _unitController.text.trim();

    setState(() {
      _nameError = name.isEmpty ? 'Nama habit tidak boleh kosong' : null;
      if (_isNumericTarget) {
        _targetValueError = targetValText.isEmpty ? 'Target angka tidak boleh kosong' : null;
        if (_targetValueError == null && double.tryParse(targetValText) == null) {
          _targetValueError = 'Harus berupa angka';
        }
        _unitError = unit.isEmpty ? 'Satuan tidak boleh kosong' : null;
      } else {
        _targetError = target.isEmpty ? 'Target tidak boleh kosong' : null;
      }
    });

    bool isValid = _nameError == null;
    if (_isNumericTarget) {
      isValid = isValid && _targetValueError == null && _unitError == null;
    } else {
      isValid = isValid && _targetError == null;
    }

    if (isValid) {
      final double parsedValue = _isNumericTarget ? (double.tryParse(targetValText) ?? 0.0) : 0.0;
      final String compiledTargetText = _isNumericTarget ? "$targetValText $unit" : target;
      final String? reminderStr = _reminderTime != null
          ? "${_reminderTime!.hour.toString().padLeft(2, '0')}:${_reminderTime!.minute.toString().padLeft(2, '0')}"
          : null;

      final updatedHabit = widget.habit.copyWith(
        name: name,
        category: _selectedCategory,
        targetText: compiledTargetText,
        icon: _selectedIcon,
        targetValue: parsedValue,
        // Reset progress if target has changed dramatically
        currentProgress: parsedValue > 0.0 && widget.habit.currentProgress > parsedValue ? parsedValue : widget.habit.currentProgress,
        reminderTime: reminderStr,
      );

      context.read<HabitProvider>().updateHabit(widget.habit.id, updatedHabit);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perubahan berhasil disimpan'),
          backgroundColor: Colors.teal,
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _targetValueController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Habit'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Card(
              elevation: 4,
              shadowColor: theme.colorScheme.primary.withAlpha(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: theme.colorScheme.outlineVariant.withAlpha(60)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Ubah Detail Habit',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Habit Name Field
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Nama Kebiasaan / Habit',
                        prefixIcon: const Icon(Icons.edit_note_rounded),
                        errorText: _nameError,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Category Section
                    Text(
                      'Kategori',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: _categories.map((category) {
                        final isSelected = _selectedCategory == category;
                        final categoryColor = CategoryHelper.getIconColor(category);
                        final categoryBg = CategoryHelper.getBackgroundColor(category);

                        return ChoiceChip(
                          label: Text(category),
                          selected: isSelected,
                          selectedColor: categoryBg,
                          checkmarkColor: categoryColor,
                          labelStyle: TextStyle(
                            color: isSelected ? categoryColor : theme.colorScheme.onSurfaceVariant,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedCategory = category;
                                _selectedIcon = CategoryHelper.getDefaultIcon(category);
                              });
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Toggle Numeric Target
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Target Kuantitas Numerik?',
                          style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Switch(
                          value: _isNumericTarget,
                          onChanged: (val) {
                            setState(() {
                              _isNumericTarget = val;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Target input fields
                    if (_isNumericTarget) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _targetValueController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Target Angka',
                                prefixIcon: const Icon(Icons.pin_rounded),
                                errorText: _targetValueError,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: _unitController,
                              decoration: InputDecoration(
                                labelText: 'Satuan (misal: Gelas, Menit)',
                                prefixIcon: const Icon(Icons.straighten_rounded),
                                errorText: _unitError,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      TextField(
                        controller: _targetController,
                        decoration: InputDecoration(
                          labelText: 'Target Pencapaian (misal: Pagi Hari, 1 Kali)',
                          prefixIcon: const Icon(Icons.track_changes_rounded),
                          errorText: _targetError,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),

                    // Icon Selector
                    Text(
                      'Pilih Ikon',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: _availableIcons.map((iconData) {
                        final isSelected = _selectedIcon == iconData;
                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedIcon = iconData;
                            });
                          },
                          borderRadius: BorderRadius.circular(24),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? theme.colorScheme.primary.withAlpha(25)
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.outlineVariant.withAlpha(100),
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              iconData,
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                              size: 28,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Waktu Pengingat (Reminder) Selector
                    Text(
                      'Waktu Pengingat (Opsional)',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant.withAlpha(80),
                        ),
                      ),
                      child: InkWell(
                        onTap: () async {
                          final selectedTime = await showTimePicker(
                            context: context,
                            initialTime: _reminderTime ?? TimeOfDay.now(),
                          );
                          if (selectedTime != null) {
                            setState(() {
                              _reminderTime = selectedTime;
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                          child: Row(
                            children: [
                              Icon(
                                Icons.alarm_rounded,
                                color: _reminderTime != null
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  _reminderTime != null
                                      ? 'Mengingatkan pada pukul ${_reminderTime!.format(context)}'
                                      : 'Pilih Waktu Pengingat',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: _reminderTime != null ? FontWeight.bold : FontWeight.normal,
                                    color: _reminderTime != null
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              if (_reminderTime != null)
                                IconButton(
                                  icon: const Icon(Icons.clear_rounded, size: 20),
                                  onPressed: () {
                                    setState(() {
                                      _reminderTime = null;
                                    });
                                  },
                                )
                              else
                                const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Save Button
                    CustomButton(
                      onPressed: _handleSave,
                      text: 'Simpan Perubahan',
                      icon: Icons.save_rounded,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
