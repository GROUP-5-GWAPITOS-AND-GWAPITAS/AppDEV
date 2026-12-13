import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../widgets/custom_app_bar.dart';

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;

  static const List<String> _quickPrompts = [
    'Find available electricians',
    'Show open repair jobs',
    'What are typical hourly rates?',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? presetText]) async {
    final text = (presetText ?? _controller.text).trim();
    if (text.isEmpty || _isLoading) return;

    setState(() {
      _messages.add({'text': text, 'isUser': true});
      _isLoading = true;
    });
    if (presetText == null) _controller.clear();
    _scrollToBottom();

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
        final reply = jsonDecode(response.body)['reply']?.toString() ??
            'I could not generate a response right now.';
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
      setState(() {
        _messages.add({'text': friendlyApiError(e), 'isUser': false});
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _scrollToBottom();
      }
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SkillShareColors.lightBackground,
      appBar: const CustomAppBar(
        activePage: SkillShareNavPage.aiChat,
        titleOverride: 'AI Assistant',
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.all(SkillShareSpacing.gutterLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header strip
                Row(
                  children: [
                    if (Navigator.canPop(context))
                      TextButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: const Text('Back'),
                        style: TextButton.styleFrom(
                          foregroundColor: SkillShareColors.lightPrimary,
                        ),
                      ),
                    const Spacer(),
                    const SkillSharePillTag(
                      label: 'SkillShare AI Online',
                      icon: Icons.smart_toy_outlined,
                      backgroundColor: SkillShareColors.tagMintBg,
                      textColor: SkillShareColors.tagMintText,
                    ),
                  ],
                ),
                const SizedBox(height: SkillShareSpacing.gutterSm),

                // Main Chat Container Card
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: SkillShareColors.lightSurface,
                      borderRadius: BorderRadius.circular(SkillShareRadius.lg),
                      border: Border.all(
                        color: SkillShareColors.lightOutlineVariant,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Card Title Header
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: SkillShareSpacing.gutterLg,
                            vertical: SkillShareSpacing.gutterMd,
                          ),
                          decoration: const BoxDecoration(
                            color: SkillShareColors.lightSurfaceContainerLow,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(SkillShareRadius.lg),
                            ),
                            border: Border(
                              bottom: BorderSide(
                                color: SkillShareColors.lightOutlineVariant,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: SkillShareColors.tagRoseBg,
                                  borderRadius:
                                      BorderRadius.circular(SkillShareRadius.md),
                                ),
                                child: const Icon(
                                  Icons.smart_toy_outlined,
                                  color: SkillShareColors.brandCoral,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: SkillShareSpacing.gutterMd),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SkillShare AI Assistant',
                                      style: SkillShareTextStyles.titleMd,
                                    ),
                                    Text(
                                      'Ask about verified pros, open jobs, rates, or scheduling',
                                      style: SkillShareTextStyles.bodySm,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Messages Area
                        Expanded(
                          child: _messages.isEmpty
                              ? Center(
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.all(
                                      SkillShareSpacing.gutterXl,
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 64,
                                          height: 64,
                                          decoration: const BoxDecoration(
                                            color: SkillShareColors.tagRoseBg,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.smart_toy_outlined,
                                            size: 32,
                                            color: SkillShareColors.brandCoral,
                                          ),
                                        ),
                                        const SizedBox(
                                          height: SkillShareSpacing.gutterMd,
                                        ),
                                        const Text(
                                          'How can I help you today?',
                                          style: SkillShareTextStyles.headlineMd,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(
                                          height: SkillShareSpacing.gutterXs,
                                        ),
                                        const Text(
                                          'Get instant answers from live SkillShare jobs and local tradespeople.',
                                          style: SkillShareTextStyles.bodyMd,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(
                                          height: SkillShareSpacing.gutterLg,
                                        ),
                                        Wrap(
                                          alignment: WrapAlignment.center,
                                          spacing: SkillShareSpacing.gutterSm,
                                          runSpacing: SkillShareSpacing.gutterSm,
                                          children: _quickPrompts
                                              .map(
                                                (prompt) => ActionChip(
                                                  label: Text(
                                                    prompt,
                                                    style: SkillShareTextStyles
                                                        .labelSm
                                                        .copyWith(
                                                      color: SkillShareColors
                                                          .lightPrimary,
                                                    ),
                                                  ),
                                                  backgroundColor:
                                                      SkillShareColors.tagBlueBg,
                                                  side: BorderSide.none,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      SkillShareRadius.full,
                                                    ),
                                                  ),
                                                  onPressed: () =>
                                                      _sendMessage(prompt),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  controller: _scrollController,
                                  padding: const EdgeInsets.all(
                                    SkillShareSpacing.gutterMd,
                                  ),
                                  itemCount: _messages.length,
                                  itemBuilder: (context, index) {
                                    final msg = _messages[index];
                                    return _AiBubble(
                                      text: msg['text'].toString(),
                                      isUser: msg['isUser'] == true,
                                    );
                                  },
                                ),
                        ),

                        if (_isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: SkillShareSpacing.gutterSm,
                            ),
                            child: SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: SkillShareColors.brandCoral,
                              ),
                            ),
                          ),

                        // Input Bar
                        Container(
                          padding: const EdgeInsets.all(SkillShareSpacing.gutterMd),
                          decoration: const BoxDecoration(
                            color: SkillShareColors.lightSurface,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(SkillShareRadius.lg),
                            ),
                            border: Border(
                              top: BorderSide(
                                color: SkillShareColors.lightOutlineVariant,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _controller,
                                  onSubmitted: (_) => _sendMessage(),
                                  decoration: InputDecoration(
                                    hintText:
                                        'Ask about pros, rates, or scheduling...',
                                    hintStyle: SkillShareTextStyles.bodySm,
                                    filled: true,
                                    fillColor:
                                        SkillShareColors.lightSurfaceContainerLow,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: SkillShareSpacing.gutterMd,
                                      vertical: 12,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        SkillShareRadius.full,
                                      ),
                                      borderSide: const BorderSide(
                                        color:
                                            SkillShareColors.lightOutlineVariant,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        SkillShareRadius.full,
                                      ),
                                      borderSide: const BorderSide(
                                        color:
                                            SkillShareColors.lightOutlineVariant,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        SkillShareRadius.full,
                                      ),
                                      borderSide: const BorderSide(
                                        color: SkillShareColors.lightPrimary,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: SkillShareSpacing.gutterSm),
                              ElevatedButton(
                                onPressed: _isLoading ? null : () => _sendMessage(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: SkillShareColors.brandCoral,
                                  foregroundColor: SkillShareColors.onBrandCoral,
                                  elevation: 0,
                                  shape: const CircleBorder(),
                                  padding: const EdgeInsets.all(14),
                                ),
                                child: const Icon(Icons.send_rounded, size: 20),
                              ),
                            ],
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
    );
  }
}

class _AiBubble extends StatelessWidget {
  final String text;
  final bool isUser;

  const _AiBubble({required this.text, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        padding: const EdgeInsets.symmetric(
          horizontal: SkillShareSpacing.gutterMd,
          vertical: 12,
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.72,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? SkillShareColors.lightPrimary
              : SkillShareColors.lightSurfaceContainerLow,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(SkillShareRadius.md),
            topRight: const Radius.circular(SkillShareRadius.md),
            bottomLeft:
                isUser ? const Radius.circular(SkillShareRadius.md) : Radius.zero,
            bottomRight:
                isUser ? Radius.zero : const Radius.circular(SkillShareRadius.md),
          ),
          border: isUser
              ? null
              : Border.all(color: SkillShareColors.lightOutlineVariant),
        ),
        child: _buildFormattedText(),
      ),
    );
  }

  Widget _buildFormattedText() {
    if (isUser) {
      return Text(
        text,
        style: SkillShareTextStyles.bodyMd.copyWith(
          color: SkillShareColors.lightOnPrimary,
        ),
      );
    }

    final List<TextSpan> spans = [];
    final RegExp exp = RegExp(r'\*\*(.*?)\*\*|\*(.*?)\*');
    int start = 0;

    for (final match in exp.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(
          text: text.substring(start, match.start),
          style: SkillShareTextStyles.bodyMd.copyWith(
            color: SkillShareColors.lightOnSurface,
          ),
        ));
      }
      if (match.group(1) != null) {
        spans.add(TextSpan(
          text: match.group(1),
          style: SkillShareTextStyles.bodyMd.copyWith(
            color: SkillShareColors.lightOnSurface,
            fontWeight: FontWeight.w700,
          ),
        ));
      } else if (match.group(2) != null) {
        spans.add(TextSpan(
          text: match.group(2),
          style: SkillShareTextStyles.bodyMd.copyWith(
            color: SkillShareColors.lightOnSurface,
            fontStyle: FontStyle.italic,
          ),
        ));
      }
      start = match.end;
    }

    if (start < text.length) {
      spans.add(TextSpan(
        text: text.substring(start),
        style: SkillShareTextStyles.bodyMd.copyWith(
          color: SkillShareColors.lightOnSurface,
        ),
      ));
    }

    return RichText(text: TextSpan(children: spans));
  }
}
