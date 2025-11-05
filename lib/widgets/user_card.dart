// import 'dart:convert';
// import 'package:flutter/material.dart';
// import '../models/user_model.dart';
// import '../screens/user_form_screen.dart';
//
// class UserCard extends StatelessWidget {
//   final AppUser user;
//   final VoidCallback onEdit;
//   final VoidCallback onDelete;
//
//   const UserCard({
//     Key? key,
//     required this.user,
//     required this.onEdit,
//     required this.onDelete,
//   }) : super(key: key);
//
//   ImageProvider? _getImage() {
//     if (user.imageBase64 != null && user.imageBase64!.isNotEmpty) {
//       try {
//         final bytes = base64Decode(user.imageBase64!);
//         return MemoryImage(bytes);
//       } catch (e) {
//         return null;
//       }
//     }
//     return null;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       child: ListTile(
//         leading: CircleAvatar(
//           radius: 30,
//           backgroundImage: _getImage(),
//           child: _getImage() == null ? Icon(Icons.person) : null,
//         ),
//         title: Text(user.username, style: TextStyle(fontWeight: FontWeight.bold)),
//         subtitle: Text(user.email),
//         trailing: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             IconButton(icon: Icon(Icons.edit, color: Colors.blue), onPressed: onEdit),
//             IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: onDelete),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/user_model.dart';

class UserCard extends StatelessWidget {
  final AppUser user;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const UserCard({
    required this.user,
    this.isSelected = false,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  ImageProvider? _getImage() {
    if (user.imageBase64 != null && user.imageBase64!.isNotEmpty) {
      try {
        return MemoryImage(base64Decode(user.imageBase64!));
      } catch (_) {}
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isSelected ? Colors.blue[50] : null,
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Colors.grey[300],
          backgroundImage: _getImage(),
          child: _getImage() == null ? Icon(Icons.person) : null,
        ),
        title: Text(user.username, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(user.email),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: Icon(Icons.edit, color: Colors.blue), onPressed: onEdit),
            IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}