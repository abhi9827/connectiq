import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/provider_type.dart';
import '../app/linklens_providers.dart';

class AskLinkLensModal extends ConsumerStatefulWidget {
  const AskLinkLensModal({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AskLinkLensModal(),
    );
  }

  @override
  ConsumerState<AskLinkLensModal> createState() => _AskLinkLensModalState();
}

class _AskLinkLensModalState extends ConsumerState<AskLinkLensModal> {
  final TextEditingController _queryController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<String> _samplePrompts = [
    'What public information connects Alex to F1Soft?',
    'What topics does Alex frequently discuss?',
    'Where did Alex publicly mention Flutter?',
    'Show the public connection between Alex and Taylor Lee.',
    'What companies appear in this network?',
    'What changed in Alex\'s public profile over the last year?',
  ];

  @override
  void dispose() {
    _queryController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _submitQuery(String text) {
    if (text.trim().isEmpty) return;
    ref.read(chatProvider.notifier).ask(text.trim());
    _queryController.clear();
    Future.delayed(const Duration(milliseconds: 150), () {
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
    final messages = ref.watch(chatProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: const BoxDecoration(
        color: AppTheme.darkCanvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppTheme.darkCardBorder, width: 1.5)),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.darkCardBorder,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.primaryNeon, AppTheme.accentViolet],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ask LINKLENS',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textHighEmphasis,
                              ),
                            ),
                            Text(
                              'Grounded Public Intelligence • Zero Private Inferences',
                              style: TextStyle(fontSize: 11, color: AppTheme.textMediumEmphasis),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppTheme.textMediumEmphasis),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(),

          // Suggested Prompts Chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _samplePrompts.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final prompt = _samplePrompts[index];
                return ActionChip(
                  backgroundColor: AppTheme.darkCard,
                  avatar: const Icon(Icons.chat_bubble_outline, size: 14, color: AppTheme.secondaryNeon),
                  label: Text(prompt, style: const TextStyle(fontSize: 12, color: AppTheme.textHighEmphasis)),
                  onPressed: () => _submitQuery(prompt),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Chat messages list
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isUser = msg.sender == 'user';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                    children: [
                      if (!isUser) ...[
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppTheme.primaryNeon.withValues(alpha: 0.2),
                          child: const Icon(Icons.auto_awesome, size: 16, color: AppTheme.primaryNeon),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isUser ? AppTheme.primaryNeon : AppTheme.darkCard,
                            borderRadius: BorderRadius.circular(16).copyWith(
                              bottomRight: isUser ? const Radius.circular(2) : const Radius.circular(16),
                              bottomLeft: !isUser ? const Radius.circular(2) : const Radius.circular(16),
                            ),
                            border: Border.all(
                              color: isUser ? Colors.transparent : AppTheme.darkCardBorder,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                msg.text,
                                style: TextStyle(
                                  color: isUser ? Colors.white : AppTheme.textHighEmphasis,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                              if (msg.evidences.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                const Divider(),
                                const SizedBox(height: 8),
                                const Text(
                                  'SUPPORTING PUBLIC EVIDENCE',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textLowEmphasis,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: msg.evidences.map((ev) {
                                    return InkWell(
                                      onTap: () {
                                        ref.read(activeEvidenceProvider.notifier).state = ev;
                                        ref.read(isEvidenceDrawerOpenProvider.notifier).state = true;
                                        Navigator.of(context).pop();
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppTheme.darkCanvas,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: AppTheme.darkCardBorder),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.link, size: 14, color: AppTheme.secondaryNeon),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${ev.platformName ?? ev.provider.displayName} • ${ev.claim != null && ev.claim!.length > 28 ? ev.claim!.substring(0, 28) : (ev.claim ?? "Source")}...',
                                              style: const TextStyle(fontSize: 11, color: AppTheme.secondaryNeon),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (isUser) ...[
                        const SizedBox(width: 12),
                        const CircleAvatar(
                          radius: 16,
                          backgroundColor: AppTheme.darkCard,
                          child: Icon(Icons.person, size: 16, color: AppTheme.textHighEmphasis),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),

          // Input field
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppTheme.darkCard,
              border: Border(top: BorderSide(color: AppTheme.darkCardBorder)),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _queryController,
                      style: const TextStyle(color: AppTheme.textHighEmphasis, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Ask about public connections, sources, or timeline...',
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onSubmitted: _submitQuery,
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.primaryNeon,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.arrow_upward_rounded),
                    onPressed: () => _submitQuery(_queryController.text),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
