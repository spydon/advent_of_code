// ignore_for_file: unused_import

import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:collection_ext/all.dart';
import 'package:year2026/common.dart';

void main() {
  final input = readInput(2).first.split("");
  final sequence = "roygbv".split("");
  var sum = 0;
  var index = 0;
  for (final next in input) {
    final nextIndex = sequence.indexOf(next);
    final length = nextIndex - index;
    final steps = length > 0 ? length : length + sequence.length;
    sum += steps;
    index = nextIndex;
  }
  print(sum);
}
