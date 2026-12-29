import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'comparison.dart';
import 'dialogs.dart';
import 'importer.dart';
import 'style.dart';
import 'topics.dart';

class ConnectIQApp extends StatelessWidget {
  const ConnectIQApp({super.key, this.pick = pickExport});
  final Future<ImportResult?> Function() pick;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ConnectIQ',
    debugShowCheckedModeBanner: false,
    theme: connectTheme(),
    home: _Home(pick: pick),
  );
}

class _Home extends StatefulWidget {
  const _Home({required this.pick});
  final Future<ImportResult?> Function() pick;
  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  static const storageKey = 'connectiq.my.card.v1';
  final scroll = ScrollController();
  InterestCard? mine;
  Overlap? comparison;
  bool busy = true;
  bool remember = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    try {
      final value = await SharedPreferencesAsync().getString(storageKey);
      if (value != null) {
        remember = true;
        mine = InterestCard.decode(value);
      }
    } catch (_) {
      error = 'Could not load a saved card. Import your posts to start again.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _change(InterestCard? next, bool save) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (save) {
        await SharedPreferencesAsync().setString(storageKey, next!.encode());
      } else if (remember) {
        await SharedPreferencesAsync().remove(storageKey);
      }
      if (!mounted) return;
      setState(() {
        mine = next;
        comparison = null;
        remember = save;
      });
      if (scroll.hasClients) scroll.jumpTo(0);
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'Device storage unavailable. Your changes were not saved.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _review([ImportResult? result]) async {
    final review = await showDialog<Review>(
      context: context,
      builder: (_) =>
          ReviewDialog(result: result, current: mine, remember: remember),
    );
    if (mounted && review != null) await _change(review.card, review.remember);
  }

  Future<void> _import() async {
    if (await explain(context, importing: true) != true || !mounted) return;
    setState(() {
      busy = true;
      error = null;
    });
    ImportResult? result;
    try {
      result = await widget.pick();
    } on FormatException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Unable to open this file. Choose a readable JSON or CSV export.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
    if (mounted && result != null) await _review(result);
  }

  Future<void> _compare() async {
    final other = await showDialog<InterestCard>(
      context: context,
      builder: (_) => const FriendDialog(),
    );
    if (mounted && other != null) {
      setState(() => comparison = Overlap(mine!.topics, other.topics));
      scroll.jumpTo(0);
    }
  }

  Future<void> _clear() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear my card?'),
        content: const Text(
          'This removes your topics and comparison from ConnectIQ on this device. Copies you sent or put on the clipboard will remain.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear card'),
          ),
        ],
      ),
    );
    if (mounted && yes == true) await _change(null, false);
  }

  Future<void> _copy() async {
    final code = mine!.encode();
    try {
      await Clipboard.setData(ClipboardData(text: code));
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Card copied. Share it privately with your friend.',
              ),
            ),
          );
      }
    } catch (_) {
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Select and copy your card'),
            content: SelectableText(code),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 650;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          controller: scroll,
          padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: compact ? 12 : 20),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(child: Brand()),
                          ),
                        ),
                        if (!compact) ...[
                          const Icon(
                            Icons.shield_outlined,
                            color: muted,
                            size: 17,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Processed on device',
                            style: TextStyle(color: muted),
                          ),
                          const SizedBox(width: 22),
                        ],
                        if (compact)
                          IconButton(
                            tooltip: 'How it works',
                            onPressed: () => explain(context),
                            icon: const Icon(Icons.help_outline),
                          )
                        else
                          TextButton.icon(
                            onPressed: () => explain(context),
                            icon: const Icon(Icons.help_outline, size: 19),
                            label: const Text('How it works'),
                          ),
                      ],
                    ),
                  ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Panel(
                        Row(
                          children: [
                            Expanded(child: Text(error!)),
                            IconButton(
                              tooltip: 'Dismiss',
                              onPressed: () => setState(() => error = null),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                        color: const Color(0xffffe9dc),
                        padding: 12,
                      ),
                    ),
                  if (busy)
                    const Padding(
                      padding: EdgeInsets.all(60),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (mine == null) ...[
                    _Cover(onImport: _import),
                    const SizedBox(height: 30),
                    Comparison(example),
                  ] else ...[
                    if (comparison != null) ...[
                      Comparison(
                        comparison!,
                        key: ValueKey(comparison),
                        onClose: () => setState(() => comparison = null),
                      ),
                      const SizedBox(height: 22),
                    ],
                    Panel(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            remember
                                ? 'SAVED ON THIS DEVICE'
                                : 'THIS SESSION ONLY',
                            style: kicker,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'My interest card',
                            style: heading.copyWith(fontSize: 28),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Your card includes only the topics below. Send a copy privately, or compare with a card you received.',
                            style: body,
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              FilledButton.icon(
                                onPressed: _compare,
                                icon: const Icon(Icons.compare_arrows_rounded),
                                label: Text(
                                  comparison == null
                                      ? 'Compare with a friend'
                                      : 'Change friend',
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: _copy,
                                icon: const Icon(Icons.copy_rounded, size: 18),
                                label: const Text('Copy my card'),
                              ),
                            ],
                          ),
                          const Divider(height: 34),
                          for (final group in Group.values)
                            if (mine!.topics.any((t) => t.group == group))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          group.style.$1,
                                          color: group.style.$2,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            group.label,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 34),
                                      child: Text(
                                        mine!.topics
                                            .where((t) => t.group == group)
                                            .map((t) => t.label)
                                            .join('  ·  '),
                                        style: body,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          const Divider(),
                          Wrap(
                            spacing: 8,
                            children: [
                              TextButton.icon(
                                onPressed: _import,
                                icon: const Icon(Icons.add),
                                label: const Text('Add posts'),
                              ),
                              TextButton.icon(
                                onPressed: () => _review(),
                                icon: const Icon(Icons.tune),
                                label: const Text('Edit card'),
                              ),
                              TextButton.icon(
                                onPressed: _clear,
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Clear card'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Text(
                      'Your post text stays on this device.',
                      style: body,
                      textAlign: TextAlign.center,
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

class _Cover extends StatelessWidget {
  const _Cover({required this.onImport});
  final VoidCallback onImport;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final small = c.maxWidth < 750;
      return ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: ColoredBox(
          color: mint,
          child: Stack(
            children: [
              Positioned.fill(
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: SizedBox(
                    width: small ? 300 : c.maxWidth * .51,
                    height: small ? 146 : c.maxWidth * .266,
                    child: const CustomPaint(painter: Landscape()),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  small ? 23 : 40,
                  small ? 24 : 34,
                  small ? 23 : 32,
                  small ? 125 : 34,
                ),
                child: SizedBox(
                  width: small ? double.infinity : c.maxWidth * .46,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Find your common ground',
                        style: TextStyle(
                          fontSize: small ? 32 : 42,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.5,
                          height: 1.08,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Turn your exported posts into an interest card. Swap cards with a friend to see what you share.',
                        style: body.copyWith(
                          fontSize: 16,
                          color: const Color(0xff395d54),
                        ),
                      ),
                      const SizedBox(height: 22),
                      FilledButton.icon(
                        onPressed: onImport,
                        icon: const Icon(Icons.file_upload_outlined),
                        label: const Text('Import my posts'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
