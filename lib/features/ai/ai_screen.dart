import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/neumorphic_container.dart';
import 'ai_controller.dart';

class AiScreen extends ConsumerWidget {
  const AiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(aiControllerProvider);
    final textController = TextEditingController();

    return Scaffold(
      backgroundColor: AppColors.backgroundStart,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'AI Assistant',
                    style: GoogleFonts.outfit(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  NeumorphicContainer(
                    padding: const EdgeInsets.all(10),
                    borderRadius: 12,
                    child: const Icon(
                      Icons.psychology,
                      color: AppColors.primaryAccent,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: messages.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.chat_bubble_outline,
                            size: 64,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Ask me anything about your studies!',
                            style: GoogleFonts.outfit(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ).animate().fadeIn(),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        return Align(
                          alignment: msg.isUser
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.75,
                            ),
                            decoration: BoxDecoration(
                              color: msg.isUser
                                  ? AppColors.primaryAccent
                                  : AppColors.cardSurface,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: msg.isUser
                                    ? const Radius.circular(16)
                                    : Radius.circular(0),
                                bottomRight: msg.isUser
                                    ? Radius.circular(0)
                                    : const Radius.circular(16),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.shadowDark,
                                  offset: Offset(2, 2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  msg.text,
                                  style: GoogleFonts.outfit(
                                    color: msg.isUser
                                        ? AppColors.cardSurface
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('HH:mm').format(msg.timestamp),
                                  style: GoogleFonts.outfit(
                                    fontSize: 10,
                                    color: msg.isUser
                                        ? AppColors.cardSurface.withValues(
                                            alpha: 0.7,
                                          )
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn().slideY(begin: 0.1),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  Expanded(
                    child: NeumorphicContainer(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      borderRadius: 24,
                      child: TextField(
                        controller: textController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: TextStyle(color: AppColors.textMuted),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: () {
                      if (textController.text.isNotEmpty) {
                        ref
                            .read(aiControllerProvider.notifier)
                            .sendMessage(textController.text);
                        textController.clear();
                      }
                    },
                    child: const NeumorphicContainer(
                      padding: EdgeInsets.all(16),
                      shape: BoxShape.circle,
                      child: Icon(Icons.send, color: AppColors.primaryAccent),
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
