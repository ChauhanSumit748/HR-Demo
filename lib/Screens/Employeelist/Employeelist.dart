import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  _EmployeeListScreenState createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee List'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('userData').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const <DataColumn>[
                DataColumn(label: Text('Employee')),
                DataColumn(label: Text('Punch In Time (Today)')),
                DataColumn(label: Text('Punch Out Time (Today)')),
                DataColumn(label: Text('Punch In Time (Yesterday)')),
                DataColumn(label: Text('Punch Out Time (Yesterday)')),
              ],
              rows: snapshot.data!.docs.map((employeeDoc) {
                final employeeName =
                    '${employeeDoc['userFirstName']} ${employeeDoc['userLastName']}';

                final punchInSnapshot =
                employeeDoc.reference.collection('punchInHistory').get();
                final punchOutSnapshot =
                employeeDoc.reference.collection('punchOutHistory').get();

                return DataRow(
                  cells: <DataCell>[
                    DataCell(Text(employeeName)),
                    DataCell(FutureBuilder<QuerySnapshot>(
                      future: punchInSnapshot,
                      builder: (context, punchInData) {
                        if (!punchInData.hasData) {
                          return const CircularProgressIndicator();
                        }
                        final punchInTimes = punchInData.data!.docs
                            .map((doc) =>
                        (doc['punchInTime'] as Timestamp).toDate())
                            .toList();
                        final todayPunchIn = punchInTimes
                            .where((time) => isSameDay(time, today))
                            .toList();
                        return Text(todayPunchIn.isEmpty
                            ? 'No Data'
                            : todayPunchIn.join('\n'));
                      },
                    )),
                    DataCell(FutureBuilder<QuerySnapshot>(
                      future: punchOutSnapshot,
                      builder: (context, punchOutData) {
                        if (!punchOutData.hasData) {
                          return const CircularProgressIndicator();
                        }
                        final punchOutTimes = punchOutData.data!.docs
                            .map((doc) =>
                        (doc['punchOutTime'] as Timestamp).toDate())
                            .toList();
                        final todayPunchOut = punchOutTimes
                            .where((time) => isSameDay(time, today))
                            .toList();
                        return Text(todayPunchOut.isEmpty
                            ? 'No Data'
                            : todayPunchOut.join('\n'));
                      },
                    )),
                    DataCell(FutureBuilder<QuerySnapshot>(
                      future: punchInSnapshot,
                      builder: (context, punchInData) {
                        if (!punchInData.hasData) {
                          return const CircularProgressIndicator();
                        }
                        final punchInTimes = punchInData.data!.docs
                            .map((doc) =>
                        (doc['punchInTime'] as Timestamp).toDate())
                            .toList();
                        final yesterdayPunchIn = punchInTimes
                            .where((time) => isSameDay(time, yesterday))
                            .toList();
                        return Text(yesterdayPunchIn.isEmpty
                            ? 'No Data'
                            : yesterdayPunchIn.join('\n'));
                      },
                    )),
                    DataCell(FutureBuilder<QuerySnapshot>(
                      future: punchOutSnapshot,
                      builder: (context, punchOutData) {
                        if (!punchOutData.hasData) {
                          return const CircularProgressIndicator();
                        }
                        final punchOutTimes = punchOutData.data!.docs
                            .map((doc) =>
                        (doc['punchOutTime'] as Timestamp).toDate())
                            .toList();
                        final yesterdayPunchOut = punchOutTimes
                            .where((time) => isSameDay(time, yesterday))
                            .toList();
                        return Text(yesterdayPunchOut.isEmpty
                            ? 'No Data'
                            : yesterdayPunchOut.join('\n'));
                      },
                    )),
                  ],
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }

  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
