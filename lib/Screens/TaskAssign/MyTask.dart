import 'package:flutter/material.dart';
import 'package:hr_demo/Services/MyIsarCollections/TaskAssignment/TaskAssignmentCollection.dart';

class MyTaskScreen extends StatefulWidget {
  final String employeeName;

  const MyTaskScreen({Key? key, required this.employeeName}) : super(key: key);

  @override
  _MyTaskScreenState createState() => _MyTaskScreenState();
}

class _MyTaskScreenState extends State<MyTaskScreen> {
  @override
  Widget build(BuildContext context) {
    // Fetch the tasks assigned to the selected employee (widget.employeeName).
    // You can use a query to get the tasks for the specific employee.

    List<TaskAssignment> tasks = []; // Replace with actual data retrieval.

    return Scaffold(
      appBar: AppBar(
        title: Text('My Tasks - ${widget.employeeName}'),
      ),
      body: ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          TaskAssignment task = tasks[index];
          return ListTile(
            title: Text(task.project),
            subtitle: Text(task.taskDescription),
            trailing: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Start Date: ${task.startDate.toString()}'),
                Text('Time Spent: ${task.timeSpentInMinutes} minutes'),
                Text('Status: ${task.taskStatus}'),
              ],
            ),
            onTap: () {
              // Navigate to a task details/update screen passing the task object.
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => TaskDetailScreen(task: task),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class TaskDetailScreen extends StatefulWidget {
  final TaskAssignment task;

  const TaskDetailScreen({Key? key, required this.task}) : super(key: key);

  @override
  _TaskDetailScreenState createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  @override
  Widget build(BuildContext context) {
    // Implement a screen to display task details and allow for updates.
    // You can use widget.task to access the task data.

    return Scaffold(
      appBar: AppBar(
        title: Text('Task Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Project: ${widget.task.project}'),
            Text('Task Description: ${widget.task.taskDescription}'),
            Text('Start Date: ${widget.task.startDate.toString()}'),
            // Add more task details here.

            // Implement an update form for manager updates and status selection.
            // You can use a DropdownButtonFormField for status and a TextFormField for updates.

            ElevatedButton(
              onPressed: () {
                // Implement the update functionality.
              },
              child: Text('Update Task'),
            ),
          ],
        ),
      ),
    );
  }
}
