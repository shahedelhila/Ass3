import 'package:flutter/material.dart';
import 'database_helper.dart';

void main() {
  runApp(ToDoApp());
}

class ToDoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do App',
      home: ToDoPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ToDoPage extends StatefulWidget {
  @override
  _ToDoPageState createState() => _ToDoPageState();
}

class _ToDoPageState extends State<ToDoPage> {
  final titleController = TextEditingController();
  final descController = TextEditingController();

  List<Map<String, dynamic>> tasks = [];
  String filter = "all";

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future loadTasks() async {
    tasks = await DatabaseHelper.instance.getTasks();
    setState(() {});
  }


  List<Map<String, dynamic>> get filteredTasks {
    if (filter == "completed") {
      return tasks.where((t) => t['isComplete'] == 1).toList();
    } else if (filter == "uncompleted") {
      return tasks.where((t) => t['isComplete'] == 0).toList();
    }
    return tasks;
  }

  Future addTask() async {
    await DatabaseHelper.instance.insertTask({
      'title': titleController.text,
      'description': descController.text,
      'isComplete': 0,
    });

    titleController.clear();
    descController.clear();

    await loadTasks();
  }


  Future toggleTask(Map<String, dynamic> task) async {
    task['isComplete'] = task['isComplete'] == 0 ? 1 : 0;
    await DatabaseHelper.instance.updateTask(task);
    loadTasks();
  }

  Future deleteTask(int id) async {
    await DatabaseHelper.instance.deleteTask(id);
    loadTasks();
  }

  Future clearCompleted() async {
    for (var task in tasks.where((t) => t['isComplete'] == 1)) {
      await DatabaseHelper.instance.deleteTask(task['id']);
    }
    loadTasks();
  }

  void confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete Task?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel')),
          TextButton(
            onPressed: () {
              deleteTask(id);
              Navigator.pop(context);
            },
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  void showEditDialog(Map<String, dynamic> task) {
    titleController.text = task['title'];
    descController.text = task['description'];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Edit Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController),
            TextField(controller: descController),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              task['title'] = titleController.text;
              task['description'] = descController.text;
              await DatabaseHelper.instance.updateTask(task);
              Navigator.pop(context);
              loadTasks();
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget filterButton(String text, String value) {
    return ElevatedButton(
      onPressed: () => setState(() => filter = value),
      child: Text(text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('To-Do App'),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_sweep),
            onPressed: clearCompleted,
          )
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: 'Task Title'),
            ),
            TextField(
              controller: descController,
              decoration: InputDecoration(labelText: 'Task Description'),
            ),
            ElevatedButton(onPressed: addTask, child: Text('Add Task')),


            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                filterButton("All", "all"),
                filterButton("Completed", "completed"),
                filterButton("Uncompleted", "uncompleted"),
              ],
            ),

            Expanded(
              child: ListView.builder(
                itemCount: filteredTasks.length,
                itemBuilder: (_, index) {
                  final task = filteredTasks[index];
                  return Card(
                    child: ListTile(
                      title: Text(task['title']),
                      subtitle: Text(task['description']),
                      leading: IconButton(
                        icon: Icon(
                          task['isComplete'] == 1
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: task['isComplete'] == 1
                              ? Colors.green
                              : Colors.grey,
                        ),
                        onPressed: () => toggleTask(task),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                              icon: Icon(Icons.edit),
                              onPressed: () => showEditDialog(task)),
                          IconButton(
                              icon: Icon(Icons.delete),
                              onPressed: () =>
                                  confirmDelete(task['id'])),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
