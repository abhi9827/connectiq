import 'package:flutter/material.dart';

import 'style.dart';
import 'topics.dart';

class Comparison extends StatelessWidget {
  const Comparison(this.result, {super.key, this.onClose});
  final Overlap result;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final demo = onClose == null;
    final score = Panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: Text('TOPIC OVERLAP', style: kicker)),
          const SizedBox(height: 20),
          Center(
            child: SizedBox.square(
              dimension: 158,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      tween: Tween(
                        begin: 0,
                        end: result.shared.length / result.all.length,
                      ),
                      builder: (context, value, child) =>
                          CircularProgressIndicator(
                            value: value,
                            strokeWidth: 13,
                            strokeCap: StrokeCap.round,
                            backgroundColor: mint,
                            color: teal,
                          ),
                    ),
                  ),
                  Text(
                    '${result.percent}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 39,
                      letterSpacing: -1.8,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 21),
          Text(
            '${result.shared.length} of ${result.all.length} topics in common',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            'Shared topics divided by all distinct topics on both cards. This measures interest overlap only.',
            textAlign: TextAlign.center,
            style: body.copyWith(fontSize: 13),
          ),
        ],
      ),
    );
    final breakdown = Panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Overlap by category', style: heading),
          const SizedBox(height: 4),
          const Text('Select a category to see the topics.', style: body),
          const SizedBox(height: 12),
          for (final entry in result.groups.entries)
            _Breakdown(entry.key, entry.value, demo: demo),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    demo ? 'Mira & Theo' : 'You & your friend',
                    style: heading.copyWith(fontSize: 25),
                  ),
                ),
                if (demo) ...[
                  const SizedBox(width: 12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xffffe8d9),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      child: Text(
                        'Sample comparison',
                        style: TextStyle(
                          color: Color(0xff914622),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (!demo)
              TextButton.icon(
                onPressed: onClose,
                icon: const Icon(Icons.close, size: 18),
                label: const Text('End comparison'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, c) => c.maxWidth < 740
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [score, const SizedBox(height: 16), breakdown],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: score),
                    const SizedBox(width: 20),
                    Expanded(flex: 7, child: breakdown),
                  ],
                ),
        ),
        const SizedBox(height: 18),
        _Conversation(result.shared.toList(), key: ValueKey(result)),
      ],
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown(this.group, this.value, {required this.demo});
  final Group group;
  final Overlap value;
  final bool demo;
  @override
  Widget build(BuildContext context) {
    final (icon, color) = group.style;
    return ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      dense: true,
      tilePadding: EdgeInsets.zero,
      minTileHeight: 51,
      childrenPadding: const EdgeInsets.only(bottom: 12),
      title: Row(
        children: [
          Icon(icon, size: 21, color: color),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: Text(
              group.label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: LinearProgressIndicator(
              value: value.shared.length / value.all.length,
              color: color,
              backgroundColor: color.withValues(alpha: 0.11),
              minHeight: 9,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 42,
            child: Text(
              '${value.percent}%',
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ],
      ),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (name, topics) in [
          ('Both', value.shared),
          (
            demo ? 'Mira only' : 'Your card only',
            value.mine.difference(value.theirs),
          ),
          (
            demo ? 'Theo only' : 'Friend’s card only',
            value.theirs.difference(value.mine),
          ),
        ])
          if (topics.isNotEmpty)
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$name  ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                  TextSpan(text: topics.map((t) => t.label).join(', ')),
                ],
              ),
              style: body,
            ),
      ],
    );
  }
}

class _Conversation extends StatefulWidget {
  const _Conversation(this.topics, {super.key});
  final List<Topic> topics;
  @override
  State<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<_Conversation> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final topics = widget.topics;
    final text = topics.isEmpty
        ? 'What have you enjoyed doing lately?'
        : switch (topics[index].group) {
            Group.outdoors =>
              'Is there a place you’d recommend for someone into ${topics[index].label.toLowerCase()}?',
            Group.food =>
              'What’s your favorite thing about ${topics[index].label.toLowerCase()}?',
            _ =>
              'How did you first get into ${topics[index].label.toLowerCase()}?',
          };
    return Panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            topics.isEmpty ? 'No shared topics yet' : 'Shared interests',
            style: heading,
          ),
          const SizedBox(height: 10),
          if (topics.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final topic in topics)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: mint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 7,
                      ),
                      child: Text(
                        topic.label,
                        style: const TextStyle(
                          color: teal,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
            )
          else
            const Text(
              'A card is only a snapshot. You may still have other things in common.',
              style: body,
            ),
          const Divider(height: 34),
          const Text('CONVERSATION STARTER', style: kicker),
          Row(
            children: [
              Expanded(
                child: Text(
                  '“$text”',
                  style: body.copyWith(fontSize: 17, color: ink),
                ),
              ),
              if (topics.length > 1)
                IconButton(
                  onPressed: () =>
                      setState(() => index = (index + 1) % topics.length),
                  tooltip: 'Another question',
                  icon: const Icon(Icons.refresh_rounded, color: teal),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
