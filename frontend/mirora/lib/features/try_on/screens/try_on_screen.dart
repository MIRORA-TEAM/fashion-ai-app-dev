import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../services/tryon_service.dart';
import '../../catalogue/models/product_model.dart';
import '../../catalogue/providers/catalogue_provider.dart';
import '../widgets/ai_stylist_drawer.dart';
import '../widgets/try_on_error_view.dart';

enum TryOnFlowState { idle, generating, error }

class TryOnScreen extends ConsumerStatefulWidget {
  const TryOnScreen({super.key, this.productId});

  final String? productId;

  @override
  ConsumerState<TryOnScreen> createState() => _TryOnScreenState();
}

class _TryOnScreenState extends ConsumerState<TryOnScreen> {
  TryOnFlowState _flowState = TryOnFlowState.idle;
  XFile? _userPhoto;
  Uint8List? _userPhotoBytes;
  XFile? _garmentPhoto; // NEW: garment uploaded by the user
  final ImagePicker _picker = ImagePicker();

  final TryOnService _tryOnService = TryOnService();
  int _requestId = 0; // lets us ignore results after Cancel

  int _selectedOutfitIndex = 0;
  String _fitPreference = 'Regular';
  double _zoomLevel = 1.0;
  bool _fitCover = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1024,
      );
      if (picked != null) {
        setState(() {
          _userPhoto = picked;
          _userPhotoBytes = null;
          _flowState = TryOnFlowState.idle;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not access camera/gallery: $e')),
      );
    }
  }

  // NEW: pick the garment photo
  Future<void> _pickGarmentPhoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1024,
      );
      if (picked != null) {
        setState(() {
          _garmentPhoto = picked;
          _flowState = TryOnFlowState.idle;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not access camera/gallery: $e')),
      );
    }
  }

  Future<void> _pickDemoModel() async {
    try {
      final byteData = await rootBundle.load('assets/person.jpg');
      final bytes = byteData.buffer.asUint8List();
      setState(() {
        _userPhotoBytes = bytes;
        _userPhoto = null;
        _flowState = TryOnFlowState.idle;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Demo fashion model loaded!'),
            backgroundColor: AppColors.goldButton,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error loading demo model: $e');
    }
  }

  Future<void> _simulateDemoResult(Product currentGarment) async {
    setState(() => _flowState = TryOnFlowState.generating);
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;

    Uint8List? demoBytes;
    try {
      final byteData = await rootBundle.load('assets/garment.jpg');
      demoBytes = byteData.buffer.asUint8List();
    } catch (_) {}

    if (!mounted) return;
    setState(() => _flowState = TryOnFlowState.idle);

    final usingOwnGarment = _garmentPhoto != null;
    context.push(
      '/try-on-result',
      extra: {
        'userImagePath': _userPhoto?.path,
        'garmentImageUrl': usingOwnGarment ? null : currentGarment.imageUrl,
        'garmentName': usingOwnGarment ? 'My garment' : currentGarment.name,
        'garmentPrice': usingOwnGarment ? '' : currentGarment.formattedPrice,
        'garmentSize': 'Size M',
        'resultBytes': demoBytes,
      },
    );
  }

  // Downloads a catalogue garment picture from its web link
  Future<Uint8List> _loadGarmentBytes(String imageUrl) async {
    final res = await http.get(Uri.parse(imageUrl));
    if (res.statusCode != 200) {
      throw Exception('Could not download garment image');
    }
    return res.bodyBytes;
  }

  Future<void> _startGeneration(Product currentGarment) async {
    if (_userPhoto == null && _userPhotoBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Please add your photo or load demo model (tap My Model).',
          ),
          action: SnackBarAction(
            label: 'Use Demo',
            textColor: Colors.white,
            onPressed: _pickDemoModel,
          ),
        ),
      );
      return;
    }

    final myRequest = ++_requestId;
    setState(() => _flowState = TryOnFlowState.generating);

    try {
      final personBytes = _userPhotoBytes ?? await _userPhoto!.readAsBytes();

      // CHANGED: use the uploaded garment if there is one, else the catalogue one
      final garmentBytes = _garmentPhoto != null
          ? await _garmentPhoto!.readAsBytes()
          : await _loadGarmentBytes(currentGarment.imageUrl);

      final result = await _tryOnService.generate(
        personBytes: personBytes,
        garmentBytes: garmentBytes,
        fit: _fitPreference,
      );

      // Ignore the result if the user pressed Cancel or left the screen
      if (!mounted || myRequest != _requestId) return;

      setState(() => _flowState = TryOnFlowState.idle);

      final usingOwnGarment = _garmentPhoto != null;
      context.push(
        '/try-on-result',
        extra: {
          'userImagePath': _userPhoto?.path,
          'garmentImageUrl': usingOwnGarment ? null : currentGarment.imageUrl,
          'garmentName': usingOwnGarment ? 'My garment' : currentGarment.name,
          'garmentPrice': usingOwnGarment ? '' : currentGarment.formattedPrice,
          'garmentSize': 'Size M',
          'resultBytes': result,
        },
      );
    } catch (e) {
      debugPrint('TRYON ERROR: $e');
      if (!mounted || myRequest != _requestId) return;
      setState(() => _flowState = TryOnFlowState.error); // shows Frame 4
    }
  }

  void _cancelGeneration() {
    _requestId++; // any running request will be ignored
    setState(() => _flowState = TryOnFlowState.idle);
  }

  void _showModelPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.beige,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Select Model Photo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.auto_awesome, color: AppColors.gold),
                title: const Text('Use Demo Fashion Model'),
                subtitle: const Text(
                  'Pre-loaded model photo for instant testing',
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickDemoModel();
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.gold,
                ),
                title: const Text('Take Photo with Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickPhoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.gold,
                ),
                title: const Text('Upload from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickPhoto(ImageSource.gallery);
                },
              ),
              if (_userPhoto != null || _userPhotoBytes != null)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                  title: const Text('Remove current model photo'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _userPhoto = null;
                      _userPhotoBytes = null;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  // NEW: sheet for "Change Outfit"
  void _showOutfitPicker(int outfitCount) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.beige,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Choose Outfit',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.gold,
                ),
                title: const Text('Upload garment photo'),
                subtitle: const Text(
                  'A clear photo of the clothing item works best',
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickGarmentPhoto(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.gold,
                ),
                title: const Text('Take garment photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickGarmentPhoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.checkroom_outlined,
                  color: AppColors.gold,
                ),
                title: const Text('Next catalogue outfit'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _garmentPhoto = null;
                    _selectedOutfitIndex =
                        (_selectedOutfitIndex + 1) % outfitCount;
                  });
                },
              ),
              if (_garmentPhoto != null)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                  title: const Text('Remove my garment photo'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _garmentPhoto = null);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAdjustFitModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.beige,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final fits = ['Slim', 'Regular', 'Relaxed'];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Adjust Fit Preference',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 14),
                ...fits.map((fit) {
                  final isSelected = _fitPreference == fit;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '$fit Fit',
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: isSelected ? AppColors.gold : AppColors.textDark,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.gold,
                          )
                        : null,
                    onTap: () {
                      setState(() => _fitPreference = fit);
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    // Take 3 outfits for the fitting room carousel
    final outfitCandidates = products.take(3).toList();
    if (outfitCandidates.isEmpty) {
      outfitCandidates.addAll(mockProducts.take(3));
    }
    final currentGarment =
        outfitCandidates[_selectedOutfitIndex % outfitCandidates.length];

    return Scaffold(
      backgroundColor: AppColors.beige,
      // ── Dark Top Navigation Bar (Figma Reference) ───────────────────────
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          color: const Color(0xFF1E1A16), // Dark fitting room header
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    onPressed: () => context.pop(),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'THE Mirora',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 2.0,
                          ),
                        ),
                        Text(
                          'VIRTUAL FITTING ROOM',
                          style: GoogleFonts.dmSans(
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                            color: AppColors.goldOnDark.withValues(alpha: 0.85),
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.undo_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedOutfitIndex = 0;
                        _fitPreference = 'Regular';
                        _userPhoto = null;
                        _garmentPhoto = null;
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.favorite_border_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () {
                      ref
                          .read(favoritesProvider.notifier)
                          .toggleFavorite(currentGarment);
                    },
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.more_horiz_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: const Color(0xFFEFE6D5),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        builder: (ctx) => SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: const Icon(
                                    Icons.auto_awesome,
                                    color: AppColors.gold,
                                  ),
                                  title: const Text(
                                    'Saved Try-On Looks',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    context.push('/saved-try-ons');
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.lightbulb_outline_rounded,
                                    color: AppColors.gold,
                                  ),
                                  title: const Text(
                                    'Best AI Photo Tips',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: const Text(
                                    'Full body, bright lighting, neutral background',
                                  ),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    showDialog(
                                      context: context,
                                      builder: (dCtx) => AlertDialog(
                                        backgroundColor: AppColors.beige,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        title: const Text(
                                          'AI Try-On Tips',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        content: const Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '• Stand upright facing the camera directly.',
                                            ),
                                            SizedBox(height: 6),
                                            Text(
                                              '• Ensure uniform lighting without strong shadows.',
                                            ),
                                            SizedBox(height: 6),
                                            Text(
                                              '• Wear fitted clothing for accurate garment re-fitting.',
                                            ),
                                            SizedBox(height: 6),
                                            Text(
                                              '• Use high-resolution images for the crispest preview.',
                                            ),
                                          ],
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(dCtx),
                                            child: const Text(
                                              'Got it',
                                              style: TextStyle(
                                                color: AppColors.gold,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.bug_report_outlined,
                                    color: AppColors.textMedium,
                                  ),
                                  title: const Text(
                                    'Simulate Error State (Demo)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    setState(() {
                                      _flowState = TryOnFlowState.error;
                                    });
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.refresh_rounded,
                                    color: AppColors.error,
                                  ),
                                  title: const Text(
                                    'Reset All Selections',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.error,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    setState(() {
                                      _userPhoto = null;
                                      _userPhotoBytes = null;
                                      _garmentPhoto = null;
                                      _selectedOutfitIndex = 0;
                                      _fitPreference = 'Regular';
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      body: _flowState == TryOnFlowState.error
          ? TryOnErrorView(
              onTryAgain: () => _startGeneration(currentGarment),
              onChooseAnotherPhoto: () {
                setState(() => _flowState = TryOnFlowState.idle);
                _showModelPicker();
              },
              onContinueShopping: () {
                context.go('/home');
              },
              onSimulateDemo: () => _simulateDemoResult(currentGarment),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pagePaddingH,
                vertical: 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── AI Studio Badge ─────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.4),
                        width: 0.8,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: AppColors.gold,
                          size: 10,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'AI STUDIO',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.gold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),

                  // ── Screen Title & Subtitle ─────────────────────────────
                  Text(
                    'Your New Silhouette',
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'AI-powered virtual styling, tailored to you.',
                    style: TextStyle(fontSize: 11, color: AppColors.textMedium),
                  ),
                  const SizedBox(height: 14),

                  // ── Main Canvas Card ────────────────────────────────────
                  Container(
                    height: 350,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(
                        0xFFD6C8B4,
                      ), // Exact beige tone from canvas
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFB8A995),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        // Background user photo or garment imagery
                        if (_userPhotoBytes != null)
                          Positioned.fill(
                            child: Transform.scale(
                              scale: _zoomLevel,
                              child: Image.memory(
                                _userPhotoBytes!,
                                fit: _fitCover ? BoxFit.cover : BoxFit.contain,
                              ),
                            ),
                          )
                        else if (_userPhoto != null)
                          Positioned.fill(
                            child: Transform.scale(
                              scale: _zoomLevel,
                              child: Image.file(
                                File(_userPhoto!.path),
                                fit: _fitCover ? BoxFit.cover : BoxFit.contain,
                              ),
                            ),
                          )
                        else
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.person_pin_circle_outlined,
                                  size: 48,
                                  color: AppColors.textDark.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Your photo appears here\nTap below to upload or use demo model',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textDark.withValues(
                                      alpha: 0.5,
                                    ),
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: _pickDemoModel,
                                  icon: const Icon(
                                    Icons.auto_awesome,
                                    size: 16,
                                  ),
                                  label: const Text('Load Demo Model'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1E1A16),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // ── Top Left Pill: DEMO PREVIEW ────────────────────
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1A16)
                                  .withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'DEMO PREVIEW',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),

                        // ── Top Right Tool Buttons Cluster ─────────────────
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Column(
                            children: [
                              _CanvasToolButton(
                                icon: Icons.zoom_in_rounded,
                                onTap: () {
                                  setState(() {
                                    _zoomLevel = _zoomLevel == 1.0 ? 1.25 : 1.0;
                                  });
                                },
                              ),
                              const SizedBox(height: 8),
                              _CanvasToolButton(
                                icon: Icons.crop_free_rounded,
                                onTap: () {
                                  setState(() {
                                    _fitCover = !_fitCover;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        _fitCover
                                            ? 'Full cover view'
                                            : 'Fit preview view',
                                      ),
                                      duration: const Duration(
                                        milliseconds: 600,
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 8),
                              _CanvasToolButton(
                                icon: Icons.sync_rounded,
                                onTap: () {
                                  setState(() {
                                    _garmentPhoto = null;
                                    _selectedOutfitIndex =
                                        (_selectedOutfitIndex + 1) %
                                        outfitCandidates.length;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),

                        // ── Bottom inside canvas: counter pill & outfit selector
                        Positioned(
                          bottom: 12,
                          left: 12,
                          right: 12,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // Counter Pill
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E1A16)
                                      .withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _garmentPhoto != null
                                      ? 'My garment'
                                      : '${_selectedOutfitIndex + 1}/${outfitCandidates.length}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),

                              // Thumbnails (own garment first, then catalogue)
                              Row(
                                children: [
                                  if (_garmentPhoto != null)
                                    Container(
                                      width: 44,
                                      height: 56,
                                      margin: const EdgeInsets.only(left: 6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFC4B29C),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppColors.gold,
                                          width: 2,
                                        ),
                                        image: DecorationImage(
                                          image: FileImage(
                                            File(_garmentPhoto!.path),
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ...List.generate(outfitCandidates.length, (
                                    index,
                                  ) {
                                    final garment = outfitCandidates[index];
                                    final isSelected =
                                        _garmentPhoto == null &&
                                        _selectedOutfitIndex == index;

                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _garmentPhoto = null;
                                          _selectedOutfitIndex = index;
                                        });
                                      },
                                      child: Container(
                                        width: 44,
                                        height: 56,
                                        margin: const EdgeInsets.only(left: 6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFC4B29C),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: isSelected
                                                ? AppColors.gold
                                                : Colors.white.withValues(
                                                    alpha: 0.7,
                                                  ),
                                            width: isSelected ? 2 : 1,
                                          ),
                                          image: DecorationImage(
                                            image: NetworkImage(
                                              garment.imageUrl,
                                            ),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // ── Generating State Overlay (Frame 2) ─────────────
                        if (_flowState == TryOnFlowState.generating)
                          Positioned.fill(
                            child: Container(
                              color: const Color(0xFFE5DCD0)
                                  .withValues(alpha: 0.94),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 32,
                                    height: 32,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.8,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.gold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Tailoring your look...',
                                    style: GoogleFonts.cormorantGaramond(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'This can take a minute or two. Your outfit and fit settings are saved.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMedium.withValues(
                                        alpha: 0.8,
                                      ),
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: const SizedBox(
                                      width: 180,
                                      height: 4,
                                      child: LinearProgressIndicator(
                                        backgroundColor: Color(0xFFD4C7B4),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              AppColors.gold,
                                            ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  TextButton(
                                    onPressed: _cancelGeneration,
                                    child: const Text(
                                      'Cancel',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── 3 Action Buttons (My Model · Change Outfit · Adjust Fit)
                  Row(
                    children: [
                      Expanded(
                        child: _ActionPillButton(
                          icon: Icons.person_outline_rounded,
                          label: 'My Model',
                          onTap: _showModelPicker,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionPillButton(
                          icon: Icons.checkroom_outlined,
                          label: 'Change Outfit',
                          onTap: () =>
                              _showOutfitPicker(outfitCandidates.length),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionPillButton(
                          icon: Icons.tune_rounded,
                          label: 'Adjust Fit',
                          onTap: _showAdjustFitModal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── Primary CTA: "✦ Generate New Look" ──────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _flowState == TryOnFlowState.generating
                          ? null
                          : () => _startGeneration(currentGarment),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(
                          0xFFDCC8B0,
                        ), // Tan/gold button
                        foregroundColor: AppColors.textDark,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.buttonRadius,
                          ),
                        ),
                      ),
                      child: Text(
                        _flowState == TryOnFlowState.generating
                            ? 'Generating...'
                            : '✦ Generate New Look',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Collapsible "Your AI Stylist" Bottom Card ─────────────
                  const AiStylistDrawer(),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}

class _CanvasToolButton extends StatelessWidget {
  const _CanvasToolButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1A16).withValues(alpha: 0.75),
          shape: BoxShape.circle,
        ),
        child: Center(child: Icon(icon, color: Colors.white, size: 16)),
      ),
    );
  }
}

class _ActionPillButton extends StatelessWidget {
  const _ActionPillButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF6B5846), // Muted dark brown pill from Figma
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
