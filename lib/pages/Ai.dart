import 'dart:convert';
import 'package:babycare/core/colors.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';

import '../providers/Health_provider.dart';

class Ai extends StatefulWidget {
  const Ai({super.key});

  @override
  State<Ai> createState() => _AiState();
}

class _AiState extends State<Ai> {
  final List<Map<String, String>> _messages = [
    {'role': 'bot', 'text': 'Hello, how can I help you?'}
  ];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  final String _apiUrl = 'https://abla-t-baby-care-ai-api.hf.space/chat';
  //final String _babyId = 'baby_001';

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // 1. استخدام Providers بشكل صحيح
    final babyInfo = Provider.of<BabyInfoProvider>(context, listen: false);
    final health = Provider.of<Health>(context, listen: false);

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      // 2. تجهيز البيانات للإرسال
      final Map<String, dynamic> requestPayload = {
        'message': text,
        "baby_data": {
          'name': babyInfo.childName ?? "Unknown",
          'gender': babyInfo.gender ?? "Unknown",
          'age_months': babyInfo.ageMonths ?? 0,
          'temp': health.temp ?? 0.0,
          'SpO2': health.breathing ?? 0.0,
          'heart_rate': health.heartRate ?? 0.0,
          "vaccins_complete":babyInfo.completedVaccines,
          "vaccins_upcomping":babyInfo.getVaccinesForMonth(babyInfo.ageMonths),

        }
      };

      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestPayload),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _messages.add({'role': 'bot', 'text': data['reply'] ?? "No reply received"});
        });
      } else {
        setState(() {
          _messages.add({'role': 'bot', 'text': 'Error: Server returned ${response.statusCode}'});
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({'role': 'bot', 'text': 'Network error. Please check your connection.'});
      });
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // استدعاء البيانات من الـ Provider
    final babyInfo = context.watch<BabyInfoProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return msg['role'] == 'user'
                    ? _buildUserBubble(msg['text']!, babyInfo) // تمرير babyInfo هنا
                    : _buildBotBubble(msg['text']!);
              },
            ),
          ),
          if (_isLoading) _buildThinkingIndicator(),
          _buildInputArea(),
        ],
      ),
    );
  }

  // BOT BUBBLE WITH MARKDOWN
  Widget _buildBotBubble(String message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            "assets/icons/chat.png",
            width: 24,
            height: 24,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.smart_toy, size: 24),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(15),
              ),
              child: MarkdownBody(
                data: message,
                styleSheet: MarkdownStyleSheet(
                  p: const TextStyle(fontSize: 14, height: 1.4, color: Colors.black87),
                  strong: const TextStyle(fontWeight: FontWeight.bold),
                  listBullet: const TextStyle(color: BabyCareColors.secondGreen),
                ),
              ),
            ),
          ),
          const SizedBox(width: 32),
        ],
      ),
    );
  }

  // USER BUBBLE (تأخذ babyInfo كمعامل)
  Widget _buildUserBubble(String message, BabyInfoProvider babyInfo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 40),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: BabyCareColors.primaryGreen,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
                ],
              ),
              child: Text(
                  message,
                  style: const TextStyle(color: BabyCareColors.secondGreen, fontSize: 14)
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: BabyCareColors.primaryGreen, width: 1.5),
              image: DecorationImage(
                image: AssetImage(
                  babyInfo.gender == 'girl'
                      ? 'assets/icons/Cat.jpg'
                      : 'assets/lion-avatar.jpg',
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThinkingIndicator() {
    return const Padding(
      padding: EdgeInsets.only(left: 16, bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: BabyCareColors.secondGreen)),
          SizedBox(width: 10),
          Text("AI is typing...", style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: BabyCareColors.primaryGreen,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintStyle: TextStyle(color: BabyCareColors.secondGreen, fontSize: 12),
                border: InputBorder.none,
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          IconButton(
            onPressed: _sendMessage,
            icon: Transform.rotate(
              angle: -0.4,
              child: const Icon(Icons.send_rounded, color: BabyCareColors.secondGreen),
            ),
          ),
        ],
      ),
    );
  }
}