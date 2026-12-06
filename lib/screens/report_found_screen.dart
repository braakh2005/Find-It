
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/category_model.dart';
import '../repositories/category_repository.dart';
import '../repositories/report_repository.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class ReportFoundScreen extends StatefulWidget {
  final String userEmail;

  const ReportFoundScreen({
    super.key,
    required this.userEmail,
  });

  @override
  State<ReportFoundScreen> createState() => _ReportFoundScreenState();
}

class _ReportFoundScreenState extends State<ReportFoundScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  final CategoryRepository _categoryRepository = CategoryRepository();
  final ReportRepository _reportRepository = ReportRepository();

  final Color blue = const Color(0xFF2563EB);
  final Color background = const Color(0xFFF8FAFC);
  final Color dark = const Color(0xFF0F172A);
  final Color secondary = const Color(0xFF64748B);
  final Color border = const Color(0xFFE2E8F0);

  List<CategoryModel> _categories = [];
  String? _selectedCategory;

  DateTime? _dateFound;
  TimeOfDay? _timeFound;

  Uint8List? _selectedImageBytes;
  String? _selectedImagePath;

  bool _isSubmitting = false;
  bool _isLoadingCategories = true;
  String? _categoryError;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
      _categoryError = null;
    });

    try {
      final categories =
      await _categoryRepository.getActiveCategories();

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingCategories = false;
        _categoryError = 'Unable to load categories.';
      });
    }
  }

  InputDecoration _decoration({
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: secondary),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: blue, width: 1.3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      errorStyle: const TextStyle(fontSize: 10),
    );
  }

  Widget _label(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: RichText(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: dark,
          ),
          children: [
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }

  Widget _textField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String errorMessage,
    bool required = true,
    int maxLines = 1,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label, required: required),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          maxLength: maxLines > 1 ? 300 : null,
          style: TextStyle(fontSize: 12, color: dark),
          textCapitalization: TextCapitalization.sentences,
          decoration: _decoration(
            hint: hint,
            prefixIcon: icon == null
                ? null
                : Icon(icon, size: 17, color: secondary),
          ).copyWith(
            alignLabelWithHint: maxLines > 1,
            counterStyle: TextStyle(fontSize: 10, color: secondary),
          ),
          validator: (value) {
            if (required &&
                (value == null || value.trim().isEmpty)) {
              return errorMessage;
            }

            if (required &&
                maxLines > 1 &&
                value!.trim().length < 10) {
              return 'Please enter at least 10 characters.';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCategoryField() {
    if (_isLoadingCategories) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Category', required: true),
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Text(
            'Loading categories...',
            style: TextStyle(fontSize: 11, color: secondary),
          ),
        ],
      );
    }

    if (_categoryError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Category', required: true),
          Text(
            _categoryError!,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
          TextButton.icon(
            onPressed: _loadCategories,
            icon: const Icon(Icons.refresh, size: 17),
            label: const Text('Try again'),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Category', required: true),
        DropdownButtonFormField<String>(
          initialValue: _selectedCategory,
          isExpanded: true,
          style: TextStyle(fontSize: 12, color: dark),
          decoration: _decoration(
            hint: 'Select a category',
            prefixIcon: Icon(
              Icons.category_outlined,
              size: 17,
              color: secondary,
            ),
          ),
          items: _categories.map((category) {
            return DropdownMenuItem<String>(
              value: category.name,
              child: Text(
                '${category.emoji} ${category.name}',
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCategory = value;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a category.';
            }
            return null;
          },
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: _dateFound ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (result != null && mounted) {
      setState(() {
        _dateFound = result;
      });
    }
  }

  Future<void> _pickTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: _timeFound ?? TimeOfDay.now(),
    );

    if (result != null && mounted) {
      setState(() {
        _timeFound = result;
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();

      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image == null) return;

      final Uint8List imageBytes = await image.readAsBytes();

      // الحصول على مجلد التطبيق.
      final appDirectory = await getApplicationDocumentsDirectory();

      // إنشاء مجلد خاص بصور التقارير.
      final imageDirectory = Directory(
        '${appDirectory.path}/report_images',
      );

      if (!await imageDirectory.exists()) {
        await imageDirectory.create(recursive: true);
      }

      // إنشاء اسم فريد للصورة.
      final extension = image.name.contains('.')
          ? image.name.split('.').last
          : 'jpg';

      final fileName =
          'report_${DateTime.now().microsecondsSinceEpoch}.$extension';

      final savedImage = File(
        '${imageDirectory.path}/$fileName',
      );

      // حفظ الصورة على الجهاز.
      await savedImage.writeAsBytes(imageBytes);

      if (!mounted) return;

      setState(() {
        _selectedImageBytes = imageBytes;
        _selectedImagePath = savedImage.path;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save the selected photo.'),
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  // تحويل التاريخ إلى صيغة MySQL.
  String _databaseDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  Widget _dateField({
    required String label,
    required String hint,
    required String? value,
    required VoidCallback onTap,
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label, required: required),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: InputDecorator(
            decoration: _decoration(
              hint: hint,
              prefixIcon: Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: secondary,
              ),
              suffixIcon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: secondary,
              ),
            ),
            child: Text(
              value ?? hint,
              style: TextStyle(
                fontSize: 12,
                color: value == null ? secondary : dark,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Upload image (optional)'),
        InkWell(
          onTap: _pickImage,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            height: _selectedImageBytes == null ? 64 : 140,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _selectedImageBytes == null ? border : blue,
              ),
            ),
            child: _selectedImageBytes == null
                ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
                  color: blue,
                  size: 25,
                ),
                const SizedBox(width: 10),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tap to upload an image',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: dark,
                      ),
                    ),
                    Text(
                      'JPEG or PNG',
                      style: TextStyle(
                        fontSize: 10,
                        color: secondary,
                      ),
                    ),
                  ],
                ),
              ],
            )
                : Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: Image.memory(
                      _selectedImageBytes!,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: IconButton(
                    onPressed: () {
                      setState(() {
                        _selectedImageBytes = null;
                        _selectedImagePath = null;
                      });
                    },
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitReport() async {
    FocusScope.of(context).unfocus();

    if (_dateFound == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select the date found.'),
        ),
      );
      return;
    }

    if (_isLoadingCategories || _categoryError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait until categories are loaded.'),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final saved = await _reportRepository.createReport(
        title: _nameController.text.trim(),
        type: 'FOUND',
        category: _selectedCategory!,
        location: _locationController.text.trim(),
        date: _databaseDate(_dateFound!),
        time: _timeFound?.format(context) ?? '',
        description: _descriptionController.text.trim(),
        ownerEmail: widget.userEmail,
        imagePath: _selectedImagePath,
      );

      if (!mounted) return;

      if (saved) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Found item reported successfully.'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to submit the report. Please check your account and category.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error submitting report: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: dark,
        title: const Text(
          'Report Found Item',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _textField(
                  label: 'Item name',
                  hint: 'e.g. Black wallet',
                  controller: _nameController,
                  errorMessage: 'Please enter the item name.',
                  icon: Icons.inventory_2_outlined,
                ),
                const SizedBox(height: 17),

                _buildCategoryField(),
                const SizedBox(height: 17),

                _textField(
                  label: 'Description',
                  hint: 'Describe the found item...',
                  controller: _descriptionController,
                  errorMessage: 'Please enter a description.',
                  maxLines: 4,
                ),
                const SizedBox(height: 17),

                _textField(
                  label: 'Found location',
                  hint: 'e.g. Library, Block A',
                  controller: _locationController,
                  errorMessage: 'Please enter the location.',
                  icon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 17),

                _dateField(
                  label: 'Date found',
                  hint: 'Select date',
                  value: _dateFound == null
                      ? null
                      : _formatDate(_dateFound!),
                  onTap: _pickDate,
                  required: true,
                ),
                const SizedBox(height: 17),

                _dateField(
                  label: 'Time found',
                  hint: 'Select time',
                  value: _timeFound?.format(context),
                  onTap: _pickTime,
                ),
                const SizedBox(height: 17),

                _buildImagePicker(),
                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ||
                        _isLoadingCategories ||
                        _categoryError != null
                        ? null
                        : _submitReport,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Text(
                      'Submit Report',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
