import 'package:flutter/material.dart';

import 'importer.dart';
import 'style.dart';
import 'topics.dart';

Future<bool?> explain(BuildContext context, {bool importing = false}) =>
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        scrollable: true,
        title: Text(importing ? 'Import my posts' : 'How it works'),
        content: SizedBox(
          width: 440,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '1   Choose your own export',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Unzip your social archive first. Choose one file up to 8 MB. You can add more later.',
                style: body,
              ),
              const SizedBox(height: 10),
              const Text(
                'Instagram   •   posts_1.json\nFacebook   •   your_posts_1.json\nLinkedIn   •   Shares.csv',
                style: TextStyle(height: 1.7),
              ),
              const SizedBox(height: 18),
              const Text(
                '2   Review the topics',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'ConnectIQ matches English keywords in posts and captions on this device. Remove any guesses that don’t fit. Saving topics here is optional.',
                style: body,
              ),
              const SizedBox(height: 18),
              const Text(
                '3   Exchange interest cards',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Copy your approved topics and send them privately. Paste a card a friend shared with you to compare. Anyone with a copy can read or forward it.',
                style: body,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(importing ? 'Cancel' : 'Got it'),
          ),
          if (importing)
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Choose my file'),
            ),
        ],
      ),
    );

typedef Review = ({InterestCard card, bool remember});

class ReviewDialog extends StatefulWidget {
  const ReviewDialog({
    super.key,
    this.result,
    this.current,
    required this.remember,
  });
  final ImportResult? result;
  final InterestCard? current;
  final bool remember;
  @override
  State<ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<ReviewDialog> {
  late final topics = <Topic>{
    ...?widget.current?.topics,
    ...?widget.result?.mentions.keys,
  };
  late final selected = {...topics};
  late bool remember = widget.remember;

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: const Text('Review my interests'),
      content: SizedBox(
        width: 500,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (result != null) ...[
              Text(
                '${result.mentions.length} topics detected across ${result.postCount} posts.',
                style: body,
              ),
              const SizedBox(height: 6),
              const Text(
                'Counts show posts in this file. Keep only topics you want on your card.',
                style: body,
              ),
            ] else
              const Text(
                'Deselect a topic to remove it from your card.',
                style: body,
              ),
            for (final group in Group.values)
              if (topics.any((t) => t.group == group)) ...[
                const SizedBox(height: 16),
                Text(
                  group.label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Wrap(
                  spacing: 7,
                  children: [
                    for (final topic in topics.where((t) => t.group == group))
                      FilterChip(
                        label: Text(
                          [
                            topic.label,
                            if (result?.mentions[topic] != null)
                              result!.mentions[topic],
                          ].join(' · '),
                        ),
                        selected: selected.contains(topic),
                        onSelected: (v) => setState(() {
                          if (v) {
                            selected.add(topic);
                          } else {
                            selected.remove(topic);
                          }
                        }),
                      ),
                  ],
                ),
              ],
            const Divider(height: 30),
            CheckboxListTile(
              value: remember,
              onChanged: (v) => setState(() => remember = v!),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: const Text('Remember my card on this device'),
              subtitle: const Text(
                'Saves approved topics only. Leave off on shared devices.',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: selected.isEmpty
              ? null
              : () => Navigator.pop(context, (
                  card: InterestCard(selected),
                  remember: remember,
                )),
          child: Text('Use ${selected.length} topics'),
        ),
      ],
    );
  }
}

class FriendDialog extends StatefulWidget {
  const FriendDialog({super.key});
  @override
  State<FriendDialog> createState() => _FriendDialogState();
}

class _FriendDialogState extends State<FriendDialog> {
  final input = TextEditingController();
  String? error;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void submit() {
    try {
      final card = InterestCard.decode(input.text);
      Navigator.pop(context, card);
    } on FormatException catch (e) {
      setState(() => error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    title: const Text('Compare interests'),
    content: SizedBox(
      width: 440,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Paste a ConnectIQ card a friend sent you. Their topics stay in this session until you end the comparison.',
            style: body,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: input,
            autofocus: true,
            minLines: 3,
            maxLines: 6,
            autocorrect: false,
            enableSuggestions: false,
            maxLength: 1024,
            decoration: InputDecoration(
              labelText: 'Friend’s card',
              hintText: 'CIQ1/…',
              errorText: error,
              errorMaxLines: 3,
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: submit, child: const Text('Compare')),
    ],
  );
}
