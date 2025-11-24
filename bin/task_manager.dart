import 'dart:io';
import '../lib/task.dart';
import '../lib/task_manager.dart';
import '../lib/storage.dart';
import '../lib/exceptions.dart';
import '../lib/result.dart';

// Make main async to use await
Future<void> main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  await runApp();
}

Future<void> runApp() async {
  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');
  
  // Load existing tasks
  final loadedTasks = await storage.loadTasks();
  for (var task in loadedTasks) {
    manager.addTask(task);
  }
  
  print('\n=== Task Manager ===');
  
  while (true) {
    print('\n1. Add Task');
    print('2. View All Tasks');
    print('3. Edit Task');
    print('4. Delete Task');
    print('5. Toggle Complete');
    print('6. Exit');
    print('\nChoice: ');
    
    final choice = stdin.readLineSync();
    
    if (choice == '1') {
      // Add task
      print('Enter task ID: ');
      final id = stdin.readLineSync() ?? '';
      
      print('Enter title: ');
      final title = stdin.readLineSync() ?? '';
      
      print('Enter description: ');
      final desc = stdin.readLineSync() ?? '';
      
      final task = Task(id: id, title: title, description: desc);
      if (manager.addTask(task)) {
        print('Task added!');
        await storage.saveTasks(manager.allTasks);
      } else {
        print('Failed! ID already exists.');
      }
    } 
    else if (choice == '2') {
      // View all tasks
      print('\n--- All Tasks ---');
      if (manager.allTasks.isEmpty) {
        print('No tasks.');
      } else {
        for (var task in manager.allTasks) {
          final status = task.isCompleted ? '[X]' : '[ ]';
          print('$status ID: ${task.id} - ${task.title}');
          if (task.description.isNotEmpty) {
            print('    ${task.description}');
          }
        }
      }
    } 
    else if (choice == '3') {
      // Edit task
      print('Enter task ID to edit: ');
      final id = stdin.readLineSync() ?? '';
      
      final oldTask = manager.findTaskById(id);
      if (oldTask == null) {
        print('Task not found!');
        continue;
      }
      
      print('Current title: ${oldTask.title}');
      print('Enter new title (press Enter to keep): ');
      final newTitle = stdin.readLineSync();
      
      print('Current description: ${oldTask.description}');
      print('Enter new description (press Enter to keep): ');
      final newDesc = stdin.readLineSync();
      
      manager.removeTask(id);
      final updatedTask = Task(
        id: id,
        title: newTitle?.isNotEmpty == true ? newTitle! : oldTask.title,
        description: newDesc?.isNotEmpty == true ? newDesc! : oldTask.description,
        isCompleted: oldTask.isCompleted,
        dueDate: oldTask.dueDate,
      );
      manager.addTask(updatedTask);
      await storage.saveTasks(manager.allTasks);
      print('Task updated!');
    } 
    else if (choice == '4') {
      // Delete task
      print('Enter task ID to delete: ');
      final id = stdin.readLineSync() ?? '';
      
      if (manager.removeTask(id)) {
        await storage.saveTasks(manager.allTasks);
        print('Task deleted!');
      } else {
        print('Task not found!');
      }
    } 
    else if (choice == '5') {
      // Toggle complete
      print('Enter task ID: ');
      final id = stdin.readLineSync() ?? '';
      
      final task = manager.findTaskById(id);
      if (task == null) {
        print('Task not found!');
        continue;
      }
      
      manager.removeTask(id);
      final toggledTask = Task(
        id: task.id,
        title: task.title,
        description: task.description,
        isCompleted: !task.isCompleted,
        dueDate: task.dueDate,
      );
      manager.addTask(toggledTask);
      await storage.saveTasks(manager.allTasks);
      print('Task toggled!');
    } 
    else if (choice == '6') {
      print('Bye!');
      break;
    } 
    else {
      print('Invalid choice!');
    }
  }
}