import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../services/tflite_service.dart';

class TestModelPage extends StatefulWidget {
  @override
  _TestModelPageState createState() => _TestModelPageState();
}

class _TestModelPageState extends State<TestModelPage> {
  final TFliteService _tflite = TFliteService();
  File? _image;
  Map<String, dynamic>? _result;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _image = File(picked.path);
        _result = null;
      });
      await _analyze();
    }
  }

  Future<void> _analyze() async {
    if (_image == null) return;

    setState(() => _isLoading = true);

    try {
      final result = await _tflite.predict(_image!);
      setState(() {
        _result = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Test Model')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_image != null)
              Image.file(_image!, height: 200, width: 200, fit: BoxFit.cover),
            const SizedBox(height: 20),
            if (_isLoading)
              const CircularProgressIndicator(),
            if (_result != null) ...[
              Text('Plant: ${_result!['plantName']}'),
              Text('Condition: ${_result!['condition']}'),
              Text('Confidence: ${(_result!['confidence'] * 100).toStringAsFixed(2)}%'),
            ],
            ElevatedButton(
              onPressed: _pickImage,
              child: const Text('Select Image'),
            ),
          ],
        ),
      ),
    );
  }
}