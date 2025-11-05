import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

class UserFormScreen extends StatefulWidget {
  final AppUser? user;
  UserFormScreen({this.user});

  @override
  _UserFormScreenState createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final service = FirebaseService();
  final picker = ImagePicker();

  late String username, email, password;
  File? _imageFile;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    username = widget.user?.username ?? '';
    email = widget.user?.email ?? '';
    password = widget.user?.password ?? '';
  }

  Future<void> _pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _loading = true);

    final id = widget.user?.id ?? DateTime.now().millisecondsSinceEpoch.toString();

    String? imageBase64;
    if (_imageFile != null) {
      final bytes = await _imageFile!.readAsBytes();
      imageBase64 = base64Encode(bytes);
    }

    final newUser = AppUser(
      id: id,
      username: username,
      email: email,
      password: password,
      imageBase64: imageBase64 ?? widget.user?.imageBase64,
    );

    try {
      if (widget.user == null) {
        await service.addUser(newUser);
      } else {
        await service.updateUser(newUser);
      }
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
    }
    setState(() => _loading = false);
  }

  ImageProvider? _getAvatar() {
    if (_imageFile != null) return FileImage(_imageFile!);
    if (widget.user?.imageBase64 != null && widget.user!.imageBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(widget.user!.imageBase64!);
        return MemoryImage(bytes);
      } catch (_) {}
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.user == null ? "Thêm người dùng" : "Sửa người dùng")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: _getAvatar(),
                    child: _getAvatar() == null
                        ? Icon(Icons.camera_alt, size: 40, color: Colors.white)
                        : null,
                  ),
                ),
                SizedBox(height: 20),
                TextFormField(
                  initialValue: username,
                  decoration: InputDecoration(labelText: "Username"),
                  validator: (v) => v!.isEmpty ? "Nhập username" : null,
                  onSaved: (v) => username = v!,
                ),
                TextFormField(
                  initialValue: email,
                  decoration: InputDecoration(labelText: "Email"),
                  validator: (v) => v!.isEmpty ? "Nhập email" : null,
                  onSaved: (v) => email = v!,
                ),
                TextFormField(
                  initialValue: password,
                  decoration: InputDecoration(labelText: "Password"),
                  obscureText: true,
                  validator: (v) => v!.length < 6 ? "Mật khẩu >= 6 ký tự" : null,
                  onSaved: (v) => password = v!,
                ),
                SizedBox(height: 30),
                _loading
                    ? CircularProgressIndicator()
                    : ElevatedButton(
                  onPressed: _submit,
                  child: Text(widget.user == null ? "THÊM" : "CẬP NHẬT"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}