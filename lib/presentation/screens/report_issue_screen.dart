import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/issue_provider.dart';
import '../../presentation/providers/location_provider.dart';
import '../widgets/loading_overlay.dart';

class ReportIssueScreen extends ConsumerStatefulWidget {
  const ReportIssueScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends ConsumerState<ReportIssueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();

  List<File> _selectedImages = [];
  File? _selectedVideo;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _selectedImages.add(File(image.path));
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<void> _pickVideo() async {
    try {
      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
      );
      if (video != null) {
        setState(() {
          _selectedVideo = File(video.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking video: $e')),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _submitIssue() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedImages.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add at least one image')),
        );
        return;
      }

      final user = ref.read(currentUserProvider);
      if (user == null) return;

      // Get current location
      ref.read(locationStateProvider.notifier).fetchCurrentLocation();
      final locationState = ref.read(locationStateProvider);

      locationState.whenData((location) async {
        if (location != null) {
          await ref.read(createIssueProvider.notifier).createIssue(
                userId: user.id,
                title: _titleController.text.trim(),
                description: _descriptionController.text.trim(),
                location: GeoPoint(location.latitude, location.longitude),
                address: location.address,
                images: _selectedImages,
              );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final createIssueState = ref.watch(createIssueProvider);
    final locationState = ref.watch(locationStateProvider);

    ref.listen(createIssueProvider, (previous, next) {
      next.whenOrNull(
        data: (issue) {
          if (issue != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(AppStrings.issueReportedSuccess),
                backgroundColor: AppColors.success,
              ),
            );
            // Reset form
            _titleController.clear();
            _descriptionController.clear();
            setState(() {
              _selectedImages = [];
              _selectedVideo = null;
            });
            ref.read(createIssueProvider.notifier).reset();
          }
        },
        error: (error, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $error'),
              backgroundColor: AppColors.error,
            ),
          );
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.reportIssue),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: AppStrings.issueTitle,
                      hintText: 'e.g., Pothole on Main Street',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    decoration: InputDecoration(
                      labelText: AppStrings.issueDescription,
                      hintText: 'Describe the issue in detail...',
                      alignLabelWithHint: true,
                    ),
                    maxLines: 5,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a description';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Location
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(AppIcons.location, color: AppColors.primary),
                              const SizedBox(width: 8),
                              Text('Location', style: AppTextStyles.headline3),
                            ],
                          ),
                          const SizedBox(height: 8),
                          locationState.when(
                            data: (location) => location != null
                                ? Text(location.address)
                                : const Text('No location set'),
                            loading: () => const Text('Getting location...'),
                            error: (error, _) => Text('Error: $error'),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () {
                              ref
                                  .read(locationStateProvider.notifier)
                                  .fetchCurrentLocation();
                            },
                            icon: const Icon(Icons.my_location),
                            label: Text(AppStrings.useCurrentLocation),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Images
                  Text('Photos', style: AppTextStyles.headline3),
                  const SizedBox(height: 8),
                  if (_selectedImages.isNotEmpty)
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _selectedImages.length,
                        itemBuilder: (context, index) {
                          return Stack(
                            children: [
                              Container(
                                margin: const EdgeInsets.only(right: 8),
                                width: 100,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  image: DecorationImage(
                                    image: FileImage(_selectedImages[index]),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 12,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: AppColors.error,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(AppIcons.camera),
                          label: Text(AppStrings.takePhoto),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(AppIcons.gallery),
                          label: Text(AppStrings.choosePhoto),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Submit Button
                  ElevatedButton(
                    onPressed: createIssueState.isLoading ? null : _submitIssue,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(AppStrings.submit),
                  ),
                ],
              ),
            ),
          ),
          if (createIssueState.isLoading)
            LoadingOverlay(message: AppStrings.analyzing),
        ],
      ),
    );
  }
}
