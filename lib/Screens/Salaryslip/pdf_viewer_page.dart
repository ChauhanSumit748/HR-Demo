import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Controllers/Salary/PdfViewerController.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

class PdfViewerPage extends StatefulWidget {
  final DateTime selectedDate;

  const PdfViewerPage({super.key, required this.selectedDate});

  @override
  State<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: PdfViewerController(selectedDate: widget.selectedDate),
      builder: (controller) {
        return Scaffold(
            appBar: AppBar(
              title: FittedBox(
                child: Text(
                    "${DateFormat.yMMMM().format(widget.selectedDate)}_${controller.random}_Salary_Slip.pdf"),
              ),
              actions: [
                IconButton(
                  onPressed: controller.saveFile,
                  icon: const Icon(Icons.download_rounded),
                ),
              ],
            ),
            body: Stack(
              children: [
                if (controller.pdfFile != null)
                  Column(
                    children: [
                      SizedBox(
                        height: 5.h,
                        child: Switch(
                          value: controller.isPdfView,
                          onChanged: controller.changePdfAndDataView,
                        ),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                            duration: const Duration(microseconds: 1500),
                            child: !controller.isPdfView
                                ? Align(
                                    alignment: Alignment.topCenter,
                                    child: SingleChildScrollView(
                                      child:
                                          controller.generateSalarySlipView(),
                                    ),
                                  )
                                : PDFView(
                                    filePath: controller.pdfFile!.path,
                                    onViewCreated: (PDFViewController vc) {
                                      controller.pdfViewController = vc;
                                    },
                                    onRender: controller.onPdfRender,
                                    onPageChanged: controller.onPdfPageChange,
                                  )),
                      ),
                    ],
                  ),
                if (controller.isLoading || !controller.isReady)
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
            floatingActionButton: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                if (controller.currentPage > 0)
                  FloatingActionButton(
                    onPressed: controller.onPdfGoBackFloatingActionButton,
                    child: const Icon(Icons.navigate_before),
                  ),
                if (controller.currentPage < controller.totalPages - 1)
                  FloatingActionButton(
                    onPressed: controller.onPdfGoNextFloatingActionButton(),
                    child: const Icon(Icons.navigate_next),
                  ),
              ],
            ));
      },
    );
  }
}
