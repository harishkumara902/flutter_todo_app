import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/todo.dart';
import 'notification_service.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Each user gets their own todos collection
  CollectionReference get _todosCollection => _db
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection('todos');

  // READ — real-time stream of todos
  Stream<List<Todo>> getTodos({String? category}) {
    Query query = _todosCollection.orderBy('createdAt', descending: true);

    if (category != null && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Todo.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  // CREATE — with notification
  Future<void> addTodo(Todo todo) async {
    // Add to Firestore first
    final docRef = await _todosCollection.add({
      ...todo.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Schedule notification if due date is set
    if (todo.dueDate != null) {
      await NotificationService().scheduleTodoReminder(
        id: docRef.id.hashCode,
        title: todo.title,
        dueDate: todo.dueDate!,
      );
    }
  }

  // UPDATE — toggle complete
  Future<void> toggleTodo(String id, bool currentStatus) async {
    await _todosCollection.doc(id).update({
      'isCompleted': !currentStatus,
    });
  }

  // DELETE — also cancel notification
  Future<void> deleteTodo(String id) async {
    await _todosCollection.doc(id).delete();
    await NotificationService().cancelNotification(id.hashCode);
  }
}