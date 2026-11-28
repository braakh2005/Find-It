import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ReportLostScreen extends StatefulWidget {
  const ReportLostScreen({super.key});

  @override
  State<ReportLostScreen> createState() => _ReportLostScreenState();
}

class _ReportLostScreenState extends State<ReportLostScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  final Color blue = const Color(0xFF2563EB);
  final Color lightBlue = const Color(0xFFDBEAFE);
  final Color background = const Color(0xFFF8FAFC);
  final Color dark = const Color(0xFF0F172A);
  final Color secondary = const Color(0xFF64748B);
  final Color border = const Color(0xFFE2E8F0);

  final List<String> categories = [
    'Books',
    'Electronics',
    'Keys',
    'Bags',
    'Personal Items',
    'Clothing',
    'Other',
  ];

  String? _selectedCategory;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  // الصورة محفوظة في الذاكرة، وتعمل على Web وMobile.
  Uint8List? _selectedImageBytes;

  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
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
      initialTime: TimeOfDay.now(),
    );

    if (time != null && mounted) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  // اختيار الصورة متوافق مع الويب والجوال.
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

      if (!mounted) return;

      setState(() {
        _selectedImageBytes = imageBytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not select the image. Please try again.'),
        ),
      );
    }
  }

  Future<void> _submitReport() async {
    FocusScope.of(context).unfocus();

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select the date of loss.')),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    // UI demonstration only: no database is connected yet.
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Form validated! Database submission will be added later.',
        ),
      ),
    );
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

  Widget _sectionLabel(String text, {bool required = false}) {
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
                style: TextStyle(color: Color(0xFFDC2626)),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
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
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.4),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Category', required: true),
        DropdownButtonFormField<String>(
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
          items: categories.map((category) {
            return DropdownMenuItem<String>(
              value: category,
              child: Text(category),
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
        ),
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
          decoration: _inputDecoration(hint: 'Describe the lost item...'),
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

  // Date lost فوق Time lost مثل صفحة Report Found.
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
              prefixIcon: Icon(Icons.access_time, size: 16, color: secondary),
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
                      Icon(Icons.cloud_upload_outlined, size: 30, color: blue),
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
                        style: TextStyle(fontSize: 10, color: secondary),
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
                          });
                        },
                        icon: const Icon(Icons.delete_outline, size: 17),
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
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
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
