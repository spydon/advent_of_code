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
    for (var i = 1; i < input.length; i++) {
      for (var rotation = 0; rotation < i; rotation++) {
        var isSquare = true;
        final directions = [
          (rotation, 0),
          (i, rotation),
          (i - rotation, i),
          (0, i - rotation),
        ];
        for (final direction in directions) {
          final x = current.$1 + direction.$1;
          final y = current.$2 + direction.$2;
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
