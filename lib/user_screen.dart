import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'message_screen.dart';

class UserListScreen extends StatelessWidget {
  const UserListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Start Chat")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where(FieldPath.documentId, isNotEqualTo: myUid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data!.docs;

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: user['photoUrl'] != null
                      ? NetworkImage(user['photoUrl'])
                      : null,
                  child: user['photoUrl'] == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                title: Text(user['name'] ?? 'No Name'),
                subtitle: Text(user['email'] ?? ''),
                onTap: () async {
                  final chatId = await _getOrCreateChat(
                    myUid,
                    user.id,
                  );

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MessageScreen(chatId: chatId),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  /// 🔁 Reuse existing chat OR create new one
  Future<String> _getOrCreateChat(String uid1, String uid2) async {
    final chats = await FirebaseFirestore.instance
        .collection('chats')
        .where('members', arrayContains: uid1)
        .get();

    for (var doc in chats.docs) {
      final members = List<String>.from(doc['members']);
      if (members.contains(uid2)) {
        return doc.id; // existing chat
      }
    }

    // ➕ Create new chat
    final newChat = await FirebaseFirestore.instance
        .collection('chats')
        .add({
      'members': [uid1, uid2],
      'lastMessage': '',
      'lastUpdated': FieldValue.serverTimestamp(),
    });

    return newChat.id;
  }
}
