// ignore_for_file: unused_import

import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:collection_ext/all.dart';
import 'package:year2026/common.dart';

void main() {
  final input = readInput(4);
  var sum = 0;
  for (final line in input) {
    var hasMatch = false;
    for (var i = 1; i < line.length; i++) {
      var sub = line.substring(0, i);
      var isCorrect = true;
      for (var j = i; j < line.length; j += sub.length) {
        final sub2 = line.substring(j, min(j + sub.length, line.length));
        if (!isMatch(sub, sub2)) {
          isCorrect = false;
          break;
        } else {
          sub = tighten(sub, sub2);
        }
      }
      if (isCorrect) {
        hasMatch = true;
        sum += sub.length;
        break;
      }
    }
    if (!hasMatch) {
      sum += line.length;
    }
  }
  print(sum);
}

bool isMatch(String sub, String sub2) {
  for (var i = 0; i < sub2.length; i++) {
    if (sub[i] != '?' && sub2[i] != '?' && sub2[i] != sub[i]) {
      return false;
    }
  }
  return true;
}

String tighten(String sub, String sub2) {
  final sb = StringBuffer();
  for (var i = 0; i < sub2.length; i++) {
    if (sub[i] == '?' && sub2[i] != '?') {
      sb.write(sub2[i]);
    } else {
      sb.write(sub[i]);
    }
  }
  return sb.toString() + sub.substring(sub2.length);
}
