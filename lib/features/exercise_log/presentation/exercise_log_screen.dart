import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/providers/app_state_provider.dart';
import '../../../core/network/supabase_service.dart';
import '../../../core/models/tracking_models.dart';

class ExerciseLogScreen extends ConsumerStatefulWidget {
  const ExerciseLogScreen({super.key});

  @override
  ConsumerState<ExerciseLogScreen> createState() => _ExerciseLogScreenState();
}

class _ExerciseLogScreenState extends ConsumerState<ExerciseLogScreen> {
  final _nameController = TextEditingController(text: 'Jalan Santai');
  final _durationController = TextEditingController(text: '20');
  final _caloriesController = TextEditingController(text: '80');
  final _notesController = TextEditingController();
  String _selectedIntensity = 'light';
  bool _isLoading = false;

  // Search & Exercise Items
  Timer? _debounceTimer;
  List<ExerciseItemModel> _searchResults = [];
  bool _isSearching = false;
  ExerciseItemModel? _selectedExerciseItem;

  final List<String> _exerciseQuickList = [
    'Jalan Santai',
    'Jogging',
    'Bersepeda',
    'Senam Rumah',
    'Skipping',
    'Angkat Beban',
    'Yoga',
  ];

  final List<Map<String, String>> _intensities = [
    {'id': 'light', 'label': 'Ringan', 'desc': 'Napas teratur, masih bisa ngobrol santai'},
    {'id': 'medium', 'label': 'Sedang', 'desc': 'Detak jantung naik, sedikit berkeringat'},
    {'id': 'heavy', 'label': 'Berat', 'desc': 'Keringat deras, intensitas tinggi'},
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialPopularExercises();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _nameController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialPopularExercises() async {
    final popular = await SupabaseService.instance.fetchPopularExerciseItems();
    if (mounted && popular.isNotEmpty) {
      setState(() {
        _searchResults = popular;
      });
    }
  }

  void _onExerciseNameChanged(String query) {
    _debounceTimer?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _isSearching = false;
        _selectedExerciseItem = null;
      });
      _loadInitialPopularExercises();
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      setState(() => _isSearching = true);
      final results = await SupabaseService.instance.searchExerciseItems(query);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    });
  }

  void _selectExerciseItem(ExerciseItemModel item) {
    setState(() {
      _selectedExerciseItem = item;
      _nameController.text = item.name;
      _selectedIntensity = item.defaultIntensity;
      _durationController.text = item.defaultDurationMinutes.toString();
      _searchResults = [];
      _recalculateBurnedCalories();
    });
  }

  void _recalculateBurnedCalories() {
    final duration = int.tryParse(_durationController.text) ?? 20;
    if (_selectedExerciseItem != null) {
      final burned = _selectedExerciseItem!.calculateCalories(duration, _selectedIntensity);
      _caloriesController.text = burned.toString();
    } else {
      // Heuristic default: light ~4 kcal/min, medium ~6 kcal/min, heavy ~9 kcal/min
      double rate = 4.0;
      if (_selectedIntensity == 'medium') rate = 6.0;
      if (_selectedIntensity == 'heavy') rate = 9.0;
      final burned = (duration * rate).round();
      _caloriesController.text = burned.toString();
    }
  }

  void _onSave() async {
    final name = _nameController.text.trim();
    final duration = int.tryParse(_durationController.text) ?? 0;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama olahraga tidak boleh kosong')),
      );
      return;
    }

    if (duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Durasi olahraga harus lebih dari 0 menit')),
      );
      return;
    }

    setState(() => _isLoading = true);

    await ref.read(dashboardProvider.notifier).addExerciseLog(
      exerciseName: name,
      durationMinutes: duration,
      intensity: _selectedIntensity,
      caloriesBurned: int.tryParse(_caloriesController.text),
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mantap. Gerak sedikit tetap berarti.'),
          backgroundColor: AppColors.textCharcoal,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgWarmOffWhite,
      appBar: AppBar(
        title: Text('Catat Olahraga', style: AppTypography.cardTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                label: 'Jenis Aktivitas / Olahraga',
                hint: 'Ketik jenis olahraga (misal: Jalan Santai, Jogging)...',
                controller: _nameController,
                onChanged: _onExerciseNameChanged,
                prefixIcon: const Icon(Icons.directions_run_rounded, color: AppColors.coral),
                suffixIcon: _isSearching
                    ? const Padding(
                        padding: EdgeInsets.all(14.0),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.coral),
                        ),
                      )
                    : null,
              ),

              // Live Search Dropdown for Exercises
              if (_searchResults.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  decoration: BoxDecoration(
                    color: AppColors.bgWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.coral.withOpacity(0.4)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14FF725E),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _searchResults.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.borderSoft),
                    itemBuilder: (context, index) {
                      final ex = _searchResults[index];
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.fitness_center_rounded, color: AppColors.coral, size: 20),
                        title: Text(ex.name, style: AppTypography.cardTitle.copyWith(fontSize: 14)),
                        subtitle: Text(
                          'Kategori: ${ex.category} • Standar: ${ex.defaultDurationMinutes} mnt',
                          style: AppTypography.caption.copyWith(color: AppColors.textSlateGray),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0EC),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '~${ex.caloriesPer30Minutes} kkal / 30m',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.coral,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        onTap: () => _selectExerciseItem(ex),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _exerciseQuickList.map((item) {
                  return InkWell(
                    onTap: () {
                      _nameController.text = item;
                      _onExerciseNameChanged(item);
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0EC),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.coral.withOpacity(0.3)),
                      ),
                      child: Text(
                        item,
                        style: AppTypography.caption.copyWith(color: AppColors.coral),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),
              CustomTextField(
                label: 'Durasi Latihan (Menit)',
                hint: 'Misal: 20',
                controller: _durationController,
                keyboardType: TextInputType.number,
                onChanged: (_) => _recalculateBurnedCalories(),
                prefixIcon: const Icon(Icons.timer_outlined, color: AppColors.textMutedGray),
                suffixIcon: const Padding(
                  padding: EdgeInsets.all(14.0),
                  child: Text('menit', style: TextStyle(color: AppColors.textMutedGray)),
                ),
              ),

              const SizedBox(height: 24),
              Text('Intensitas Latihan', style: AppTypography.cardTitle.copyWith(fontSize: 14)),
              const SizedBox(height: 8),
              ..._intensities.map((item) {
                final isSelected = _selectedIntensity == item['id'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: InkWell(
                    onTap: () {
                      setState(() => _selectedIntensity = item['id']!);
                      _recalculateBurnedCalories();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFFFF0EC) : AppColors.bgWhite,
                        border: Border.all(
                          color: isSelected ? AppColors.coral : AppColors.borderSoft,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['label']!, style: AppTypography.cardTitle.copyWith(fontSize: 14)),
                              Text(item['desc']!, style: AppTypography.caption),
                            ],
                          ),
                          Icon(
                            isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            color: isSelected ? AppColors.coral : AppColors.borderMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 16),
              CustomTextField(
                label: 'Estimasi Kalori Terbakar (Otomatis / Opsional)',
                hint: 'Kalori terhitung otomatis sesuai durasi & intensitas',
                controller: _caloriesController,
                keyboardType: TextInputType.number,
                suffixIcon: const Padding(
                  padding: EdgeInsets.all(14.0),
                  child: Text('kkal', style: TextStyle(color: AppColors.textMutedGray)),
                ),
              ),

              const SizedBox(height: 16),
              CustomTextField(
                label: 'Catatan Latihan (Opsional)',
                hint: 'Misal: Jalan kaki keliling komplek sambil dengar musik',
                controller: _notesController,
                maxLines: 2,
              ),

              const SizedBox(height: 32),
              CustomButton(
                text: 'Simpan Catatan Olahraga',
                isLoading: _isLoading,
                onPressed: _onSave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
