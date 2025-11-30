import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riverpod_mvc/services/firebase_topic_service.dart';
import 'package:riverpod_mvc/utils/common/widgets/txt_input_widget.dart';
import 'package:riverpod_mvc/utils/themes/app_resources.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SmsGatewayScreen extends StatefulWidget {
  const SmsGatewayScreen({super.key});

  @override
  State<SmsGatewayScreen> createState() => _SmsGatewayScreenState();
}

class _SmsGatewayScreenState extends State<SmsGatewayScreen> {
  final TextEditingController _topicController = TextEditingController();
  int _creditBalance = 0;
  bool _isLoading = false;
  bool _isRequestChange = false;
  String? _currentSubscribedTopic;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _loadSubscribedTopic();
  }

  Future<void> _fetchCreditInfo(String topic) async {
    try {
      final response = await http.get(
        Uri.parse('http://mmjjsms.com/api/info?topic=$topic'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['result'] != null) {
          setState(() {
            _creditBalance = data['result']['credit'] ?? _creditBalance;
          });
        } else {
          // API returned success: false
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(data['message'] ?? 'Failed to fetch credit info'),
                backgroundColor: AppResources.colors.error,
              ),
            );
          }
        }
      } else {
        // HTTP error
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Failed to fetch credit info'),
              backgroundColor: AppResources.colors.error,
            ),
          );
        }
      }
    } catch (e) {
      // Network or parsing error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error fetching credit info: ${e.toString()}'),
            backgroundColor: AppResources.colors.error,
          ),
        );
      }
      print('Error fetching credit info: $e');
    }
  }

  Future<void> _loadSubscribedTopic() async {
    final topic = await FirebaseTopicService.getSubscribedTopic();
    setState(() {
      _currentSubscribedTopic = topic;
      if (topic != null && !_isRequestChange) {
        _topicController.text = topic;
      }
    });

    // Fetch credit info if topic exists
    if (topic != null) {
      await _fetchCreditInfo(topic);
    }
  }

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _confirmRequestChange() async {
    if (_topicController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a topic key'),
          backgroundColor: AppResources.colors.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await FirebaseTopicService.subscribeToTopic(
          _topicController.text.trim());

      if (success) {
        setState(() {
          _currentSubscribedTopic = _topicController.text.trim();
          _isRequestChange = false;
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Successfully subscribed to topic: ${_topicController.text.trim()}'),
            backgroundColor: AppResources.colors.success,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                const Text('Failed to subscribe to topic. Please try again.'),
            backgroundColor: AppResources.colors.error,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: AppResources.colors.error,
        ),
      );
    }
  }

  void _toggleRequestChange() {
    setState(() {
      _isRequestChange = !_isRequestChange;
      if (_isRequestChange) {
        // Clear the text field when entering edit mode
        _topicController.clear();
      } else {
        // Restore the current subscribed topic when canceling
        _topicController.text = _currentSubscribedTopic ?? '';
      }
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });

    await _loadSubscribedTopic();

    setState(() {
      _isRefreshing = false;
    });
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
      resizeToAvoidBottomInset: false,
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  AppBar().preferredSize.height -
                  MediaQuery.of(context).padding.top,
            ),
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Credit Display
                  Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00C896),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        'Credit: ${_creditBalance.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]},')}',
                        style: AppResources.fonts.body1Bold.copyWith(
                          color: Colors.white,
                          fontSize: 16.sp,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),

                  // Subscribed Topic Input
                  TxtInputWidget(
                    name: !_isRequestChange
                        ? 'Subscribed Topic'
                        : "Enter Topic Key",
                    controller: _topicController,
                    hintText: _isRequestChange
                        ? 'Enter new topic key'
                        : (_currentSubscribedTopic ?? 'No topic subscribed'),
                    enable: _isRequestChange,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.done,
                    maxLines: 1,
                    boxBorder: Border.all(
                      color: Colors.grey.shade300,
                      width: 1,
                    ),
                    borderRadius: 8.r,
                    validator: (value) {
                      if (_isRequestChange &&
                          (value == null || value.trim().isEmpty)) {
                        return 'Topic name is required';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16.h),

                  // Show current subscription status
                  if (!_isRequestChange && _currentSubscribedTopic != null)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: AppResources.colors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: AppResources.colors.success.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: AppResources.colors.success,
                            size: 20.w,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              'Currently subscribed to: $_currentSubscribedTopic',
                              style: AppResources.fonts.body2.copyWith(
                                color: AppResources.colors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (!_isRequestChange && _currentSubscribedTopic == null)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning,
                            color: Colors.orange,
                            size: 20.w,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              'No topic subscribed yet. Click "Request Change" to subscribe.',
                              style: AppResources.fonts.body2.copyWith(
                                color: Colors.orange.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  SizedBox(height: 32.h),

                  // Request Change Button
                  Row(
                    children: [
                      if (_isRequestChange) ...[
                        Expanded(
                          child: SizedBox(
                            height: 50.h,
                            child: OutlinedButton(
                              onPressed: _isLoading
                                  ? null
                                  : () {
                                      setState(() {
                                        _isRequestChange = false;
                                        _topicController.text =
                                            _currentSubscribedTopic ?? '';
                                      });
                                    },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.grey.shade400),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: AppResources.fonts.buttonText.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: SizedBox(
                            height: 50.h,
                            child: ElevatedButton(
                              onPressed:
                                  _isLoading ? null : _confirmRequestChange,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppResources.colors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                disabledBackgroundColor: Colors.grey.shade400,
                              ),
                              child: _isLoading
                                  ? SizedBox(
                                      width: 20.w,
                                      height: 20.w,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      ),
                                    )
                                  : Text(
                                      'Confirm',
                                      style: AppResources.fonts.buttonText
                                          .copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ] else ...[
                        Expanded(
                          child: SizedBox(
                            height: 50.h,
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _isRequestChange = true;
                                  _topicController.clear();
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppResources.colors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                              child: Text(
                                'Request Change',
                                style: AppResources.fonts.buttonText.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
