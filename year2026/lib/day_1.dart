// ignore_for_file: unused_import

import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:collection_ext/all.dart';
import 'package:directed_graph/directed_graph.dart';
import 'package:year2026/common.dart';

void main() {
  final input =
      readInput(1)
          .map(int.parse)
          .groupFoldBy((e) => e, (total, _) => (total as int? ?? 0) + 1)
        ..sortByValue((a, b) => b.compareTo(a));
  //..sortByValue((a, b) => a.compareTo(b));
  final top3 = input.keys.toList().take(3);
  print(top3);
  final sum = top3.fold(1, (sum, element) => sum * element);
  print(sum);
}
