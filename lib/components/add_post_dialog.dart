import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';
import '../providers/tt_provider.dart';
import '../components/sidebar.dart';

class AddPostDialog extends StatefulWidget {
  const AddPostDialog({super.key});

  @override
  State<AddPostDialog> createState() => _AddPostDialogState();
}

class _AddPostDialogState extends State<AddPostDialog> {
  final _contentController = TextEditingController();
  final _picker = ImagePicker();
  List<XFile> _selectedImages = [];
  List<String> _uploadedImageUrls = [];
  List<String> _selectedImageBase64 = [];
  String? _selectedAreaId;
  bool _isUploading = false;
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TtProvider>(context, listen: false).fetchAreas();
    });
  }

  Future<void> _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      _selectedImageBase64.clear();
      for (XFile image in images) {
        final bytes = await image.readAsBytes();
        final base64 = base64Encode(bytes);
        _selectedImageBase64.add(base64);
      }
      setState(() {
        _selectedImages = images;
      });
    }
  }

  Future<void> _uploadImages() async {
    if (_selectedImages.isEmpty) return;

    setState(() {
      _isUploading = true;
    });

    final ttProvider = Provider.of<TtProvider>(context, listen: false);
    _uploadedImageUrls.clear();

    for (XFile image in _selectedImages) {
      try {
        final bytes = await image.readAsBytes();
        final base64 = base64Encode(bytes);

        final result = await ttProvider.uploadImage(
          imageType: 'post',
          base64: base64,
        );

        if (result != null && result['data'] != null) {
          final imageUrl = result['data']['image_url'];
          print('Image uploaded successfully: $imageUrl');
          _uploadedImageUrls.add(imageUrl);
        } else {
          print('Upload failed: $result');
        }
      } catch (e) {
        // Handle individual image upload errors
        print('Error uploading image: $e');
      }
    }

    setState(() {
      _isUploading = false;
    });

    print('Total uploaded images: ${_uploadedImageUrls.length}');
    print('Uploaded URLs: $_uploadedImageUrls');
  }

  Future<void> _createPost() async {
    if (_contentController.text.trim().isEmpty || _selectedAreaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    final ttProvider = Provider.of<TtProvider>(context, listen: false);
    final success = await ttProvider.createPost(
      content: _contentController.text.trim(),
      imageUrls: _uploadedImageUrls,
      areaId: _selectedAreaId!,
    );

    setState(() {
      _isCreating = false;
    });

    if (success) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final ttProvider = Provider.of<TtProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Dialog(
      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Create New Post',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Content Field
            TextField(
              controller: _contentController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Content *',
                hintText: 'Enter post content...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: isDark ? AppColors.darkSurface : AppColors.lightCard,
              ),
            ),
            const SizedBox(height: 16),

            // Area Dropdown
            DropdownButtonFormField<String>(
              value: _selectedAreaId,
              decoration: InputDecoration(
                labelText: 'Area *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: isDark ? AppColors.darkSurface : AppColors.lightCard,
              ),
              items: ttProvider.areas.map((area) {
                return DropdownMenuItem<String>(
                  value: area['area_id'],
                  child: Text(area['name'] ?? 'Unknown'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedAreaId = value;
                });
              },
            ),
            const SizedBox(height: 16),

            // Image Selection and Upload Status
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImages,
                  icon: const Icon(Icons.image, size: 16),
                  label: Text('Select Images (${_selectedImages.length})'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? AppColors.darkSurface
                        : AppColors.lightCard,
                    foregroundColor: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                if (_selectedImages.isNotEmpty)
                  ElevatedButton.icon(
                    onPressed: _isUploading ? null : _uploadImages,
                    icon: _isUploading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_upload, size: 16),
                    label: Text(
                      _isUploading ? 'Uploading...' : 'Upload Images',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),

            // Upload Status
            if (_uploadedImageUrls.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '✓ ${_uploadedImageUrls.length} images uploaded successfully',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

            if (_selectedImageBase64.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Selected Images:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _selectedImageBase64.asMap().entries.map((entry) {
                  final index = entry.key;
                  final base64 = entry.value;
                  return Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            base64Decode(base64),
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedImageBase64.removeAt(index);
                                _selectedImages.removeAt(index);
                              });
                            },
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: 24),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed:
                      (_isCreating ||
                          _uploadedImageUrls.isEmpty &&
                              _selectedImages.isNotEmpty)
                      ? null
                      : _createPost,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                  ),
                  child: _isCreating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text('Create Post'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }
}
