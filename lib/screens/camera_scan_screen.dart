import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/food_item.dart';
import '../services/food_analyzer_service.dart';
import '../services/permission_service.dart';
import '../state/nutrition_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/add_meal_sheet.dart';

class CameraScanScreen extends StatefulWidget {
  final NutritionController controller;

  const CameraScanScreen({super.key, required this.controller});

  @override
  State<CameraScanScreen> createState() => _CameraScanScreenState();
}

class _CameraScanScreenState extends State<CameraScanScreen> {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;
  bool _flashOn = false;
  PermissionStatus _cameraPermission = PermissionStatus.denied;
  bool _initializing = true;
  bool _analyzing = false;
  String? _capturedPath;
  ImageAnalysisResult? _analysis;
  final TextEditingController _barcodeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initCameraFlow();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _barcodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _initCameraFlow() async {
    setState(() => _initializing = true);
    var status = await Permission.camera.status;
    if (status.isDenied) {
      status = await PermissionService.requestCamera();
    }

    if (!status.isGranted) {
      if (mounted) {
        setState(() {
          _cameraPermission = status;
          _initializing = false;
        });
      }
      return;
    }

    _cameraPermission = status;
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        await _startCamera(_cameras[_selectedCameraIndex]);
      }
    } catch (_) {
      // في حال عدم توفر كاميرا فعلية على المحاكي
    }
    if (mounted) setState(() => _initializing = false);
  }

  Future<void> _startCamera(CameraDescription description) async {
    await _cameraController?.dispose();
    final controller = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
    );
    _cameraController = controller;
    await controller.initialize();
    if (mounted) setState(() {});
  }

  Future<void> _captureAndAnalyze() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    setState(() => _analyzing = true);
    try {
      final file = await _cameraController!.takePicture();
      final result = await FoodAnalyzerService.analyzeFoodImage(file.path);
      if (mounted) {
        setState(() {
          _capturedPath = file.path;
          _analysis = result;
          _analyzing = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    final perm = await PermissionService.requestPhotos();
    if (!perm.isGranted && !perm.isLimited) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('يرجى منح صلاحية الوصول إلى الصور من الإعدادات.'),
          ),
        );
      }
      return;
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() => _analyzing = true);
    final result = await FoodAnalyzerService.analyzeFoodImage(picked.path);
    if (mounted) {
      setState(() {
        _capturedPath = picked.path;
        _analysis = result;
        _analyzing = false;
      });
    }
  }

  Future<void> _lookupBarcodeDialog() async {
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('بحث بالباركود الغذائي'),
        content: TextField(
          controller: _barcodeCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'مثال: 3017620422003',
            labelText: 'رقم الباركود',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, _barcodeCtrl.text),
            child: const Text('بحث'),
          ),
        ],
      ),
    );

    if (code == null || code.trim().isEmpty) return;
    setState(() => _analyzing = true);
    final item = await FoodAnalyzerService.lookupBarcode(code);
    setState(() => _analyzing = false);

    if (!mounted) return;
    if (item == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لم يتم العثور على المنتج أو لا يوجد اتصال بالإنترنت.'),
        ),
      );
      return;
    }

    _openAddSheet(item);
  }

  void _openAddSheet(FoodItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddMealSheet(
        food: item,
        controller: widget.controller,
        imagePath: _capturedPath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مسح الوجبة بالكاميرا'),
        actions: [
          IconButton(
            tooltip: 'بحث بالباركود',
            onPressed: _lookupBarcodeDialog,
            icon: const Icon(Icons.qr_code_scanner_rounded),
          ),
        ],
      ),
      body: _initializing
          ? const Center(child: CircularProgressIndicator())
          : !_cameraPermission.isGranted
              ? _PermissionRequiredView(
                  permanentlyDenied: _cameraPermission.isPermanentlyDenied,
                  onRequest: _initCameraFlow,
                  onPickGallery: _pickFromGallery,
                )
              : _capturedPath != null && _analysis != null
                  ? _AnalysisResultView(
                      imagePath: _capturedPath!,
                      analysis: _analysis!,
                      onRetake: () => setState(() {
                        _capturedPath = null;
                        _analysis = null;
                      }),
                      onSelectFood: _openAddSheet,
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(26),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (_cameraController != null &&
                                      _cameraController!.value.isInitialized)
                                    CameraPreview(_cameraController!)
                                  else
                                    Container(
                                      color: AppColors.deepEmerald,
                                      child: const Center(
                                        child: Text(
                                          'الكاميرا قيد التهيئة أو غير متاحة
يمكنك اختيار صورة من المعرض',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  // إطار توجيهي أنيق
                                  Center(
                                    child: Container(
                                      width: 240,
                                      height: 240,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(24),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
                                          width: 2.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_analyzing)
                                    Container(
                                      color: Colors.black45,
                                      child: const Center(
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              IconButton.filledTonal(
                                onPressed: _pickFromGallery,
                                icon: const Icon(Icons.photo_library_rounded),
                                tooltip: 'المعرض',
                              ),
                              GestureDetector(
                                onTap: _analyzing ? null : _captureAndAnalyze,
                                child: Container(
                                  width: 74,
                                  height: 74,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primaryGreen,
                                    border: Border.all(
                                      color: AppColors.mintChip,
                                      width: 5,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                ),
                              ),
                              IconButton.filledTonal(
                                onPressed: () async {
                                  if (_cameraController == null) return;
                                  _flashOn = !_flashOn;
                                  await _cameraController!.setFlashMode(
                                    _flashOn ? FlashMode.torch : FlashMode.off,
                                  );
                                  setState(() {});
                                },
                                icon: Icon(
                                  _flashOn
                                      ? Icons.flash_on_rounded
                                      : Icons.flash_off_rounded,
                                ),
                                tooltip: 'الفلاش',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
    );
  }
}

class _PermissionRequiredView extends StatelessWidget {
  final bool permanentlyDenied;
  final VoidCallback onRequest;
  final VoidCallback onPickGallery;

  const _PermissionRequiredView({
    required this.permanentlyDenied,
    required this.onRequest,
    required this.onPickGallery,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                color: AppColors.mintChip,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt_outlined,
                size: 48,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'صلاحية الكاميرا مطلوبة',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.deepEmerald,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'لتصوير وجباتك وحساب السعرات الحرارية والدهون تلقائياً، يرجى السماح للتطبيق بالوصول إلى الكاميرا.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, height: 1.5),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: permanentlyDenied
                  ? PermissionService.openSettings
                  : onRequest,
              icon: const Icon(Icons.lock_open_rounded),
              label: Text(
                permanentlyDenied
                    ? 'فتح إعدادات الصلاحيات'
                    : 'منح صلاحية الكاميرا',
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onPickGallery,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('أو اختر صورة من المعرض'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalysisResultView extends StatelessWidget {
  final String imagePath;
  final ImageAnalysisResult analysis;
  final VoidCallback onRetake;
  final void Function(FoodItem) onSelectFood;

  const _AnalysisResultView({
    required this.imagePath,
    required this.analysis,
    required this.onRetake,
    required this.onSelectFood,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.file(
            File(imagePath),
            height: 210,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 14),
        Card(
          color: AppColors.mintSurface,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  analysis.dominantProfile,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.deepEmerald,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  analysis.visualHintAr,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'الأصناف المقترحة لحساب السعرات والدهون:',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15.5,
            color: AppColors.deepEmerald,
          ),
        ),
        const SizedBox(height: 10),
        ...analysis.suggestedFoods.map(
          (f) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(
                f.nameAr,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${f.caloriesPer100g.round()} سعرة • دهون ${f.fatPer100g} جم (لكل 100 جم)',
              ),
              trailing: const Icon(
                Icons.add_circle_outline,
                color: AppColors.primaryGreen,
              ),
              onTap: () => onSelectFood(f),
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onRetake,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('التقاط صورة جديدة'),
        ),
      ],
    );
  }
}
