import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:aws_s3_upload_lite/aws_s3_upload_lite.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:v1/constants/app_constants.dart';

class ImageUploadScreen extends StatefulWidget {
  @override
  _ImageUploadScreenState createState() => _ImageUploadScreenState();
}

class _ImageUploadScreenState extends State<ImageUploadScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  bool _isUploading = false;
  
  // AWS S3 Configuration
  final String accessKey = "AKIARHZ6YLRTO45P2NXO";
  final String secretKey = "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";
  final String bucket = "deliveries-documents";
  final String region = "eu-north-1";
  
  // Laravel API Configuration
  // final String apiEndpoint = "https://your-api.com/api/store-image";

  // Pick image from gallery
  Future<void> pickImageFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
    
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  // Take photo with camera
  Future<void> takePhoto() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
    
    if (photo != null) {
      setState(() {
        _selectedImage = File(photo.path);
      });
    }
  }

  // Upload to S3 and send URL to Laravel
  Future<void> uploadImageToS3AndSendToLaravel() async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select an image first')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      // Generate unique filename
      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      String filename = 'image_$timestamp.jpg';
      
      // Upload to S3
      String? result = await AwsS3.uploadFile(
        accessKey: accessKey,
        secretKey: secretKey,
        file: _selectedImage!,
        bucket: bucket,
        region: region,
        destDir: "uploads", // Optional: folder path in S3
        filename: filename,
        metadata: {"uploaded-by": "flutter-app"},
      );

      if (result != null) {
        // Generate public URL
        String publicUrl = 'https://$bucket.s3.$region.amazonaws.com/uploads/$filename';
        
        print('Image uploaded successfully: $publicUrl');
        
        // Send URL to Laravel API
        await sendImageUrlToLaravel(publicUrl);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image uploaded and saved successfully!')),
        );
        
        setState(() {
          _selectedImage = null;
        });
      }
    } catch (e) {
      print('Upload error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  // Send image URL to Laravel API
  Future<void> sendImageUrlToLaravel(String imageUrl) async {
    try {
      final response = await http.post(
        Uri.parse(AppConstants.baseApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          // Add authorization header if needed
          // 'Authorization': 'Bearer YOUR_TOKEN',
        },
        body: jsonEncode({
          'image_url': imageUrl,
          'title': 'Image Title', // Add any additional data
          'description': 'Image description',
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Image URL saved to database successfully');
        print('Response: ${response.body}');
      } else {
        print('Failed to save image URL: ${response.statusCode}');
        throw Exception('Failed to save image URL');
      }
    } catch (e) {
      print('API error: $e');
      throw e;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Upload Image to AWS S3')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_selectedImage != null)
              Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.file(_selectedImage!, fit: BoxFit.cover),
              )
            else
              Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.image, size: 100, color: Colors.grey),
              ),
            
            SizedBox(height: 20),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _isUploading ? null : pickImageFromGallery,
                  icon: Icon(Icons.photo_library),
                  label: Text('Gallery'),
                ),
                SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: _isUploading ? null : takePhoto,
                  icon: Icon(Icons.camera_alt),
                  label: Text('Camera'),
                ),
              ],
            ),
            
            SizedBox(height: 20),
            
            ElevatedButton(
              onPressed: _isUploading ? null : uploadImageToS3AndSendToLaravel,
              child: _isUploading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text('Upload to S3 & Save'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
