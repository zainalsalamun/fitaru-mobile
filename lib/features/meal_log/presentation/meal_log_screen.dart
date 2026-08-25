import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/providers/app_state_provider.dart';
import '../../../core/network/supabase_service.dart';
import '../../../core/models/tracking_models.dart';
import '../../../core/services/ai_food_service.dart';

class MealLogScreen extends ConsumerStatefulWidget {
  const MealLogScreen({super.key});

  @override
  ConsumerState<MealLogScreen> createState() => _MealLogScreenState();
}

class _MealLogScreenState extends ConsumerState<MealLogScreen> {
  String _selectedMealTime = 'lunch';
  String _selectedPortion = 'medium';
  final _foodNameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isLoading = false;

  // AI Vision Analysis
  bool _isAnalyzingAi = false;
  AiFoodAnalysisResult? _aiResult;

  // Food Search & Selection
  Timer? _debounceTimer;
  List<FoodItemModel> _searchResults = [];
  bool _isSearching = false;
  FoodItemModel? _selectedFoodItem;

  // Image Upload
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;
  Uint8List? _imageBytes;

  final List<Map<String, String>> _mealTimes = [
    {'id': 'breakfast', 'label': 'Sarapan'},
    {'id': 'lunch', 'label': 'Siang'},
    {'id': 'dinner', 'label': 'Malam'},
    {'id': 'snack', 'label': 'Camilan'},
  ];

  final List<Map<String, String>> _portions = [
    {'id': 'small', 'label': 'Kecil', 'desc': 'Setengah porsi biasa'},
    {'id': 'medium', 'label': 'Sedang', 'desc': 'Porsi standar normal'},
    {'id': 'large', 'label': 'Besar', 'desc': 'Porsi ekstra / double'},
  ];

  final List<String> _quickFoodSuggestions = [
    'Nasi Ayam',
    'Bakso',
    'Gado-Gado',
    'Soto Ayam',
    'Telur Rebus',
    'Kopi Susu',
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialPopularFoods();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _foodNameController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialPopularFoods() async {
    final popular = await SupabaseService.instance.fetchPopularFoodItems();
    if (mounted && popular.isNotEmpty) {
      setState(() {
        _searchResults = popular;
      });
    }
  }

  void _onFoodNameChanged(String query) {
    _debounceTimer?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _isSearching = false;
        _selectedFoodItem = null;
      });
      _loadInitialPopularFoods();
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      setState(() => _isSearching = true);
      final results = await SupabaseService.instance.searchFoodItems(query);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    });
  }

  void _selectFoodItem(FoodItemModel item) {
    setState(() {
      _selectedFoodItem = item;
      _foodNameController.text = item.name;
      _searchResults = [];
      _updateCaloriesForPortion(_selectedPortion);
    });
  }

  void _updateCaloriesForPortion(String portion) {
    if (_selectedFoodItem != null && _selectedFoodItem!.caloriesPerPortion > 0) {
      final base = _selectedFoodItem!.caloriesPerPortion;
      int calculated = base;
      if (portion == 'small') {
        calculated = (base * 0.75).round();
      } else if (portion == 'large') {
        calculated = (base * 1.4).round();
      }
      _caloriesController.text = calculated.toString();
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );

      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _selectedImage = picked;
          _imageBytes = bytes;
          _aiResult = null;
        });
      }
    } catch (e) {
      print('Error picking image: $e');
    }
  }

  Future<void> _analyzePhotoWithAi() async {
    if (_imageBytes == null) return;

    setState(() => _isAnalyzingAi = true);

    try {
      final result = await AiFoodService.instance.analyzeFoodImage(_imageBytes!);
      if (mounted) {
        setState(() {
          _aiResult = result;
          _foodNameController.text = result.foodName;
          _selectedPortion = result.portion;
          _caloriesController.text = result.calories.toString();
          _selectedFoodItem = FoodItemModel(
            id: 'ai-gen',
            name: result.foodName,
            caloriesPerPortion: result.calories,
            proteinG: result.proteinG,
            carbsG: result.carbsG,
            fatG: result.fatG,
          );
          _searchResults = [];
          _isAnalyzingAi = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✨ Berhasil dianalisis AI: ${result.foodName}'),
            backgroundColor: AppColors.deepTeal,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAnalyzingAi = false);
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: AppColors.bgWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Tambah Foto Makanan', style: AppTypography.cardTitle),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: AppColors.teal),
                title: const Text('Buka Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: AppColors.teal),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _onSave() async {
    final foodName = _foodNameController.text.trim();
    if (foodName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama makanan tidak boleh kosong')),
      );
      return;
    }

    setState(() => _isLoading = true);

    String? photoUrl;
    final user = ref.read(dashboardProvider).user;
    if (_imageBytes != null && user != null) {
      final fileName = 'meals/${user.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      photoUrl = await SupabaseService.instance.uploadImageBytes(
        path: fileName,
        bytes: _imageBytes!,
        contentType: 'image/jpeg',
      );
    }

    await ref.read(dashboardProvider.notifier).addMealLog(
      mealTime: _selectedMealTime,
      foodName: foodName,
      portion: _selectedPortion,
      calories: int.tryParse(_caloriesController.text),
      photoUrl: photoUrl,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tercatat. Makan enak tetap bisa jalan bareng progres.'),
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
        title: Text('Catat Makan', style: AppTypography.cardTitle),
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
              // Photo Picker Card & AI Action
              if (_imageBytes != null) ...[
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 180,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderSoft),
                        image: DecorationImage(
                          image: MemoryImage(_imageBytes!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _selectedImage = null;
                          _imageBytes = null;
                          _aiResult = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // AI Analysis Trigger Button
                InkWell(
                  onTap: _isAnalyzingAi ? null : _analyzePhotoWithAi,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F766E), Color(0xFF14B8A6)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [
                        BoxShadow(color: Color(0x2014B8A6), blurRadius: 8, offset: Offset(0, 3)),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_isAnalyzingAi) ...[
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Sedang Menganalisis Foto...',
                            style: AppTypography.cardTitle.copyWith(fontSize: 14, color: Colors.white),
                          ),
                        ] else ...[
                          const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            '✨ Analisis Foto dengan Gemini AI',
                            style: AppTypography.cardTitle.copyWith(fontSize: 14, color: Colors.white),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // AI Friendly Tip Badge if available
                if (_aiResult != null) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF86EFAC)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.tips_and_updates_outlined, color: AppColors.teal, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Catatan Santai AI Fitaru', style: AppTypography.cardTitle.copyWith(fontSize: 13, color: AppColors.deepTeal)),
                              const SizedBox(height: 2),
                              Text(
                                _aiResult!.friendlyTip,
                                style: AppTypography.bodySmall.copyWith(fontSize: 12, height: 1.3),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ] else ...[
                InkWell(
                  onTap: _showImageSourceDialog,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.bgSoftMint,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.teal.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_a_photo_outlined, color: AppColors.deepTeal, size: 22),
                        const SizedBox(width: 10),
                        Text(
                          'Foto Piring Makanan (Bisa Dianalisis AI ✨)',
                          style: AppTypography.cardTitle.copyWith(fontSize: 14, color: AppColors.deepTeal),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              Text('Waktu Makan', style: AppTypography.cardTitle.copyWith(fontSize: 14)),
              const SizedBox(height: 8),
              Row(
                children: _mealTimes.map((item) {
                  final isSelected = _selectedMealTime == item['id'];
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: InkWell(
                        onTap: () => setState(() => _selectedMealTime = item['id']!),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.teal : AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            item['label']!,
                            style: AppTypography.bodySmall.copyWith(
                              color: isSelected ? Colors.white : AppColors.textSlateGray,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Search & Food Name Input
              CustomTextField(
                label: 'Nama Makanan / Minuman',
                hint: 'Ketik nama makanan (misal: Nasi ayam, Bakso)...',
                controller: _foodNameController,
                onChanged: _onFoodNameChanged,
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.teal),
                suffixIcon: _isSearching
                    ? const Padding(
                        padding: EdgeInsets.all(14.0),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.teal),
                        ),
                      )
                    : null,
              ),

              // Live Search Results Dropdown
              if (_searchResults.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 220),
                  decoration: BoxDecoration(
                    color: AppColors.bgWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.teal.withOpacity(0.4)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x141BAE8C),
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
                      final food = _searchResults[index];
                      return ListTile(
                        dense: true,
                        title: Text(food.name, style: AppTypography.cardTitle.copyWith(fontSize: 14)),
                        subtitle: food.proteinG != null || food.carbsG != null
                            ? Text(
                                'P: ${food.proteinG?.toInt() ?? 0}g • K: ${food.carbsG?.toInt() ?? 0}g • L: ${food.fatG?.toInt() ?? 0}g',
                                style: AppTypography.caption.copyWith(color: AppColors.textSlateGray),
                              )
                            : null,
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.bgSoftMint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '~${food.caloriesPerPortion} kkal',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.deepTeal,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        onTap: () => _selectFoodItem(food),
                      );
                    },
                  ),
                ),
              ],

              // Macro nutrition summary card if food selected
              if (_selectedFoodItem != null &&
                  (_selectedFoodItem!.proteinG != null || _selectedFoodItem!.carbsG != null)) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.bgSoftMint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.teal.withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMacroBadge('Protein', '${_selectedFoodItem!.proteinG?.toInt() ?? 0}g', AppColors.coral),
                      _buildMacroBadge('Karbohidrat', '${_selectedFoodItem!.carbsG?.toInt() ?? 0}g', AppColors.amber),
                      _buildMacroBadge('Lemak', '${_selectedFoodItem!.fatG?.toInt() ?? 0}g', AppColors.softBlue),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickFoodSuggestions.map((suggestion) {
                  return InkWell(
                    onTap: () {
                      _foodNameController.text = suggestion;
                      _onFoodNameChanged(suggestion);
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.borderSoft),
                      ),
                      child: Text(
                        suggestion,
                        style: AppTypography.caption.copyWith(color: AppColors.textCharcoal),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),
              Text('Ukuran Porsi', style: AppTypography.cardTitle.copyWith(fontSize: 14)),
              const SizedBox(height: 8),
              ..._portions.map((p) {
                final isSelected = _selectedPortion == p['id'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: InkWell(
                    onTap: () {
                      setState(() => _selectedPortion = p['id']!);
                      _updateCaloriesForPortion(p['id']!);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.bgSoftMint : AppColors.bgWhite,
                        border: Border.all(
                          color: isSelected ? AppColors.teal : AppColors.borderSoft,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p['label']!, style: AppTypography.cardTitle.copyWith(fontSize: 14)),
                              Text(p['desc']!, style: AppTypography.caption),
                            ],
                          ),
                          Icon(
                            isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            color: isSelected ? AppColors.teal : AppColors.borderMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Estimasi Kalori (Otomatis / Opsional)',
                hint: 'Kalori terhitung otomatis bila memilih dari database / AI',
                controller: _caloriesController,
                keyboardType: TextInputType.number,
                suffixIcon: const Padding(
                  padding: EdgeInsets.all(14.0),
                  child: Text('kkal', style: TextStyle(color: AppColors.textMutedGray)),
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Catatan Tambahan (Opsional)',
                hint: 'Misal: Kuah dipisah, no sugar',
                controller: _notesController,
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Simpan Catatan Makan',
                isLoading: _isLoading,
                onPressed: _onSave,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMacroBadge(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: AppTypography.cardTitle.copyWith(fontSize: 14, color: color)),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.caption.copyWith(fontSize: 11, color: AppColors.textSlateGray)),
      ],
    );
  }
}
