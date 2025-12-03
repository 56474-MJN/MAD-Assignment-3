import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart' as permission_handler;
import '../providers/activity_provider.dart';

class CaptureScreen extends StatefulWidget {
  final double lat;
  final double lng;

  const CaptureScreen({super.key, required this.lat, required this.lng});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  XFile? _photo;
  bool _isUploading = false;

  Future<void> _pickImage(ImageSource source) async {
    final img = await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (img != null) setState(() => _photo = img);
  }

  // This is a new, more robust way of handling permissions.
  Future<void> _requestPermissionAndPickImage(ImageSource source) async {
    if (kIsWeb) {
      _pickImage(source);
      return;
    }

    final permission = source == ImageSource.camera
        ? permission_handler.Permission.camera
        : permission_handler.Permission.photos;

    var status = await permission.status;

    // If permission is not granted, we request it.
    if (!status.isGranted) {
      status = await permission.request();
    }

    if (!mounted) return;

    if (status.isGranted) {
      _pickImage(source);
    } else if (status.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permission is permanently denied. Please open app settings to grant it.'),
          duration: Duration(seconds: 5),
        ),
      );
      await permission_handler.openAppSettings();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permission was denied. Please try again.')),
      );
    }
  }


  Future<void> _upload() async {
    if (_photo == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select an image first")),
        );
      }
      return;
    }

    setState(() => _isUploading = true);
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    try {
      var p = Provider.of<ActivityProvider>(context, listen: false);
      bool ok = await p.upload(
        widget.lat,
        widget.lng,
        _photo!,
      );

      if (!mounted) return;

      setState(() => _isUploading = false);
      if (ok) {
        navigator.pop();
      } else {
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text("Upload failed. Please try again.")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text("An error occurred: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Capture Activity")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _photo == null
                ? Container(
                    height: 250,
                    color: Colors.grey[300],
                    child: const Center(child: Text("No image selected")),
                  )
                : kIsWeb
                    ? Image.network(_photo!.path, height: 250, fit: BoxFit.cover)
                    : Image.file(File(_photo!.path), height: 250, fit: BoxFit.cover),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.camera_alt),
                  onPressed: () => _requestPermissionAndPickImage(ImageSource.camera),
                  label: const Text("Take Photo"),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.photo_library),
                  onPressed: () => _requestPermissionAndPickImage(ImageSource.gallery),
                  label: const Text("From Gallery"),
                ),
              ],
            ),
            const Spacer(),
            if (_isUploading)
              const Center(child: CircularProgressIndicator()),
            if (!_isUploading)
              ElevatedButton(
                onPressed: _upload,
                child: const Text("Upload"),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
