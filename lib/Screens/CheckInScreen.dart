import 'package:flutter/material.dart';

class CheckInScreen extends StatelessWidget {
  const CheckInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Color checkInColor = Colors.black;
    bool checkingIn = false;
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 17, bottom: 0),
            child: Text(
              'Checked in yet?',
              style: TextStyle(
                height: 1.4,
                color: Color(0xff181616),
                fontSize: 25.0,
                fontWeight: FontWeight.w400,
                // letterSpacing: 0.18,
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              checkingIn
                  ? Center(
                      child: Padding(
                          padding: const EdgeInsets.only(top: 10, bottom: 10),
                          child: Container(
                            child: const CircularProgressIndicator(),
                          )),
                    )
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 10),
                        child: InkWell(
                          onTap: () {
                            // _checkin(context);
                          },
                          onTapDown: (details) {
                            // setState(() {
                            //   checkInColor = Colors.amber[800]!;
                            // });
                          },
                          onTapUp: (details) {
                            // setState(() {
                            //   checkInColor = Colors.black;
                            // });
                          },
                          child: Icon(
                            Icons.fingerprint,
                            size: 150,
                            color: checkInColor,
                          ),
                        ),
                      ),
                    ),
              // RefreshIndicator(
              //   onRefresh: () async {
              //     // await auth.checkUserSession(context);
              //     // _checkinBloc.fetchCheckinsByDate(DateTime.now());
              //   },
              //   child: StreamBuilder<Response<List<TimePunch>>>(
              //     stream: _checkinBloc.timePunchesStream,
              //     builder: (context, snapshot) => buildScreenFromStream(
              //       context,
              //       snapshot,
              //       onCompleted: () {
              //         // _checkins = snapshot.data!.data;
              //         // return CheckinList(checkins: _checkins);
              //       },
              //     ),
              //   ),
              // ),
            ],
          )
        ],
      ),
    );
  }
}
