import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';

import 'topics.dart';

const maxBytes = 8 * 1024 * 1024;
const tooLarge = FormatException('Choose a posts file up to 8 MB.');

class ImportResult {
  const ImportResult(this.postCount, this.mentions);
  final int postCount;
  final Map<Topic, int> mentions;
}

Future<ImportResult?> pickExport() async {
  final file = await openFile(
    acceptedTypeGroups: const [
      XTypeGroup(
        label: 'Posts',
        extensions: ['json', 'csv'],
        mimeTypes: [
          'application/json',
          'text/csv',
          'text/comma-separated-values',
        ],
      ),
    ],
  );
  if (file == null) return null;
  if (await file.length() > maxBytes) throw tooLarge;
  return compute(readExport, await file.readAsBytes());
}

final _words = RegExp(r"[a-z]+(?:'[a-z]+)?");
final _ignore = RegExp(r'(?:https?://|www\.|@)\S+');
final _tokens = {
  for (final topic in Topic.values)
    for (final word in topic.aliases.toLowerCase().split(' ')) word: topic,
};

Set<Topic> _extract(String post) {
  final text = post.toLowerCase().replaceAll(_ignore, ' ');
  final matches = <Topic>{};
  for (final sentence in text.split(RegExp(r'[.!?;,\n]|\bbut\b'))) {
    var previous = '';
    var skip = 0;
    for (final token in _words.allMatches(sentence)) {
      final word = token[0]!;
      if (const {
        'hate',
        'hated',
        'dislike',
        'never',
        'not',
        'no',
        "don't",
        "can't",
      }.contains(word)) {
        skip = 3;
      } else if (skip > 0) {
        skip--;
      } else {
        final topic = _tokens['$previous$word'] ?? _tokens[word];
        if (topic != null) matches.add(topic);
      }
      previous = word;
    }
  }
  return matches;
}

// Read only post bodies. Never recursively collect strings, account details,
// messages, comments, contact lists, media paths or tagged people.
Iterable<String> _jsonPosts(String text) sync* {
  final doc = jsonDecode(text);
  final records = doc is Map ? doc['posts'] ?? doc['ig_posts'] : doc;
  if (records is! List) return;
  for (final row in records.whereType<Map>()) {
    final data = row['data'];
    final media = row['media'];
    if (data is List) {
      yield data
          .whereType<Map>()
          .map((d) => d['post'])
          .whereType<String>()
          .join(' ');
    } else if (media is List) {
      yield [
        row['title'],
        for (final m in media.whereType<Map>()) m['title'],
      ].whereType<String>().join(' ');
    } else if (row['caption'] is String) {
      yield row['caption'] as String;
    }
  }
}

Iterable<String> _csvPosts(String text) sync* {
  final rows = const CsvToListConverter(
    eol: '\n',
    shouldParseNumbers: false,
    allowInvalid: false,
  ).convert(text.replaceAll('\r\n', '\n'));
  if (rows.isEmpty) return;
  final col = rows.first.indexWhere(
    (header) => header.toString().trim().toLowerCase() == 'sharecommentary',
  );
  if (col < 0) return;
  for (final row in rows.skip(1)) {
    if (row.length > col && row[col] is String) yield row[col] as String;
  }
}

ImportResult readExport(Uint8List bytes) {
  if (bytes.length > maxBytes) throw tooLarge;
  final counts = <Topic, int>{};
  var posts = 0;
  try {
    final text = utf8.decode(bytes).trimLeft();
    final entries = text.startsWith('[') || text.startsWith('{')
        ? _jsonPosts(text)
        : _csvPosts(text);
    for (final post in entries) {
      if (post.trim().isEmpty) continue;
      posts++;
      for (final topic in _extract(post)) {
        counts.update(topic, (n) => n + 1, ifAbsent: () => 1);
      }
    }
  } on FormatException {
    throw const FormatException(
      'Could not read this export. Check the file format and UTF-8 encoding.',
    );
  } on ArgumentError {
    throw const FormatException(
      'Could not read this CSV. Choose a valid Shares.csv file.',
    );
  }
  if (posts == 0) {
    throw const FormatException(
      'No post text found. Choose an unzipped posts JSON or Shares.csv file.',
    );
  }
  if (counts.isEmpty) {
    throw FormatException(
      'No supported English topics found in $posts posts. Try another export.',
    );
  }
  return ImportResult(posts, counts);
}
