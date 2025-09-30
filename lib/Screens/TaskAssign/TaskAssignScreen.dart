import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hr_demo/Services/MyIsarCollections/User/UserCollection.dart';
import 'package:isar/isar.dart';

import '../../Services/MyIsarCollections/TaskAssignment/TaskAssignmentCollection.dart';
import '../../main.dart'; // Required for input formatting.

class TaskAssignScreen extends StatefulWidget {
  const TaskAssignScreen({Key? key}) : super(key: key);

  @override
  _TaskAssignScreenState createState() => _TaskAssignScreenState();
}

class _TaskAssignScreenState extends State<TaskAssignScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final List<String> projects = [
    'IELAVTE HR',
    'CANDID SELLER',
    'CANDID CUSTOMER',
    'CANDID ADMIN',
    'CANDID CHAMPION',
    'SYHR',
  ];
  final List<String> taskStatusOptions = ['Pending', 'In Progress', 'Completed'];
  List<String> employees = [];

  String? selectedProject;
  String? selectedEmployee;
  DateTime? startDate;
  DateTime? endDate;
  DateTime? taskStartTime;
  DateTime? taskEndTime;
  TimeOfDay? selectedTimeSpent;
  String? selectedTaskStatus;
  TextEditingController taskDescriptionController = TextEditingController();
  TextEditingController employeeUpdateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadEmployees();
  }

  Future<void> loadEmployees() async {
    final employeesList = await isar.userCollections.where().findAll();
    setState(() {
      employees = employeesList.map((user) => '${user.userFirstName} ${user.userMiddleName}').toList();
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Assignment'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedProject,
                  onChanged: (String? newValue) {
                    setState(() {
                      selectedProject = newValue;
                    });
                  },
                  items: projects.map((String project) {
                    return DropdownMenuItem<String>(
                      value: project,
                      child: Text(project),
                    );
                  }).toList(),
                  decoration: const InputDecoration(
                    labelText: 'Select Project',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null) {
                      return 'Please select a project';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20.0),
                TextFormField(
                  controller: taskDescriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Task Description',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Task description is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20.0),
                DateTimePicker(
                  selectedDate: startDate,
                  labelText: 'Start Date',
                  onDateSelected: (date) {
                    setState(() {
                      startDate = date;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Start date is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20.0),
                DateTimePicker(
                  selectedDate: endDate,
                  labelText: 'End Date',
                  onDateSelected: (date) {
                    setState(() {
                      endDate = date;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'End date is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20.0),
                DateTimePicker(
                  selectedDate: taskStartTime,
                  labelText: 'Task Start Time',
                  onDateSelected: (time) {
                    setState(() {
                      taskStartTime = time;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Task start time is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20.0),
                InkWell(
                  onTap: () {
                    _selectTimeSpent(context);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Time Spent',
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      selectedTimeSpent != null
                          ? selectedTimeSpent!.format(context)
                          : 'Select time',
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20.0),
                DropdownButtonFormField<String>(
                  value: selectedEmployee,
                  onChanged: (String? newValue) {
                    setState(() {
                      selectedEmployee = newValue;
                    });
                  },
                  items: employees.map((String employee) {
                    return DropdownMenuItem<String>(
                      value: employee,
                      child: Text(employee),
                    );
                  }).toList(),
                  decoration: const InputDecoration(
                    labelText: 'Select Employee',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null) {
                      return 'Please select an employee';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20.0),
                DropdownButtonFormField<String>(
                  value: selectedTaskStatus,
                  onChanged: (String? newValue) {
                    setState(() {
                      selectedTaskStatus = newValue;
                    });
                  },
                  items: taskStatusOptions.map((String status) {
                    return DropdownMenuItem<String>(
                      value: status,
                      child: Text(status),
                    );
                  }).toList(),
                  decoration: const InputDecoration(
                    labelText: 'Task Status',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null) {
                      return 'Please select a task status';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20.0),
                TextFormField(
                  controller: employeeUpdateController,
                  decoration: const InputDecoration(
                    labelText: 'Employee Update',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20.0),ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      // Form is valid, perform your actions here.
                      final taskAssignment = TaskAssignment(
                        project: selectedProject ?? "",
                        taskDescription: taskDescriptionController.text,
                        startDate: startDate,
                        endDate: endDate,
                        taskStartTime: taskStartTime,
                        taskEndTime: taskEndTime,
                        timeSpentInMinutes: selectedTimeSpent!.hour * 60 + (selectedTimeSpent?.minute ?? 0),
                        assignedEmployee: selectedEmployee ?? "",
                        taskStatus: selectedTaskStatus ?? "",
                        employeeUpdate: employeeUpdateController.text,
                      );

                      saveTaskAssignment(taskAssignment);
                      print('Task assigned to $selectedEmployee');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2989bf), // Custom background color
                  ),
                  child: const Text(
                    'Assign Task',
                    style: TextStyle(color: Colors.white), // Custom text color
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> saveTaskAssignment(TaskAssignment taskAssignment) async {
    try {
      await isar.taskAssignments.put(taskAssignment);
      print('Task assignment saved');
    } catch (e) {
      // Handle any potential errors here.
      print('Error saving task assignment: $e');
    }
  }

  Future<void> _selectTimeSpent(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTimeSpent ?? TimeOfDay.now(),
    );

    if (picked != null && picked != selectedTimeSpent) {
      setState(() {
        selectedTimeSpent = picked;
        taskEndTime = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, picked.hour, picked.minute);
      });
    }
  }
}

class DateTimePicker extends StatelessWidget {
  final DateTime? selectedDate;
  final String labelText;
  final ValueChanged<DateTime?> onDateSelected;
  final String? Function(DateTime?)? validator;

  const DateTimePicker({
    Key? key,
    required this.selectedDate,
    required this.labelText,
    required this.onDateSelected,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          labelText,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8.0),
        InkWell(
          onTap: () {
            showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2101),
            ).then((date) {
              if (date != null) {
                onDateSelected(date);
              }
            });
          },
          child: InputDecorator(
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.all(10),
              border: OutlineInputBorder(),
            ),
            child: Text(
              selectedDate != null
                  ? "${selectedDate!.toLocal()}".split(' ')[0]
                  : "Select date",
              style: const TextStyle(
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
