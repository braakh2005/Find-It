
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../models/category_model.dart';
import '../repositories/category_repository.dart';
import '../repositories/report_repository.dart';

class ReportLostScreen extends StatefulWidget {
  final String userEmail;

  const ReportLostScreen({
    super.key,
    required this.userEmail,
  });

  @override
  State<ReportLostScreen> createState() => _ReportLostScreenState();
}

class _ReportLostScreenState extends State<ReportLostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  final CategoryRepository _categoryRepository = CategoryRepository();
  final ReportRepository _reportRepository = ReportRepository();

  final Color blue = const Color(0xFF2563EB);
  final Color lightBlue = const Color(0xFFDBEAFE);
  final Color background = const Color(0xFFF8FAFC);
  final Color dark = const Color(0xFF0F172A);
  final Color secondary = const Color(0xFF64748B);
  final Color border = const Color(0xFFE2E8F0);

  List<CategoryModel> _categories = [];
  bool _isLoadingCategories = true;
  String? _categoryError;

  String? _selectedCategory;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  // الصورة للمعاينة ومسارها للحفظ في قاعدة البيانات.
  Uint8List? _selectedImageBytes;
  String? _selectedImagePath;

  bool _isSubmitting = false;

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

  // تحميل التصنيفات الفعالة من قاعدة البيانات.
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

        if (_selectedCategory != null &&
            !_categories.any(
                  (item) => item.name == _selectedCategory,
            )) {
          _selectedCategory = null;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingCategories = false;
        _categoryError =
        'Could not load categories. Please try again.';
      });
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: blue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: dark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null && mounted) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );

    if (time != null && mounted) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  // اختيار الصورة ونسخها إلى مجلد محلي داخل التطبيق.
  Future<void> _pickImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image == null) return;

      final imageBytes = await image.readAsBytes();

      // الحصول على مجلد ملفات التطبيق.
      final appDirectory =
      await getApplicationDocumentsDirectory();

      // إنشاء مجلد خاص بصور البلاغات.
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

      // حفظ الصورة فعلياً على الجهاز.
      await savedImage.writeAsBytes(imageBytes);

      if (!mounted) return;

      setState(() {
        _selectedImageBytes = imageBytes;
        _selectedImagePath = savedImage.path;
      });
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Could not save the selected image. Please try again.',
      );
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  // تنسيق التاريخ بالشكل الذي تقبله قاعدة MySQL.
  String _databaseDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  void _showMessage(
      String message, {
        bool isError = true,
      }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Colors.red.shade700
            : Colors.green.shade700,
      ),
    );
  }

  // حفظ البلاغ والصورة في قاعدة البيانات.
  Future<void> _submitReport() async {
    FocusScope.of(context).unfocus();

    if (_isLoadingCategories || _categoryError != null) {
      _showMessage('Please wait until categories are loaded.');
      return;
    }

    if (_selectedDate == null) {
      _showMessage('Please select the date of loss.');
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCategory == null ||
        !_categories.any(
              (item) => item.name == _selectedCategory,
        )) {
      _showMessage('Please select a valid category.');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final saved = await _reportRepository.createReport(
        title: _nameController.text.trim(),
        type: 'LOST',
        category: _selectedCategory!,
        location: _locationController.text.trim(),
        date: _databaseDate(_selectedDate!),
        time: _selectedTime?.format(context) ?? '',
        description: _descriptionController.text.trim(),
        ownerEmail: widget.userEmail,

        // إرسال مسار الصورة إلى Repository.
        imagePath: _selectedImagePath,
      );

      if (!mounted) return;

      if (saved) {
        _showMessage(
          'Lost item report submitted successfully.',
          isError: false,
        );

        Navigator.pop(context, true);
      } else {
        _showMessage(
          'The report could not be saved. Check your account and category.',
        );
      }
    } catch (e) {
      if (mounted) {
        _showMessage('Database error: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Widget _sectionLabel(
      String text, {
        bool required = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: RichText(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: dark,
          ),
          children: [
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(
                  color: Color(0xFFDC2626),
                ),
              ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 12,
        color: secondary.withValues(alpha: 0.85),
      ),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(color: blue, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: Color(0xFFDC2626),
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: Color(0xFFDC2626),
          width: 1.4,
        ),
      ),
      errorStyle: const TextStyle(fontSize: 10),
    );
  }

  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Item name', required: true),
        TextFormField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          style: TextStyle(fontSize: 12, color: dark),
          decoration: _inputDecoration(
            hint: 'e.g. Black wallet',
            prefixIcon: Icon(
              Icons.inventory_2_outlined,
              size: 17,
              color: secondary,
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter the item name.';
            }

            if (value.trim().length < 2) {
              return 'Item name must contain at least 2 characters.';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCategoryField() {
    Widget categoryField;

    if (_isLoadingCategories) {
      categoryField = const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else if (_categoryError != null) {
      categoryField = Row(
        children: [
          Expanded(
            child: Text(
              _categoryError!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
              ),
            ),
          ),
          TextButton(
            onPressed: _loadCategories,
            child: const Text('Retry'),
          ),
        ],
      );
    } else if (_categories.isEmpty) {
      categoryField = const Text(
        'No active categories are available.',
        style: TextStyle(
          color: Colors.red,
          fontSize: 12,
        ),
      );
    } else {
      categoryField = DropdownButtonFormField<String>(
        key: ValueKey(
          _categories.map((item) => item.id).join(','),
        ),
        initialValue: _selectedCategory,
        isExpanded: true,
        style: TextStyle(fontSize: 12, color: dark),
        decoration: _inputDecoration(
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
          if (value == null) {
            return 'Please select a category.';
          }
          return null;
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Category', required: true),
        categoryField,
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Description', required: true),
        TextFormField(
          controller: _descriptionController,
          maxLines: 4,
          maxLength: 300,
          textCapitalization: TextCapitalization.sentences,
          style: TextStyle(fontSize: 12, color: dark),
          decoration: _inputDecoration(
            hint: 'Describe the lost item...',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a description.';
            }

            if (value.trim().length < 10) {
              return 'Please enter at least 10 characters.';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildLocationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Last seen location', required: true),
        TextFormField(
          controller: _locationController,
          style: TextStyle(fontSize: 12, color: dark),
          decoration: _inputDecoration(
            hint: 'e.g. Library, Block A',
            prefixIcon: Icon(
              Icons.location_on_outlined,
              size: 17,
              color: secondary,
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter the location.';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDateTimeFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Date lost', required: true),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(11),
          child: InputDecorator(
            decoration: _inputDecoration(
              hint: 'Select date',
              prefixIcon: Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: secondary,
              ),
            ),
            child: Text(
              _selectedDate == null
                  ? 'Select date'
                  : _formatDate(_selectedDate!),
              style: TextStyle(
                fontSize: 12,
                color: _selectedDate == null ? secondary : dark,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _sectionLabel('Time lost'),
        InkWell(
          onTap: _pickTime,
          borderRadius: BorderRadius.circular(11),
          child: InputDecorator(
            decoration: _inputDecoration(
              hint: 'Select time',
              prefixIcon: Icon(
                Icons.access_time,
                size: 16,
                color: secondary,
              ),
            ),
            child: Text(
              _selectedTime == null
                  ? 'Select time'
                  : _selectedTime!.format(context),
              style: TextStyle(
                fontSize: 12,
                color: _selectedTime == null ? secondary : dark,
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
        _sectionLabel('Upload image (optional)'),
        InkWell(
          onTap: _pickImage,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _selectedImageBytes == null ? border : blue,
                width: _selectedImageBytes == null ? 1 : 1.5,
              ),
            ),
            child: _selectedImageBytes == null
                ? Column(
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
                  size: 30,
                  color: blue,
                ),
                const SizedBox(height: 7),
                Text(
                  'Tap to upload an image',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'JPEG or PNG',
                  style: TextStyle(
                    fontSize: 10,
                    color: secondary,
                  ),
                ),
              ],
            )
                : Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Image.memory(
                    _selectedImageBytes!,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _selectedImageBytes = null;
                      _selectedImagePath = null;
                    });
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 17,
                  ),
                  label: const Text('Remove image'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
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
          'Report Lost Item',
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
                _buildNameField(),
                const SizedBox(height: 17),
                _buildCategoryField(),
                const SizedBox(height: 17),
                _buildDescriptionField(),
                const SizedBox(height: 17),
                _buildLocationField(),
                const SizedBox(height: 17),
                _buildDateTimeFields(),
                const SizedBox(height: 17),
                _buildImagePicker(),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitReport,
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
