
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'HomeScreen.dart';
import 'LocationScreen.dart';

// Message model
class EmergencyMessage {
  final String caregiverName;
  final String caregiverNumber;
  final String message;
  final DateTime dateTime;
  final String location;

  const EmergencyMessage({
    required this.caregiverName,
    required this.caregiverNumber,
    required this.message,
    required this.dateTime,
    required this.location,
  });
}

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  int _currentIndex = 2;

  // Sample messages for the frontend.
  // Replace these with actual sent messages when SOS integration is added.
  final List<EmergencyMessage> _messages = [
    EmergencyMessage(
      caregiverName: 'Mother',
      caregiverNumber: '03001234567',
      message:
          'Emergency! I need assistance. Please check my current location.',
      dateTime: DateTime(2026, 12, 1, 10, 30),
      location: 'https://maps.google.com/?q=31.5204,74.3587',
    ),
    EmergencyMessage(
      caregiverName: 'Father',
      caregiverNumber: '03007654321',
      message:
          'I have encountered an emergency. Please contact me immediately.',
      dateTime: DateTime(2026, 12, 1, 9, 15),
      location: 'https://maps.google.com/?q=31.4504,73.1350',
    ),
    EmergencyMessage(
      caregiverName: 'Mother',
      caregiverNumber: '03001234567',
      message: 'Please help me. I may need assistance.',
      dateTime: DateTime(2026, 11, 30, 18, 45),
      location: 'https://maps.google.com/?q=31.5204,74.3587',
    ),
    EmergencyMessage(
      caregiverName: 'Brother',
      caregiverNumber: '03009876543',
      message: 'Emergency alert! Please come to my location.',
      dateTime: DateTime(2026, 11, 29, 14, 20),
      location: 'https://maps.google.com/?q=31.5497,74.3436',
    ),
  ];

  // Return only the latest message for each caregiver.
  List<EmergencyMessage> get _latestMessages {
    final Map<String, EmergencyMessage> latestMessages = {};

    for (final message in _messages) {
      final number = message.caregiverNumber;
      final existingMessage = latestMessages[number];

      if (existingMessage == null ||
          message.dateTime.isAfter(existingMessage.dateTime)) {
        latestMessages[number] = message;
      }
    }

    final result = latestMessages.values.toList();

    // Show the newest messages first.
    result.sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return result;
  }

  // Add a new message and replace the previous one for that caregiver.
  void _saveLatestMessage(EmergencyMessage newMessage) {
    setState(() {
      _messages.removeWhere(
        (message) =>
            message.caregiverNumber == newMessage.caregiverNumber,
      );

      _messages.add(newMessage);
    });
  }

  // Format date and time.
  String _formatDateTime(DateTime dateTime) {
    final date = dateTime.toLocal();

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$day/$month/$year  $hour:$minute $period';
  }

  // Open the location in Google Maps.
  Future<void> _openLocation(String location) async {
    try {
      final uri = Uri.tryParse(location);

      if (uri == null ||
          (uri.scheme != 'https' && uri.scheme != 'http')) {
        throw Exception('Invalid location URL');
      }

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open the location.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open the location.'),
        ),
      );
    }
  }

  // Bottom navigation.
  void _onNavigationTap(int index) {
    if (index == 0) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
        (route) => false,
      );
    } else if (index == 1) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LocationScreen(),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = _latestMessages;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Color(0xFF063465),
          ),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const HomeScreen(),
              ),
              (route) => false,
            );
          },
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Messages',
          style: TextStyle(
            color: Color(0xFF063465),
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        automaticallyImplyLeading: false,
      ),

      body: messages.isEmpty
          ? const Center(
              child: Text(
                'No emergency messages yet.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];

                return _buildMessageCard(message);
              },
            ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: const Color(0xFF063465),
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onNavigationTap,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: const Color(0xFF063465),
            unselectedItemColor: const Color(0xFF063465),
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.location_on_outlined),
                activeIcon: Icon(Icons.location_on),
                label: 'Location',
              ),
              BottomNavigationBarItem(
                icon: SizedBox(
                  width: 20,
                  height: 20,
                  child: Image.asset(
                    'assets/icons/msglogo.png',
                    fit: BoxFit.contain,
                  ),
                ),
                activeIcon: SizedBox(
                  width: 24,
                  height: 24,
                  child: Image.asset(
                    'assets/icons/send.png',
                    fit: BoxFit.contain,
                    color: const Color(0xFF063465),
                    colorBlendMode: BlendMode.srcIn,
                  ),
                ),
                label: 'Messages',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Individual caregiver message card.
  Widget _buildMessageCard(EmergencyMessage message) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFB0C4DE),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Caregiver name.
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                color: Color(0xFF063465),
                size: 23,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message.caregiverName,
                  style: const TextStyle(
                    color: Color(0xFF063465),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Message and location section.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.message,
                  style: const TextStyle(
                    color: Color(0xFF333333),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 12),

                // Location link.
                InkWell(
                  onTap: () => _openLocation(message.location),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Color(0xFF063465),
                        size: 19,
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'View Location on Google Maps',
                          style: TextStyle(
                            color: Color(0xFF063465),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.open_in_new,
                        color: Color(0xFF063465),
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Date and time at the bottom-right.
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              _formatDateTime(message.dateTime),
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
