import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Screens/Attendance/AttendanceRegulariseScreen.dart';
import 'package:hr_demo/Screens/HomeScreen.dart';
import 'package:hr_demo/Screens/Attendance/AttendanceScreen.dart';
import 'package:hr_demo/Screens/Leave/LeavesScreen.dart';
import 'package:hr_demo/Screens/Expenses/ExpensesScreen.dart';
import 'package:hr_demo/Screens/Salaryslip/MySalarySlipScreen.dart';
import '../main.dart';

class BottomNavScreen extends StatelessWidget {
  const BottomNavScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: bottomNavController,
      builder: (controller) {
        return Scaffold(
          body: IndexedStack(
            index: controller.selectedIndex,
            children: const [
              HomeScreen(),
              AttendanceRegulariseScreen(),
              LeavesScreen(),
              ExpensesScreen(),
              MySalarySlipScreen(),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
              child: BottomNavigationBar(
                backgroundColor: Colors.white,
                currentIndex: controller.selectedIndex,
                onTap: controller.changeSelectedIndex,
                type: BottomNavigationBarType.fixed,
                selectedItemColor: Color(0xFF4facfe),
                unselectedItemColor: Colors.grey.shade600,
                showSelectedLabels: true,
                showUnselectedLabels: true,
                selectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.normal,
                ),
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined),
                    activeIcon: Icon(Icons.home, color: Color(0xFF4facfe)),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline),
                    activeIcon: Icon(Icons.person, color: Color(0xFF4facfe)),
                    label: 'Attendance',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.event_note_outlined),
                    activeIcon: Icon(Icons.event_note, color: Color(0xFF4facfe)),
                    label: 'Leaves',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.account_balance_wallet_outlined),
                    activeIcon: Icon(Icons.account_balance_wallet, color: Color(0xFF4facfe)),
                    label: 'Expenses',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.account_balance_outlined),
                    activeIcon: Icon(Icons.account_balance, color: Color(0xFF4facfe)),
                    label: 'Salary',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
