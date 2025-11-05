// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart';
import '../widgets/search_bar.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final service = FirebaseService();
  final Set<String> _selectedIds = {};
  String _searchQuery = "";
  final picker = ImagePicker();

  void _toggleSelection(String id) {
    setState(() {
      _selectedIds.contains(id) ? _selectedIds.remove(id) : _selectedIds.add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final headerGradient = LinearGradient(
      colors: [Colors.blue.shade700, Colors.blue.shade500],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final backgroundGradient = LinearGradient(
      colors: [Colors.blue.shade50, Colors.white],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // HEADER
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: headerGradient,
                  borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.admin_panel_settings, color: Colors.blue.shade700, size: 32),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Xin chào, Admin!", style: TextStyle(color: Colors.white70, fontSize: 16)),
                              Text(
                                _selectedIds.isNotEmpty ? "${_selectedIds.length} đã chọn" : "Quản lý người dùng",
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout, color: Colors.white),
                          onPressed: () async {
                            try {
                              await FirebaseAuth.instance.signOut();
                              if (!mounted) return;
                              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                            } catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Lỗi đăng xuất. Vui lòng thử lại.")),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SearchBarWidget(onSearch: (q) => setState(() => _searchQuery = q.toLowerCase())),
                  ],
                ),
              ),

              // DANH SÁCH GRID
              Expanded(
                child: StreamBuilder<List<AppUser>>(
                  stream: service.getUsers(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Colors.blue));
                    var users = snapshot.data!;
                    if (_searchQuery.isNotEmpty) {
                      users = users.where((u) => u.username.toLowerCase().contains(_searchQuery) || u.email.toLowerCase().contains(_searchQuery)).toList();
                    }
                    if (users.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.people, size: 80, color: Colors.blue.shade200),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isEmpty ? "Chưa có người dùng" : "Không tìm thấy",
                              style: TextStyle(fontSize: 18, color: Colors.blue.shade600),
                            ),
                          ],
                        ),
                      );
                    }

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final itemWidth = (constraints.maxWidth - 48) / 2;
                        final itemHeight = itemWidth * 1.45;
                        return GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: itemWidth / itemHeight,
                          ),
                          itemCount: users.length,
                          itemBuilder: (ctx, i) {
                            final user = users[i];
                            final isSelected = _selectedIds.contains(user.id);
                            return _buildUserCard(user, isSelected, itemHeight);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      // FAB
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pinkAccent.shade100,
        elevation: 8,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
        onPressed: _showUserFormPopup,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // BOTTOM BAR
      bottomNavigationBar: _selectedIds.isNotEmpty
          ? BottomAppBar(
        color: Colors.pink.shade600,
        shape: const CircularNotchedRectangle(),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, color: Colors.white, size: 18),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        "${_selectedIds.length} đã chọn",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 76,
                child: ElevatedButton.icon(
                  onPressed: _deleteSelected,
                  icon: const Icon(Icons.delete, size: 16, color: Colors.white),
                  label: const Text("Xóa", style: TextStyle(fontSize: 13, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink.shade700,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 3,
                  ),
                ),
              ),
            ],
          ),
        ),
      )
          : null,
    );
  }

  // CARD
  Widget _buildUserCard(AppUser user, bool isSelected, double height) {
    return GestureDetector(
      onTap: () => _toggleSelection(user.id),
      onLongPress: () => _showUserFormPopup(user: user),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: height,
        decoration: BoxDecoration(
          color: isSelected ? Colors.pink.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Colors.pinkAccent : Colors.blue.shade200, width: 2),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8,)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Hero(
                  tag: 'avatar_${user.id}',
                  child: CircleAvatar(
                    radius: 38,
                    backgroundImage: user.imageBase64 != null && user.imageBase64!.isNotEmpty
                        ? MemoryImage(base64Decode(user.imageBase64!))
                        : null,
                    child: user.imageBase64 == null || user.imageBase64!.isEmpty
                        ? Icon(Icons.person, size: 45, color: Colors.blue.shade300)
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                Text(user.username, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(user.email, style: TextStyle(color: Colors.blue.shade600, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(icon: Icon(Icons.edit, color: Colors.blue.shade600, size: 18), onPressed: () => _showUserFormPopup(user: user)),
                    IconButton(icon: Icon(Icons.delete, color: Colors.pink.shade600, size: 18), onPressed: () => _showDeleteDialog(user.id, user.username)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // POPUP - ĐÃ SỬA: NÉN + KIỂM TRA KÍCH THƯỚC
  void _showUserFormPopup({AppUser? user}) {
    final isEdit = user != null;
    final usernameCtrl = TextEditingController(text: isEdit ? user!.username : '');
    final emailCtrl = TextEditingController(text: isEdit ? user.email : '');
    final passCtrl = TextEditingController(text: isEdit ? user.password : '');
    File? imageFile;
    String? currentBase64 = isEdit ? user.imageBase64 : null;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.white, Colors.blue.shade50]),
              borderRadius: BorderRadius.circular(28),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(isEdit ? Icons.edit : Icons.person_add, color: Colors.blue.shade600),
                      const SizedBox(width: 12),
                      Text(isEdit ? "SỬA NGƯỜI DÙNG" : "THÊM NGƯỜI DÙNG", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.blue.shade700)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () async {
                      final picked = await picker.pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 600,      // Nén
                        maxHeight: 600,     // Nén
                        imageQuality: 60,   // Nén chất lượng
                      );
                      if (picked != null) {
                        final file = File(picked.path);
                        final bytes = await file.readAsBytes();
                        if (bytes.lengthInBytes > 700000) { // < 700KB
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Ảnh quá lớn! Vui lòng chọn ảnh nhỏ hơn 700KB"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        setStateDialog(() => imageFile = file);
                      }
                    },
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: imageFile != null
                          ? FileImage(imageFile!)
                          : (currentBase64 != null && currentBase64!.isNotEmpty
                          ? MemoryImage(base64Decode(currentBase64!))
                          : null),
                      child: imageFile == null && (currentBase64 == null || currentBase64!.isEmpty)
                          ? Icon(Icons.camera_alt, size: 40, color: Colors.blue.shade400)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _field(usernameCtrl, "Tên", Icons.person),
                  const SizedBox(height: 12),
                  _field(emailCtrl, "Email", Icons.email),
                  const SizedBox(height: 12),
                  _field(passCtrl, "Mật khẩu", Icons.lock, obscure: true),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: Text("HỦY", style: TextStyle(color: Colors.blue.shade600))),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent.shade100, elevation: 6),
                        onPressed: () async {
                          if (usernameCtrl.text.isEmpty || emailCtrl.text.isEmpty || passCtrl.text.length < 6) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vui lòng điền đủ thông tin")));
                            return;
                          }

                          String? newBase64 = currentBase64;
                          if (imageFile != null) {
                            final bytes = await imageFile!.readAsBytes();
                            if (bytes.lengthInBytes > 700000) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Ảnh quá lớn sau khi xử lý!")),
                              );
                              return;
                            }
                            newBase64 = base64Encode(bytes);
                          }

                          final newUser = AppUser(
                            id: isEdit ? user.id : DateTime.now().millisecondsSinceEpoch.toString(),
                            username: usernameCtrl.text.trim(),
                            email: emailCtrl.text.trim(),
                            password: passCtrl.text,
                            imageBase64: newBase64,
                          );

                          isEdit ? await service.updateUser(newUser) : await service.addUser(newUser);
                          Navigator.pop(ctx);
                        },
                        child: Text(isEdit ? "CẬP NHẬT" : "THÊM", style: const TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String l, IconData i, {bool obscure = false}) {
    return TextField(
      controller: c,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: l,
        prefixIcon: Icon(i, color: Colors.blue.shade600),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.blue.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.blue.shade600, width: 2)),
      ),
    );
  }

  void _deleteSelected() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Xóa ${_selectedIds.length} người dùng?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hủy")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pink.shade600),
            onPressed: () async {
              await service.deleteMultiple(_selectedIds.toList());
              Navigator.pop(ctx);
              setState(() => _selectedIds.clear());
            },
            child: const Text("Xóa", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(String id, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Xóa $name?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hủy")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pink.shade600),
            onPressed: () async {
              await service.deleteUser(id);
              Navigator.pop(ctx);
            },
            child: const Text("Xóa", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}