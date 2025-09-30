import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RequestAdvanceScreen extends StatefulWidget {
  const RequestAdvanceScreen({super.key});

  @override
  State<RequestAdvanceScreen> createState() => _RequestAdvanceScreenState();
}

class _RequestAdvanceScreenState extends State<RequestAdvanceScreen> {
  final _formKey = GlobalKey<FormState>();

// Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _empIdController = TextEditingController();
  final TextEditingController _deptController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();

  String selectedDate = DateFormat('dd-MM-yyyy').format(DateTime.now());

  void _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2022),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final data = {
        "employeeName": _nameController.text,
        "employeeId": _empIdController.text,
        "department": _deptController.text,
        "advanceAmount": _amountController.text,
        "reason": _reasonController.text,
        "requestDate": selectedDate,
      };

// TODO: Backend/Database/Firestore API call
      print("Advance Request Submitted: $data");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Advance Request Submitted Successfully")),
      );

      _formKey.currentState!.reset();
      _nameController.clear();
      _empIdController.clear();
      _deptController.clear();
      _amountController.clear();
      _reasonController.clear();
      setState(() {
        selectedDate = DateFormat('dd-MM-yyyy').format(DateTime.now());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Request an Advance"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Employee Name"),
                validator: (value) =>
                value!.isEmpty ? "Enter employee name" : null,
              ),
              TextFormField(
                controller: _empIdController,
                decoration: const InputDecoration(labelText: "Employee ID"),
                validator: (value) =>
                value!.isEmpty ? "Enter employee ID" : null,
              ),
              TextFormField(
                controller: _deptController,
                decoration: const InputDecoration(labelText: "Department"),
              ),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: "Advance Amount"),
                keyboardType: TextInputType.number,
                validator: (value) =>
                value!.isEmpty ? "Enter advance amount" : null,
              ),
              TextFormField(
                controller: _reasonController,
                decoration: const InputDecoration(labelText: "Reason"),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: Text("Request Date: $selectedDate")),
                  TextButton(
                    onPressed: _pickDate,
                    child: const Text("Select Date"),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text("Submit Request"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
