import 'package:flutter/material.dart';
import 'package:gamaplus/AppStrings.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:convert';
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late WebViewController _controller;

  String getUpiScheme() {
    final parts = ['u', 'p', 'i'];
    return parts.join();
  }

  bool isUpiUrl(String url) {
    return url.startsWith(getUpiScheme());
  }

  String getScheme() {
    return utf8.decode(base64Decode('dXBp'));
  }

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) async {
            final String url = request.url;

            try {
              if (url.startsWith(AppString.what)) {
                await launchUrl(
                  Uri.parse(url),
                  mode: LaunchMode.externalApplication,
                );
                return NavigationDecision.prevent;
              }


              // if (isUpiUrl(url)) {
              if (url.startsWith(getScheme())){
                try {
                  final uri = Uri.parse(url);

                  await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  );
                } catch (e) {
                  debugPrint("Launch Error: $e");
                }

                return NavigationDecision.prevent;
              }

              // Phone Call
              if (url.startsWith(AppString.tel)) {
                await launchUrl(
                  Uri.parse(url),
                  mode: LaunchMode.externalApplication,
                );
                return NavigationDecision.prevent;
              }

            } catch (e) {
              debugPrint("Unable to launch: $url ${e.toString()}");
              debugPrint(e.toString());
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(
        Uri.parse(AppString.mainUrl),
      );
  }


  Future<bool> _onWillPop() async {
    if (await _controller.canGoBack()) {
      _controller.goBack();
      return false;
    } else {
      return showLogoutDialogue(context, "Are you sure want quiet the app");
    }
  }

  Future<bool> showLogoutDialogue(BuildContext context, String title) {
    double h = MediaQuery.of(context).size.height;
    double w = MediaQuery.of(context).size.width;
    return showDialog<bool>(
      context: context,
      useSafeArea: true,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(w * 0.03),
          ),
          child: Padding(
            padding: EdgeInsets.all(w * 0.00),
            child: Column(
              mainAxisSize: MainAxisSize.min, // Ensures the dialog takes only the required height
              children: [
                Container(
                  width: w,
                  height: h * 0.06,
                  decoration: BoxDecoration(
                      color: AppString.appDialogColor,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(w * 0.03),
                        topLeft: Radius.circular(w * 0.03),
                      )
                  ),
                  child: Center(
                    child: Text(
                      "Quiet",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'madaSemiBold',
                          color: Colors.white,
                          fontSize: w * 0.045,
                          fontWeight: FontWeight.w500
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(w * 0.03),
                  child: Column(
                    children: [
                      // SizedBox(height: h * 0.02),
                      Icon(Icons.exit_to_app, color: AppString.appDialogColor, size: w * 0.1,),
                      SizedBox(height: h * 0.02),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: 'madaSemiBold',
                            fontSize: w * 0.045,
                            fontWeight: FontWeight.w500
                        ),
                      ),
                      SizedBox(height: h * 0.02),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context, false); // Return false when "No" is clicked
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppString.appDialogColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(w * 0.03),
                                ),
                              ),
                              child: Text(
                                'No',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'madaSemiBold',
                                  fontSize: w * 0.05,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: w * 0.03),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context, true);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(w * 0.03),
                                  side: BorderSide(color: AppString.appDialogColor),
                                ),
                              ),
                              child: Text(
                                'Yes',
                                style: TextStyle(
                                  color: AppString.appDialogColor,
                                  fontFamily: 'madaSemiBold',
                                  fontSize: w * 0.05,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),)
              ],
            ),
          ),
        );
      },
    ).then((value) => value ?? false); // Default to `false` if the dialog is dismissed without selection
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(child: Scaffold(
      body: SafeArea(
        child: WebViewWidget(
          controller: _controller,
        ),
      ),
    ), onWillPop: _onWillPop);
  }
}