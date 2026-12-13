import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../widgets/chat_message_bubble.dart';
import '../widgets/responsive_widgets.dart';

class ChatPlaceholderScreen extends StatefulWidget {
  const ChatPlaceholderScreen({super.key});

  @override
  State<ChatPlaceholderScreen> createState() => _ChatPlaceholderScreenState();
}

class _ChatPlaceholderScreenState extends State<ChatPlaceholderScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    setState(() {
      _messages.add({'text': text, 'isUser': true});
      _isLoading = true;
    });
    _controller.clear();

    try {
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/api/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'message': text}),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final reply = jsonDecode(response.body)['reply'];
        setState(() {
          _messages.add({'text': reply, 'isUser': false});
        });
      } else {
        String errorText =
            'The AI assistant is temporarily busy, please try again later';
        try {
          final body = jsonDecode(response.body);
          errorText = (body['reply'] ?? body['error'] ?? errorText).toString();
        } catch (_) {}
        setState(() {
          _messages.add({
            'text': errorText,
            'isUser': false,
          });
        });
      }
    } catch (e) {
      if (!mounted) return;
      final friendly = friendlyApiError(e);
      setState(() {
        _messages.add({'text': friendly, 'isUser': false});
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: desktopOuterGrey,
      appBar: AppBar(
        backgroundColor: primaryNavy,
        foregroundColor: surfaceWhite,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Chat Assistant",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              "SkillsShare AI",
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: ResponsiveConstrainedBody(
        child: Column(
          children: [
            Expanded(
              child: _messages.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: EmptyStateWidget(
                          icon: Icons.chat_bubble_outline_rounded,
                          title: "Ask SkillsShare AI",
                          subtitle:
                              "Ask about available pros, open jobs, rates, or scheduling.",
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        return ChatMessageBubble(
                          text: msg['text'],
                          isUser: msg['isUser'],
                        );
                      },
                    ),
            ),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(color: accentOrange),
              ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: surfaceWhite,
                border: Border(top: BorderSide(color: outlineVariant)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: "Ask about pros, rates, or scheduling...",
                        filled: true,
                        fillColor: bgBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: outlineVariant),
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: accentOrange,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: primaryNavy),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
