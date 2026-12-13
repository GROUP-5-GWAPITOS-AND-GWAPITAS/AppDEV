import 'package:flutter/material.dart';
import '../core/theme.dart';

class ChatMessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;

  const ChatMessageBubble({
    super.key,
    required this.text,
    required this.isUser,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
        decoration: BoxDecoration(
          color: isUser ? userBubbleBlue : surfaceContainerHigh,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: isUser ? const Radius.circular(12) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(12),
          ),
        ),
        // Use RichText to parse markdown bold/italics
        child: _buildFormattedText(),
      ),
    );
  }

  Widget _buildFormattedText() {
    // If it's the user's message, just show it normally
    if (isUser) {
      return Text(
        text,
        style: const TextStyle(color: surfaceWhite, fontSize: 14, height: 1.4),
      );
    }

    // For AI messages, parse **bold** and *italic*
    final List<TextSpan> spans = [];
    final RegExp exp = RegExp(r'\*\*(.*?)\*\*|\*(.*?)\*');
    int start = 0;
    final matches = exp.allMatches(text);

    for (final match in matches) {
      if (match.start > start) {
        // Add text before the match
        spans.add(TextSpan(
          text: text.substring(start, match.start),
          style: const TextStyle(color: onBackground, fontSize: 14, height: 1.4),
        ));
      }

      if (match.group(1) != null) {
        // Bold text
        spans.add(TextSpan(
          text: match.group(1),
          style: const TextStyle(color: onBackground, fontSize: 14, fontWeight: FontWeight.bold, height: 1.4),
        ));
      } else if (match.group(2) != null) {
        // Italic text
        spans.add(TextSpan(
          text: match.group(2),
          style: const TextStyle(color: onBackground, fontSize: 14, fontStyle: FontStyle.italic, height: 1.4),
        ));
      }
      start = match.end;
    }

    if (start < text.length) {
      // Add remaining text
      spans.add(TextSpan(
        text: text.substring(start),
        style: const TextStyle(color: onBackground, fontSize: 14, height: 1.4),
      ));
    }

    return RichText(
      text: TextSpan(children: spans),
    );
  }
}