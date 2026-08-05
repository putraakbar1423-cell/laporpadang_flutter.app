import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';  // For LatLng from flutter_map
// import 'package:google_maps_flutter/google_maps_flutter.dart';  // DISABLED
// import 'package:speech_to_text/speech_to_text.dart' as stt;  // DISABLED
import 'package:laporpadang1/core/theme/app_colors.dart';
import 'package:laporpadang1/core/widgets/app_button.dart';
import 'package:laporpadang1/core/widgets/minang_pattern.dart';
import 'package:laporpadang1/providers/report_provider.dart';
import 'package:laporpadang1/screens/map_picker_screen.dart';  // NEW - Map picker
import 'package:provider/provider.dart';
import 'package:laporpadang1/core/utils/extensions.dart';

class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  // final stt.SpeechToText _speech = stt.SpeechToText();  // DISABLED

  String? _selectedCategory;
  bool _isAnonymous = false;
  bool _submitting = false;

  final List<XFile> _images = [];
  final Map<String, Uint8List> _imageBytes = {};
  List<String> _categories = [];
  bool _loadingCategories = true;

  LatLng? _pickedLocation;  // ENABLED - using flutter_map

  // bool _speechEnabled = false;  // DISABLED
  // bool _isListening = false;
  // String _listeningTarget = ''; // 'title' or 'description'

  @override
  void initState() {
    super.initState();
    _loadCategories();
    // _initSpeech();  // DISABLED
  }

  Future<void> _loadCategories() async {
    try {
      final prov = Provider.of<ReportProvider>(context, listen: false);
      await prov.loadCategories();
      setState(() {
        _categories = prov.categories.map((c) => c.name).toList();
        if (_categories.isNotEmpty) {
          _selectedCategory = _categories.first;
        }
        _loadingCategories = false;
      });
    } catch (e) {
      setState(() => _loadingCategories = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat kategori: $e')),
        );
      }
    }
  }

  // Future<void> _initSpeech() async {  // DISABLED
  //   _speechEnabled = await _speech.initialize(
  //     onError: (_) => setState(() => _isListening = false),
  //   );
  //   if (mounted) setState(() {});
  // }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    // _speech.stop();  // DISABLED
    super.dispose();
  }

  Future<void> _pickImageFrom(ImageSource source) async {
    if (_images.length >= 5) return;
    final xfile = await _picker.pickImage(source: source, imageQuality: 70);
    if (xfile != null) {
      // Read bytes so the preview works on Web (Image.file is unsupported there).
      final bytes = await xfile.readAsBytes();
      setState(() {
        _imageBytes[xfile.path] = bytes;
        _images.add(xfile);
      });
    }
  }

  // LOCATION PICKER DISABLED - google_maps temporarily disabled
  // Future<void> _pickLocation() async {
  //   final result = await Navigator.push<LatLng>(
  //     context,
  //     MaterialPageRoute(builder: (_) => LocationPickerScreen(initial: _pickedLocation)),
  //   );
  //   if (result != null) {
  //     setState(() {
  //       _pickedLocation = result;
  //       _locationController.text = '${result.latitude.toStringAsFixed(5)}, ${result.longitude.toStringAsFixed(5)}';
  //     });
  //   }
  // }

  // SPEECH TO TEXT DISABLED - Feature temporarily unavailable
  // void _toggleVoice(String target) async {
  //   if (!_speechEnabled) {
  //     context.showSnackBar('Voice input tidak tersedia di perangkat ini', isError: true);
  //     return;
  //   }
  //   if (_isListening) {
  //     await _speech.stop();
  //     setState(() => _isListening = false);
  //     return;
  //   }
  //   setState(() {
  //     _isListening = true;
  //     _listeningTarget = target;
  //   });
  //   await _speech.listen(
  //     onResult: (val) {
  //       if (!val.finalResult) return;
  //       final text = val.recognizedWords;
  //       if (target == 'title') {
  //         _titleController.text = text;
  //       } else {
  //         _descriptionController.text = text;
  //       }
  //       setState(() => _isListening = false);
  //     },
  //     localeId: 'id_ID',
  //   );
  // }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    
    // Convert images to base64
    List<String>? base64Images;
    if (_images.isNotEmpty) {
      base64Images = [];
      for (var xfile in _images) {
        try {
          final bytes = await xfile.readAsBytes();
          final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';
          base64Images.add(base64Str);
        } catch (e) {
          debugPrint('Error encoding image: $e');
        }
      }
    }
    
    final prov = context.read<ReportProvider>();
    final created = await prov.createReport(
      title: _titleController.text.trim(),
      category: _selectedCategory ?? _categories.first,
      location: _locationController.text.trim(),
      description: _descriptionController.text.trim(),
      latitude: _pickedLocation?.latitude,  // ENABLED - from map picker
      longitude: _pickedLocation?.longitude,  // ENABLED - from map picker
      base64Images: base64Images,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (created != null) {
      _showSuccess();
    } else {
      context.showSnackBar(prov.error ?? 'Gagal mengirim laporan', isError: true);
    }
  }

  void _showSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, color: AppColors.success, size: 40),
          ),
          const SizedBox(height: 16),
          const Text('Laporan Berhasil Dikirim!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          const Text('Laporan Anda telah kami terima dan akan segera ditindaklanjuti.',
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.gray, fontSize: 13)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Kembali ke Beranda'),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Buat Laporan', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: Stack(
        children: [
          const MinangPattern(opacity: 0.03, color: AppColors.primaryGreen),
          Positioned(top: -20, right: -30, child: RumahGadangOrnament(size: 150, color: AppColors.primaryGreen, opacity: 0.05)),
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _infoBanner(),
                const SizedBox(height: 20),
                _formCard(),
                const SizedBox(height: 16),
                _photoCard(),
                const SizedBox(height: 16),
                _locationCard(),
                const SizedBox(height: 16),
                _anonymousCard(),
                const SizedBox(height: 28),
                AppButton(
                  label: 'Kirim Laporan',
                  icon: Icons.send_rounded,
                  loading: _submitting,
                  onPressed: _submit,
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBanner() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(14)),
        child: const Row(children: [
          Icon(Icons.campaign_outlined, color: Colors.white, size: 20),
          SizedBox(width: 12),
          Expanded(child: Text('Laporkan masalah di sekitar Anda untuk Kota Padang yang lebih baik',
              style: TextStyle(color: Colors.white, fontSize: 13))),
        ]),
      );

  Widget _formCard() => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _label('Kategori Laporan', required: true),
          const SizedBox(height: 8),
          _loadingCategories
              ? const Center(child: CircularProgressIndicator())
              : DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: _inputDecor(icon: Icons.category_outlined),
                  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() => _selectedCategory = v),
                  validator: (v) => v == null || v.isEmpty ? 'Pilih kategori' : null,
                ),
          const SizedBox(height: 20),
          _label('Judul Laporan', required: true),
          const SizedBox(height: 8),
          TextFormField(
            controller: _titleController,
            decoration: _inputDecor(icon: Icons.edit_outlined), // suffix: _voiceBtn('title') - DISABLED
            validator: (v) => (v == null || v.isEmpty) ? 'Judul wajib diisi' : null,
          ),
          const SizedBox(height: 20),
          _label('Deskripsi Laporan', required: true),
          const SizedBox(height: 8),
          TextFormField(
            controller: _descriptionController,
            maxLines: 5,
            decoration: _inputDecor(), // suffix: _voiceBtn('description') - DISABLED
            validator: (v) => (v == null || v.isEmpty) ? 'Deskripsi wajib diisi' : null,
          ),
        ]),
      );

  /// Renders a picked image consistently on Web and mobile.
  /// We always use in-memory bytes so it stays web-safe (dart:io `File`
  /// is unavailable on the web platform).
  Widget _buildImagePreview(XFile file) {
    final bytes = _imageBytes[file.path];
    if (bytes != null) {
      return Image.memory(bytes, width: 90, height: 90, fit: BoxFit.cover);
    }
    // Fallback: read the bytes on demand (works on both web and mobile).
    return FutureBuilder<Uint8List>(
      future: file.readAsBytes(),
      builder: (context, snap) {
        if (snap.hasData) {
          return Image.memory(snap.data!, width: 90, height: 90, fit: BoxFit.cover);
        }
        return Container(
          width: 90,
          height: 90,
          color: AppColors.lightGray,
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
    );
  }

  // VOICE BUTTON DISABLED - speech_to_text plugin incompatible
  // Widget _voiceBtn(String target) => IconButton(
  //       icon: Icon(_isListening && _listeningTarget == target ? Icons.mic : Icons.mic_none_rounded,
  //           color: _isListening && _listeningTarget == target ? AppColors.error : AppColors.primaryGreen),
  //       tooltip: 'Input suara',
  //       onPressed: () => _toggleVoice(target),
  //     );

  Widget _photoCard() => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _label('Foto Pendukung', required: false),
            Text('${_images.length}/5', style: TextStyle(fontSize: 13, color: _images.length >= 5 ? AppColors.error : AppColors.gray, fontWeight: FontWeight.w500)),
          ]),
          const SizedBox(height: 4),
          const Text('Foto membantu petugas memahami kondisi lapangan', style: TextStyle(fontSize: 12, color: AppColors.gray)),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (int i = 0; i < _images.length; i++)
              Stack(clipBehavior: Clip.none, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildImagePreview(_images[i]),
                ),
                Positioned(top: -6, right: -6, child: GestureDetector(
                  onTap: () => setState(() {
                    _imageBytes.remove(_images[i].path);
                    _images.removeAt(i);
                  }),
                  child: Container(width: 22, height: 22, decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                    child: const Icon(Icons.close, size: 14, color: AppColors.white)),
                )),
              ]),
            if (_images.length < 5)
              GestureDetector(
                onTap: () => _showImageSourceSheet(),
                child: Container(
                  width: 90, height: 90,
                  decoration: BoxDecoration(color: AppColors.offWhite, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.lightGray, width: 2)),
                  child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.add_a_photo_outlined, size: 28, color: AppColors.gray),
                    SizedBox(height: 4),
                    Text('Tambah', style: TextStyle(fontSize: 11, color: AppColors.gray)),
                  ]),
                ),
              ),
          ]),
        ]),
      );

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Pilih Sumber Foto', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ListTile(leading: const Icon(Icons.camera_alt_rounded, color: AppColors.primaryGreen), title: const Text('Kamera'), onTap: () { Navigator.pop(ctx); _pickImageFrom(ImageSource.camera); }),
            ListTile(leading: const Icon(Icons.photo_library_rounded, color: AppColors.primaryGreen), title: const Text('Galeri'), onTap: () { Navigator.pop(ctx); _pickImageFrom(ImageSource.gallery); }),
          ]),
        ),
      ),
    );
  }

  Widget _locationCard() => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _label('Lokasi Kejadian', required: true),
          const SizedBox(height: 8),
          TextFormField(
            controller: _locationController,
            decoration: _inputDecor(icon: Icons.location_on_outlined),
            validator: (v) => (v == null || v.isEmpty) ? 'Lokasi wajib diisi' : null,
          ),
          const SizedBox(height: 8),
          // LOCATION PICKER BUTTON - ENABLED with flutter_map
          ElevatedButton.icon(
            onPressed: _pickLocation,
            icon: const Icon(Icons.map_rounded, size: 18),
            label: const Text('Pilih di Peta'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
              foregroundColor: AppColors.primaryGreen,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          if (_pickedLocation != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, size: 16, color: AppColors.success),
                  const SizedBox(width: 6),
                  Text(
                    'Lokasi dipilih (${_pickedLocation!.latitude.toStringAsFixed(5)}, ${_pickedLocation!.longitude.toStringAsFixed(5)})',
                    style: const TextStyle(fontSize: 12, color: AppColors.success),
                  ),
                ],
              ),
            ),
        ]),
      );

  Future<void> _pickLocation() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(initialLocation: _pickedLocation),
      ),
    );
    if (result != null && result['location'] != null) {
      final location = result['location'] as LatLng;
      final address = result['address'] as String?;
      
      setState(() {
        _pickedLocation = location;
        // Use address name if available, otherwise coordinates
        _locationController.text = address ?? 
            '${location.latitude.toStringAsFixed(5)}, ${location.longitude.toStringAsFixed(5)}';
      });
    }
  }

  Widget _anonymousCard() => GestureDetector(
        onTap: () => setState(() => _isAnonymous = !_isAnonymous),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _isAnonymous ? AppColors.gold.withOpacity(0.08) : AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _isAnonymous ? AppColors.gold : AppColors.lightGray, width: _isAnonymous ? 1.5 : 1),
            boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Row(children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: _isAnonymous ? AppColors.gold.withOpacity(0.15) : AppColors.offWhite, borderRadius: BorderRadius.circular(12)),
              child: Icon(_isAnonymous ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: _isAnonymous ? AppColors.gold : AppColors.gray, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Kirim secara Anonim', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _isAnonymous ? AppColors.black : AppColors.darkGray)),
              const SizedBox(height: 3),
              Text(_isAnonymous ? 'Identitas Anda disembunyikan dari admin' : 'Identitas Anda akan dicantumkan dalam laporan',
                  style: TextStyle(fontSize: 12, color: _isAnonymous ? AppColors.gold : AppColors.gray)),
            ])),
            Switch(value: _isAnonymous, onChanged: (v) => setState(() => _isAnonymous = v), activeColor: AppColors.gold),
          ]),
        ),
      );

  InputDecoration _inputDecor({IconData? icon, Widget? suffix}) => InputDecoration(
        prefixIcon: icon != null ? Icon(icon, color: AppColors.primaryGreen) : null,
        suffixIcon: suffix,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.lightGray)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.lightGray)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2)),
        filled: true, fillColor: AppColors.white,
      );

  Widget _label(String text, {required bool required}) => Row(children: [
        Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
        if (required) ...[const SizedBox(width: 4), const Text('*', style: TextStyle(color: AppColors.error, fontSize: 14))],
      ]);
}
