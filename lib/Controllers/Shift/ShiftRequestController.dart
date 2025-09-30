import 'package:get/get.dart';

class ShiftRequestController extends GetxController {
  List<dynamic> upcomingShifts = [];
  List<dynamic> recentShiftRequests = [];
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    fetchUpcomingShifts();
    fetchRecentShiftRequests();
  }

  Future<void> fetchUpcomingShifts() async {
    try {
      isLoading = true;
      update();
      // TODO: Implement API call to fetch upcoming shifts
      await Future.delayed(const Duration(seconds: 1)); // Simulated API call
      upcomingShifts = [];
      isLoading = false;
      update();
    } catch (e) {
      isLoading = false;
      update();
      print('Error fetching upcoming shifts: $e');
    }
  }

  Future<void> fetchRecentShiftRequests() async {
    try {
      isLoading = true;
      update();
      // TODO: Implement API call to fetch recent shift requests
      await Future.delayed(const Duration(seconds: 1)); // Simulated API call
      recentShiftRequests = [];
      isLoading = false;
      update();
    } catch (e) {
      isLoading = false;
      update();
      print('Error fetching recent shift requests: $e');
    }
  }

  Future<void> requestShift() async {
    try {
      isLoading = true;
      update();
      // TODO: Implement API call to request a shift
      await Future.delayed(const Duration(seconds: 1)); // Simulated API call
      await fetchUpcomingShifts();
      await fetchRecentShiftRequests();
      isLoading = false;
      update();
    } catch (e) {
      isLoading = false;
      update();
      print('Error requesting shift: $e');
    }
  }
} 