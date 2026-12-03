// ignore_for_file: unused_import

import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:collection_ext/all.dart';
import 'package:year2026/common.dart';

void main() {
  final input = readInput(3).map((e) => e.split("")).toList();
  var current = (0, 0);
  var sum = 0;
  while (current.$2 < input.length) {
    final next = input[current.$2][current.$1];
    if (next == "#") {
      for (var i = 1; i < input.length; i++) {
        var isSquare = true;
        for (final direction in [(1, 0), (1, 1), (0, 1)]) {
          final x = current.$1 + direction.$1 * i;
          final y = current.$2 + direction.$2 * i;
          if ((x, y).isOutside(input) || input[y][x] != "#") {
            isSquare = false;
            break;
          }
        }
        if (isSquare) {
          sum++;
        }
      }
    }
    if (current.$1 == input[0].length - 1) {
      current = (0, current.$2 + 1);
    } else {
      current = (current.$1 + 1, current.$2);
    }
  }
  print(sum);
}
