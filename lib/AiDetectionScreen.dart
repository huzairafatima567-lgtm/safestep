
import 'package:flutter/material.dart';
import 'package:safestep/HomeScreen.dart';
import 'package:safestep/LocationScreen.dart';
import 'package:safestep/MessageScreen.dart';

class AiDetectionScreen extends StatefulWidget {
  const AiDetectionScreen({super.key});

  @override
  State<AiDetectionScreen> createState() => _AiDetectionScreenState();
}

class _AiDetectionScreenState extends State<AiDetectionScreen> {
  bool isAiDetectionOn = false;
  int _currentIndex = 0;

  // Toggle AI Detection ON/OFF
  void _toggleAiDetection() {
    setState(() {
      isAiDetectionOn = !isAiDetectionOn;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      // AppBar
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
        title: const Text(
          'AI Detection',
          style: TextStyle(
            color: Color(0xFF063465),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),

      // Main Screen
      body: Center(
        child: GestureDetector(
          onTap: _toggleAiDetection,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isAiDetectionOn
                  ? Colors.green.shade600
                  : const Color(0xFFEAF3FA),
              border: Border.all(
                color: isAiDetectionOn
                    ? Colors.green.shade800
                    : const Color(0xFF063465),
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.25),
                  blurRadius: 12,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.power_settings_new,
                  size: 65,
                  color: isAiDetectionOn
                      ? Colors.white
                      : const Color(0xFF063465),
                ),
                const SizedBox(height: 12),
                Text(
                  isAiDetectionOn ? 'STOP' : 'START',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isAiDetectionOn
                        ? Colors.white
                        : const Color(0xFF063465),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(
              color: Color(0xFF063465),
              width: 1,
            ),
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
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });

              if (index == 0) {
                Navigator.pop(context);
              } else if (index == 1) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LocationScreen(),
                  ),
                );
              } else if (index == 2) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                    builder: (context) => const MessagesScreen(),
                    ),
                );
              }
            },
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
}
