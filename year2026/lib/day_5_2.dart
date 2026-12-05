// ignore_for_file: unused_import

import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:collection_ext/all.dart';
import 'package:year2026/common.dart';

void main() {
  final input = readInput(5)[0].split(' ').map(toFunction).toList();
  final results = <int>{};
  final stack = [0];
  while (stack.isNotEmpty) {
    final current = stack.removeLast();
    for (var f in input) {
      final result = f(current);
      if (result.$1 && !results.contains(result.$2)) {
        results.add(result.$2);
        stack.add(result.$2);
      }
    }
  }

  final sum = results.sum;
  print(sum);
}

(bool, int) Function(int) toFunction(String s) {
  final button = s.replaceAll('[', '').replaceAll(']', '');
  final first = button[0];
  final (bool, int) Function(int) function = switch (first) {
    '*' => (x) => (true, x * int.parse(button.substring(1))),
    '/' => (x) => (true, x ~/ int.parse(button.substring(1))),
    'b' =>
      (x) => x < 10
          ? (x == 0 ? (false, 0) : (true, 0))
          : (
              true,
              int.parse(x.toString().substring(0, x.toString().length - 1)),
            ),
    'o' => (x) => (true, int.parse(x.toRadixString(8))),
    _ when button.contains('->') => (x) {
      final result = int.parse(
        x.toString().replaceAll(button.split('->')[0], button.split('->')[1]),
      );
      return result == x ? (false, x) : (true, result);
    },
    _ when int.tryParse(button) != null => (x) => (
      true,
      int.parse('$x$button'),
    ),
    _ => throw ArgumentError('Unknown operation: $button'),
  };
  return (input) {
    final result = function(input);
    return result.$2 < 10000 ? result : (false, input);
  };
}
