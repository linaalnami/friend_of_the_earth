import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../../widgets/primary_button.dart';
import '../../widgets/image_picker_widget.dart';
import '../../services/report_service.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../services/ai_service.dart';
import '../../config/api_config.dart';
import '../../models/waste_report.dart';
import '../../models/classification_result.dart';
import '../../widgets/classification_result_card.dart';

class ReportFormScreen extends StatefulWidget {
  final VoidCallback? onReportSubmitted;

  const ReportFormScreen({super.key, this.onReportSubmitted});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  String? _imagePath;
  bool _isLoading = false;
  final _descController = TextEditingController();
  String? _selectedTopic;
  String _uploadStatus = '';
  
  ClassificationResult? _classificationResult;
  bool _isClassifying = false;
  String? _classificationError;

  final List<String> _topics = [
    'Hazardous Waste',
    'Construction Debris',
    'Waste Accumulation',
    'Visual Pollution',
    'Other',
  ];

  // GPS location
  double? _latitude;
  double? _longitude;
  bool _locationLoading = true;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
  }

  Future<void> _fetchCurrentLocation() async {
    setState(() {
      _locationLoading = true;
      _locationError = null;
    });

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationError =
              'Location services are disabled. Please enable them.';
          _locationLoading = false;
        });
        return;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationError = 'Location permission denied.';
            _locationLoading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationError =
              'Location permissions are permanently denied. Please enable them in settings.';
          _locationLoading = false;
        });
        return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationLoading = false;
      });
    } catch (e) {
      setState(() {
        _locationError = 'Failed to get location: $e';
        _locationLoading = false;
      });
    }
  }

  Future<void> _classifyImage() async {
    if (_imagePath == null) return;
    
    setState(() {
      _isClassifying = true;
      _classificationError = null;
      _classificationResult = null;
    });

    try {
      final aiService = Provider.of<AIService>(context, listen: false);
      final result = await aiService.classifyImage(_imagePath!);
      
      if (mounted) {
        setState(() {
          _isClassifying = false;
          if (result != null) {
            _classificationResult = result;
          } else {
            _classificationError = 'Classification unavailable. You can still submit the report.';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isClassifying = false;
          _classificationError = 'Classification error: $e';
        });
      }
    }
  }

  void _submitReport() async {
    if (_imagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please attach an image')),
      );
      return;
    }

    if (_selectedTopic == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a topic')),
      );
      return;
    }

    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Waiting for location. Please try again.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _uploadStatus = 'Uploading image...';
    });

    try {
      final reportService = Provider.of<ReportService>(context, listen: false);
      final authService = Provider.of<AuthService>(context, listen: false);

      final reportId = 'r_${DateTime.now().millisecondsSinceEpoch}';
      final ticketNumber =
          'T-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

      // Upload image to local server
      String imageRelativePath;
      try {
        final uploadUri = Uri.parse('${ApiConfig.aiServerBaseUrl}/upload');
        final uploadRequest = http.MultipartRequest('POST', uploadUri);
        uploadRequest.files.add(
          await http.MultipartFile.fromPath('file', _imagePath!),
        );
        final streamedResponse = await uploadRequest.send().timeout(
          const Duration(seconds: 30),
        );
        final uploadResponse = await http.Response.fromStream(streamedResponse);

        if (uploadResponse.statusCode == 200) {
          final responseData = json.decode(uploadResponse.body);
          // Save only the relative path (e.g. /uploads/abc.jpg) — no base URL
          imageRelativePath = responseData['path'];
        } else {
          throw Exception('Upload failed: ${uploadResponse.body}');
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _uploadStatus = '';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Image upload failed: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      setState(() => _uploadStatus = 'Saving report...');

      final report = WasteReport(
        id: reportId,
        reporterId: authService.currentUserId ?? 'guest',
        imagePath: imageRelativePath,
        latitude: _latitude!,
        longitude: _longitude!,
        description:
            _descController.text.isNotEmpty ? _descController.text : null,
        topic: _selectedTopic,
        status: 'pending',
        ticketNumber: ticketNumber,
        submittedAt: DateTime.now(),
        classification: _classificationResult,
      );

      await reportService.addReport(report);

      if (authService.currentUserId != null) {
        final userService = Provider.of<UserService>(context, listen: false);
        await userService.incrementReportsSubmitted(authService.currentUserId!);
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
          _uploadStatus = '';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Report submitted! Ticket #$ticketNumber'),
            backgroundColor: Colors.green,
          ),
        );

        // Reset form state
        setState(() {
          _imagePath = null;
          _descController.clear();
          _selectedTopic = null;
          _classificationResult = null;
          _classificationError = null;
        });

        // If embedded as a tab, use callback; otherwise pop
        if (widget.onReportSubmitted != null) {
          widget.onReportSubmitted!();
        } else {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _uploadStatus = '';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit report: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Waste Report')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImagePickerWidget(
              onImageSelected: (path) {
                setState(() => _imagePath = path);
                _classifyImage();
              },
              selectedImagePath: _imagePath,
            ),
            if (_isClassifying || _classificationResult != null || _classificationError != null) ...[
              const SizedBox(height: 16),
              ClassificationResultCard(
                result: _classificationResult,
                isLoading: _isClassifying,
                errorMessage: _classificationError,
              ),
            ],
            const SizedBox(height: 24),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedTopic,
              decoration: const InputDecoration(
                labelText: 'Topic',
                hintText: 'Select waste category',
                border: OutlineInputBorder(),
              ),
              items: _topics.map((String topic) {
                return DropdownMenuItem<String>(
                  value: topic,
                  child: Text(topic),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedTopic = newValue;
                });
              },
              validator: (value) => value == null ? 'Please select a topic' : null,
            ),
            const SizedBox(height: 16),

            // Live GPS Location Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _locationError != null
                            ? Colors.red.withValues(alpha: 0.1)
                            : Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _locationError != null
                            ? Icons.location_off
                            : Icons.location_on,
                        color:
                            _locationError != null ? Colors.red : Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Current Location',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (_locationLoading)
                            const Row(
                              children: [
                                SizedBox(
                                  width: 14,
                                  height: 14,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Detecting GPS location...',
                                  style: TextStyle(
                                      color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            )
                          else if (_locationError != null)
                            Text(
                              _locationError!,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 12),
                            )
                          else
                            Text(
                              '${_latitude!.toStringAsFixed(6)}, ${_longitude!.toStringAsFixed(6)}',
                              style: const TextStyle(
                                  fontSize: 13, fontFamily: 'monospace'),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Refresh location',
                      onPressed:
                          _locationLoading ? null : _fetchCurrentLocation,
                    ),
                  ],
                ),
              ),
            ),

            if (_uploadStatus.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _uploadStatus,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 32),
            PrimaryButton(
              label: 'Submit Report',
              onTap: _submitReport,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
