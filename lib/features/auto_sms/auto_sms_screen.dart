import 'package:flutter/material.dart';
import 'package:riverpod_mvc/services/sms_service.dart';
import 'package:go_router/go_router.dart';
import 'dart:math';

class AutoSmsScreen extends StatefulWidget {
  const AutoSmsScreen({super.key});

  @override
  State<AutoSmsScreen> createState() => _AutoSmsScreenState();
}

class _AutoSmsScreenState extends State<AutoSmsScreen> {
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  List<String> _phoneNumbers = [];
  Map<String, String> _smsStatus = {}; // Track SMS status for each number
  bool _isSending = false;
  String? _currentSendingNumber;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _checkSmsPermission();
  }

  Future<void> _checkSmsPermission() async {
    final hasPermission = await SmsService.hasPermission();
    setState(() {
      _hasPermission = hasPermission;
    });
  }

  Future<void> _requestSmsPermission() async {
    final hasPermission = await SmsService.requestPermission();
    setState(() {
      _hasPermission = hasPermission;
    });

    if (!hasPermission) {
      _showPermissionDialog();
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('SMS Permission Required'),
        content: const Text(
          'This app needs SMS permission to send messages. Please grant the permission in settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // List of random messages
  final List<String> _randomMessages = [
    "Hello! Have a great day!",
    "Hope you're doing well today!",
    "Wishing you all the best!",
    "Take care and stay safe!",
    "Sending you positive vibes!",
    "Hope your day is amazing!",
    "Stay awesome!",
    "Have a wonderful day ahead!",
  ];

  String _generateRandomString(int length) {
    const String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
    final Random random = Random();
    return String.fromCharCodes(Iterable.generate(
        length, (_) => chars.codeUnitAt(random.nextInt(chars.length))));
  }

  void _submitPhoneNumbers() {
    String inputText = _phoneNumberController.text.trim();
    if (inputText.isEmpty) return;

    // Split by new lines and filter out empty lines
    List<String> phoneNumbers = inputText
        .split('\n')
        .map((phone) => phone.trim())
        .where((phone) => phone.isNotEmpty)
        .toList();

    setState(() {
      _phoneNumbers = phoneNumbers;
      _smsStatus.clear(); // Clear previous status
    });
  }

  void _clearList() {
    setState(() {
      _phoneNumbers.clear();
      _phoneNumberController.clear();
      _messageController.clear();
      _smsStatus.clear();
    });
  }

  Future<void> _sendSmsToAll() async {
    if (_phoneNumbers.isEmpty) return;

    // Check SMS permission before sending
    if (!_hasPermission) {
      await _requestSmsPermission();
      if (!_hasPermission) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('SMS permission is required to send messages'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    setState(() {
      _isSending = true;
      _smsStatus.clear();
    });

    final random = Random();

    for (String phoneNumber in _phoneNumbers) {
      setState(() {
        _currentSendingNumber = phoneNumber;
      });

      try {
        // Generate random 6-digit account number and 6-character code
        String randomAccount =
            (100000 + random.nextInt(900000)).toString(); // 6 digits
        String randomCode =
            _generateRandomString(6); // 6 characters like "Asbcrt"

        // Use custom message if provided, otherwise use random message
        String messageToSend = _messageController.text.trim().isNotEmpty
            ? _messageController.text.trim()
            : "Account: $randomAccount is your GShop account verification code. $randomCode";

        // Send SMS
        bool result = await SmsService.sendSms(
          phoneNumber: phoneNumber,
          message: messageToSend,
        );

        setState(() {
          _smsStatus[phoneNumber] = result ? 'success' : 'failed';
        }); // Small delay between sends
        await Future.delayed(const Duration(seconds: 1));
      } catch (e) {
        setState(() {
          _smsStatus[phoneNumber] = 'failed';
        });
      }
    }

    setState(() {
      _isSending = false;
      _currentSendingNumber = null;
    });

    // Show completion dialog
    _showCompletionDialog();
  }

  void _showCompletionDialog() {
    int successCount =
        _smsStatus.values.where((status) => status == 'success').length;
    int failedCount =
        _smsStatus.values.where((status) => status == 'failed').length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('SMS Sending Complete'),
        content: Text('Successfully sent: $successCount\nFailed: $failedCount'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _phoneNumberController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('Auto SMS'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: _requestSmsPermission,
            icon: Icon(
              _hasPermission ? Icons.check_circle : Icons.warning,
              color: _hasPermission ? Colors.green : Colors.orange,
            ),
            tooltip: _hasPermission
                ? 'SMS Permission Granted'
                : 'Request SMS Permission',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'gateway':
                  context.go('/sms-gateway');
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'gateway',
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8),
                    Text('SMS Gateway'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Permission Status Card
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: _hasPermission
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                border: Border.all(
                  color: _hasPermission ? Colors.green : Colors.orange,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    _hasPermission ? Icons.check_circle : Icons.warning,
                    color: _hasPermission ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _hasPermission
                          ? 'SMS Permission Granted - Ready to send messages'
                          : 'SMS Permission Required - Tap to grant permission',
                      style: TextStyle(
                        color: _hasPermission
                            ? Colors.green.shade700
                            : Colors.orange.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (!_hasPermission)
                    TextButton(
                      onPressed: _requestSmsPermission,
                      child: const Text('Grant'),
                    ),
                ],
              ),
            ),
            const Text(
              'Enter Phone Numbers:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Enter one phone number per line',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneNumberController,
              maxLines: null,
              minLines: 8,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: '959896523133\n959896526772...',
                contentPadding: EdgeInsets.all(12),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Custom Message (optional):',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _messageController,
              maxLines: 3,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText:
                    'Enter your custom message or leave empty for random message',
                contentPadding: EdgeInsets.all(12),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _submitPhoneNumbers,
                    child: const Text('Submit'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clearList,
                    child: const Text('Clear'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_phoneNumbers.isNotEmpty) ...[
              Text(
                'Phone Numbers (${_phoneNumbers.length}):',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: _phoneNumbers.length,
                      itemBuilder: (context, index) {
                        String phoneNumber = _phoneNumbers[index];
                        String status = _smsStatus[phoneNumber] ?? '';
                        bool isCurrentlySending =
                            _currentSendingNumber == phoneNumber;

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).primaryColor,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            phoneNumber,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isCurrentlySending)
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              else if (status == 'success')
                                const Icon(Icons.check_circle,
                                    color: Colors.green)
                              else if (status == 'failed')
                                const Icon(Icons.error, color: Colors.red)
                              else
                                const SizedBox(width: 20),
                              const SizedBox(width: 8),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: _isSending
                                    ? null
                                    : () {
                                        setState(() {
                                          _phoneNumbers.removeAt(index);
                                          _smsStatus.remove(phoneNumber);
                                        });
                                      },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ElevatedButton(
                        onPressed: _isSending ? null : _sendSmsToAll,
                        child: _isSending
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(_currentSendingNumber != null
                                      ? 'Sending to $_currentSendingNumber...'
                                      : 'Sending SMS...'),
                                ],
                              )
                            : const Text('Send SMS Now'),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              const Expanded(
                child: Center(
                  child: Text(
                    'No phone numbers added yet.\nEnter phone numbers above and tap Submit.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
