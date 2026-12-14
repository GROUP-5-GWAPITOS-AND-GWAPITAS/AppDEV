import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/chat_message_bubble.dart';

class DirectMessageScreen extends StatefulWidget {
  final String jobId;
  final String senderId;
  final String receiverId;
  final String receiverName;

  const DirectMessageScreen({
    super.key,
    this.jobId = '',
    this.senderId = '',
    required this.receiverId,
    required this.receiverName,
  });

  @override
  State<DirectMessageScreen> createState() => _DirectMessageScreenState();
}

class _DirectMessageScreenState extends State<DirectMessageScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;

  String get _effectiveSenderId {
    if (widget.senderId.isNotEmpty) return widget.senderId;
    return context.read<AuthProvider>().userId ?? '';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchMessages();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _fetchMessages() async {
    final senderId = _effectiveSenderId;
    if (senderId.isEmpty || widget.receiverId.isEmpty) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final base =
          '$apiBaseUrl/api/chat/direct/$senderId/${widget.receiverId}';
      final uri = widget.jobId.isNotEmpty
          ? Uri.parse('$base?jobId=${Uri.encodeComponent(widget.jobId)}')
          : Uri.parse(base);

      final response = await http.get(uri).timeout(apiTimeout);
      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List<dynamic>;
        setState(() {
          _messages = decoded
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();
          _isLoading = false;
        });
        _scrollToBottom();
      } else {
        setState(() => _isLoading = false);
        showApiErrorSnackBar(
          context,
          Exception('Failed to load chat (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showApiErrorSnackBar(context, e);
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    final senderId = _effectiveSenderId;
    if (senderId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in again to send messages.'),
          backgroundColor: errorColor,
        ),
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      final auth = context.read<AuthProvider>();
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/api/chat/direct'),
            headers: {
              'Content-Type': 'application/json',
              if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
            },
            body: jsonEncode({
              'senderId': senderId,
              'receiverId': widget.receiverId,
              'jobId': widget.jobId,
              'message': text,
            }),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 201 || response.statusCode == 200) {
        _messageController.clear();
        await _fetchMessages();
      } else {
        showApiErrorSnackBar(
          context,
          Exception('Failed to send message (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      showApiErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.receiverName.trim().isNotEmpty
        ? widget.receiverName.trim()[0].toUpperCase()
        : 'U';
    final senderId = context.watch<AuthProvider>().userId ?? widget.senderId;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3F6),
      appBar: AppBar(
        backgroundColor: primaryNavy,
        foregroundColor: surfaceWhite,
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: SkillShareColors.brandCoral,
              child: Text(
                initial,
                style: const TextStyle(
                  color: surfaceWhite,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.receiverName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: surfaceWhite,
                    ),
                  ),
                  Text(
                    widget.jobId.isNotEmpty
                        ? 'Job Discussion'
                        : 'Direct Message',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh messages',
            icon: const Icon(Icons.refresh_rounded, color: surfaceWhite),
            onPressed: _fetchMessages,
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFFF5F3F6),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: surfaceWhite,
              child: Column(
                children: [
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: SkillShareColors.brandCoral,
                            ),
                          )
                        : _messages.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: const BoxDecoration(
                                          color: SkillShareColors.tagRoseBg,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.chat_bubble_outline_rounded,
                                          size: 32,
                                          color: SkillShareColors.brandCoral,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Start a conversation with ${widget.receiverName}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: primaryNavy,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        'Messages are saved to the database so both sides can pick up anytime.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: _fetchMessages,
                                color: SkillShareColors.brandCoral,
                                child: ListView.builder(
                                  controller: _scrollController,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  itemCount: _messages.length,
                                  itemBuilder: (context, index) {
                                    final msg = _messages[index];
                                    final isUser =
                                        msg['senderId']?.toString() == senderId;
                                    return ChatMessageBubble(
                                      text: msg['message']?.toString() ?? '',
                                      isUser: isUser,
                                    );
                                  },
                                ),
                              ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: surfaceWhite,
                      border: Border(
                        top: BorderSide(color: outlineVariant),
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              onSubmitted: (_) => _sendMessage(),
                              decoration: InputDecoration(
                                hintText: 'Message ${widget.receiverName}...',
                                filled: true,
                                fillColor: bgBackground,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide:
                                      const BorderSide(color: outlineVariant),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide:
                                      const BorderSide(color: outlineVariant),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: const BorderSide(
                                    color: primaryNavy,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          CircleAvatar(
                            radius: 23,
                            backgroundColor: SkillShareColors.brandCoral,
                            child: _isSending
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: surfaceWhite,
                                    ),
                                  )
                                : IconButton(
                                    tooltip: 'Send message',
                                    icon: const Icon(
                                      Icons.send_rounded,
                                      color: surfaceWhite,
                                    ),
                                    onPressed: _sendMessage,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
