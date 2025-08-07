import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class TaskService {
  final CollectionReference taskCollection = FirebaseFirestore.instance.collection('tasks');

  Future<void> addTask(TaskModel task, String userId) async {
    await taskCollection.doc(userId).collection('userTasks').add(task.toMap());
  }

  Stream<List<TaskModel>> getTasks(String userId) {
    return taskCollection.doc(userId).collection('userTasks').snapshots().map((snapshot) =>
      snapshot.docs.map((doc) => TaskModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList()
    );
  }

  Future<void> updateTask(TaskModel task, String userId) async {
    await taskCollection.doc(userId).collection('userTasks').doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String taskId, String userId) async {
    await taskCollection.doc(userId).collection('userTasks').doc(taskId).delete();
  }
}
