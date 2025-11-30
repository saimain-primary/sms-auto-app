import 'package:flutter/material.dart';
import 'package:riverpod_mvc/router/router.dart';
import 'package:riverpod_mvc/services/sms_service.dart';
import 'package:riverpod_mvc/utils/themes/app_resources.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkPermissionAndNavigate();
  }

  Future<void> _checkPermissionAndNavigate() async {
    try {
      final hasPermission = await SmsService.hasPermission();
      setState(() {
        _isLoading = false;
      });

      // If permission is already granted, navigate to auto SMS screen after a short delay
      if (hasPermission) {
        await Future.delayed(const Duration(milliseconds: 1));
        if (mounted) {
          context.goNamed(RouteNames.smsGateway);
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _requestPermission() async {
    try {
      final granted = await SmsService.requestPermission();
      if (granted) {
        // Navigate to auto SMS screen after permission is granted
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          context.goNamed(RouteNames.smsGateway);
        }
      } else {
        // // Show error message if permission is denied
        // _showPermissionDeniedDialog();
      }
    } catch (e) {
      print(e);
      _showErrorDialog();
    }
  }

  void _showErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: const Text(
          'An error occurred while checking SMS permissions. Please try again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _openPermissionGuide() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How to Allow SMS Permission'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'To manually enable SMS permission:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text('1. Go to your device Settings'),
              SizedBox(height: 8),
              Text('2. Navigate to Apps or Application Manager'),
              SizedBox(height: 8),
              Text('3. Find and tap on "SMS Gateway"'),
              SizedBox(height: 8),
              Text('4. Tap on "Permissions"'),
              SizedBox(height: 8),
              Text('5. Find "SMS" permission and turn it on'),
              SizedBox(height: 8),
              Text('6. Return to the app and try again'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'SMS Gateway',
        ),
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      kToolbarHeight,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Warning Icon
                      Container(
                        width: 80.w,
                        height: 80.w,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF4444),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.warning,
                          color: Colors.white,
                          size: 40.w,
                        ),
                      ),
                      SizedBox(height: 32.h),

                      // Title
                      Text(
                        'Request Send SMS Permission',
                        style: AppResources.fonts.headline.copyWith(
                          fontSize: 20.sp,
                          color: AppResources.colors.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16.h),

                      // Description
                      Text(
                        'Allows the app to send text messages you request, such as verification codes or notifications.',
                        style: AppResources.fonts.body1.copyWith(
                          color: Colors.grey[600],
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 48.h),

                      // Request Permission Button
                      SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: ElevatedButton(
                          onPressed: _requestPermission,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppResources.colors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                          child: Text(
                            'Request Permission',
                            style: AppResources.fonts.buttonText.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // Guide Link
                      TextButton(
                        onPressed: _openPermissionGuide,
                        child: Text(
                          'How to allow permission (Guide)',
                          style: AppResources.fonts.body2.copyWith(
                            color: AppResources.colors.error,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
