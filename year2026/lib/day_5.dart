// ignore_for_file: unused_import

import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:collection_ext/all.dart';
import 'package:year2026/common.dart';

void main() {
  final input = readInput(5)[0].split(' ').map(toFunction).toList();
  final results = <int>[];
  for (var x in input) {
    results.add(x(0));
    for (var y in input) {
      results.add(y(x(0)));
      for (var z in input) {
        results.add(z(y(x(0))));
      }
    }
  }
  final sum = results.toSet().sum;
  print(sum);
}

int Function(int) toFunction(String s) {
  final button = s.replaceAll('[', '').replaceAll(']', '');
  final first = button[0];
  switch (first) {
    case '*':
      return (x) => x * int.parse(button.substring(1));
    case '/':
      return (x) => (x / int.parse(button.substring(1))).toInt();
    case 'b':
      return (x) => x < 10
          ? 0
          : int.parse(x.toString().substring(0, x.toString().length - 1));
    case 'o':
      return (x) => int.parse(x.toRadixString(8));
    case _ when button.contains('->'):
      final parts = button.split('->');
      final from = parts[0];
      final to = parts[1];
      return (x) => int.parse(x.toString().replaceAll(from, to));
    case _ when int.tryParse(button) != null:
      return (x) => int.parse('$x$button');
    default:
      throw ArgumentError('Unknown operation: $button');
  }
}
