import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:isar/isar.dart';

import '../../Controllers/Manager/ManagerController.dart';
import '../../Services/MyIsarCollections/MyWorkList/MyWorkListCollection.dart';
import '../../Utils/MyWidgets/ShowLoadingScreen.dart';
import '../../main.dart';
import '../Employeelist/Employeelist.dart';
import '../Work/WorkItemDetails.dart';
import '../Work/LeaveApproveRejectScreen.dart'; // Import the LeaveApproveRejectScreen.dart file

class ManagerScreen extends StatelessWidget {
  ManagerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ManagerController>(
      init: ManagerController(),
      builder: (managerController) {
        return Scaffold(
          appBar: AppBar(title: const Text('Manager Work list')),
          body: StreamBuilder(
            stream: isar.myWorkListCollections.where().build().watch(fireImmediately: true),
            builder: (context, snapshot) {
              List<MyWorkListCollection>? workCollection = [];
              if (snapshot.hasData) {
                workCollection = snapshot.data;
              }
              return AnimatedSwitcher(
                duration: const Duration(seconds: 1),
                child: managerController.isLoading
                    ? const ShowLoadingScreen()
                    : workCollection!.isEmpty || !snapshot.hasData
                    ? const Center(
                  child: Text('No work list for now!'),
                )
                    : Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Work List')),
                        DataColumn(label: Text('Actions')), // Add a column for Actions
                      ],
                      rows: workCollection
                          .map<DataRow>((myWork) {
                        return DataRow(
                          key: ValueKey<String>(myWork.workID), // Use workID as a unique key
                          cells: [
                            DataCell(Text(myWork.screenID)),
                            // Add a cell for Actions with a button to open LeaveApproveRejectScreen
                            DataCell(
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => LeaveApproveRejectScreen(
                                        myWork: myWork,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Approve/Reject Leave'),
                              ),
                            ),
                          ],
                          onSelectChanged: (_) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => WorkItemDetails(
                                  myWork: myWork,
                                ),
                              ),
                            );
                          },
                        );
                      })
                          .toList(),
                    ),
                  ),
                ),
              );
            },
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EmployeeListScreen(),
                ),
              );
            },
            child: const Icon(Icons.people),
          ),
        );
      },
    );
  }
}
