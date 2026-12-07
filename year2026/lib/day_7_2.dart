// ignore_for_file: unused_import

import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:advance_math/advance_math.dart';
import 'package:collection/collection.dart';
import 'package:collection_ext/all.dart';
import 'package:year2026/common.dart';

void main() {
  final all = readInput(7).map(Instruction.fromString);
  final input = all.map(
    (e) => MapEntry(e.name, all.where((a) => a.name == e.name).toSet()),
  );
  final instructions = Map.fromEntries(input);

  final tmpInstructions = Map<String, Set<Instruction>>.from(instructions);
  for (final entry in tmpInstructions.entries) {
    final instructionSet = entry.value;
    for (final instruction in instructionSet) {
      for (final other in instruction.others()) {
        instructions.add(other.name, other);
      }
    }
  }

  final goal = 'X';
  final connectedNames = {'GDKSGJ', 'X', 'D'};
  var lastLength = 1;
  do {
    lastLength = connectedNames.length;
    for (final instruction in instructions.values.expand((e) => e)) {
      final names = instruction.children().toSet();
      if (names.intersection(connectedNames).isNotEmpty) {
        connectedNames.addAll(names);
      }
    }
  } while (connectedNames.length != lastLength);

  final rows = <List<int>>[];
  final xColumn = <int>[];
  final yColumn = <int>[];
  final allInstructions = instructions.values
      .expand((e) => e)
      .where((e) => connectedNames.contains(e.name))
      .toList();
  for (final instruction in allInstructions.whereType<Coordinates>()) {
    final row = List<int>.filled(connectedNames.length, 0);
    final index = connectedNames.toList().indexOf(instruction.name);
    row[index] = 1;
    rows.add(row);
    xColumn.add(instruction.x);
    yColumn.add(instruction.y);
  }

  for (final instruction in allInstructions.whereType<Offset>()) {
    final row = List<int>.filled(connectedNames.length, 0);
    final index = connectedNames.toList().indexOf(instruction.name);
    final otherIndex = connectedNames.toList().indexOf(instruction.other);
    row[index] = 1;
    row[otherIndex] = -1;
    rows.add(row);
    xColumn.add(instruction.dx);
    yColumn.add(instruction.dy);
  }

  for (final instruction in allInstructions.whereType<Between>()) {
    final row = List<int>.filled(connectedNames.length, 0);
    final index = connectedNames.toList().indexOf(instruction.name);
    final aIndex = connectedNames.toList().indexOf(instruction.a);
    final bIndex = connectedNames.toList().indexOf(instruction.b);
    row[index] = 2;
    row[aIndex] -= 1;
    row[bIndex] -= 1;
    rows.add(row);
    xColumn.add(0);
    yColumn.add(0);
  }

  final solutionIndex = connectedNames.toList().indexOf(goal);
  final x = solveOne(rows, xColumn, solutionIndex);
  final y = solveOne(rows, yColumn, solutionIndex);
  print('Coordinates of $goal: ($x, $y)');
}

num? solveOne(List<List<num>> a, List<num> b, int i) {
  final n = a.first.length;
  final r = Matrix([
    for (var k = 0; k < a.length; k++) [...a[k], b[k]],
  ]).reducedRowEchelonForm();

  for (var row = 0; row < r.rowCount; row++) {
    final coeffs = [for (var c = 0; c < n; c++) (r[row][c] as Complex).real];
    final rhs = (r[row][n] as Complex).real;
    if (coeffs.every((v) => v.abs() < 1e-10)) {
      if (rhs.abs() > 1e-10) throw StateError('No solution');
      continue;
    }
    final nz = [
      for (var c = 0; c < n; c++)
        if (coeffs[c].abs() > 1e-10) c,
    ];
    if (nz.length == 1 && nz.single == i) return rhs / coeffs[i];
  }
  return null;
}

sealed class Instruction {
  const Instruction(this.name);
  final String name;
  List<Instruction> others();
  List<String> children();

  static Instruction fromString(String line) {
    if (line.contains('is at')) {
      final parts = line.split(' is at ');
      final coordinates = parts[1].split(',').map((e) => int.parse(e)).toList();
      return Coordinates(parts[0], coordinates[0], coordinates[1]);
    } else if (line.contains('is between')) {
      final parts = line.split(' is between ');
      final others = parts[1].split(' and ').toList();
      return Between(parts[0], others[0], others[1]);
    } else {
      final parts = line.split(' ');
      final offsets = parts[2].split(',').map((e) => int.parse(e)).toList();
      return Offset(parts[0], parts[4], offsets[0], offsets[1]);
    }
  }
}

class Coordinates(super.name, final int x, final int y) extends Instruction {
  @override
  String toString() => 'Coordinates($name, $x, $y)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Coordinates &&
        other.name == name &&
        other.x == x &&
        other.y == y;
  }

  @override
  int get hashCode => name.hashCode ^ x.hashCode ^ y.hashCode;

  @override
  List<Coordinates> others() => [];

  @override
  List<String> children() => [name];
}

class Between(super.name, final String a, final String b) extends Instruction {
  @override
  String toString() => 'Between($name, $a, $b)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Between &&
        other.name == name &&
        other.a == a &&
        other.b == b;
  }

  @override
  int get hashCode => name.hashCode ^ a.hashCode ^ b.hashCode;

  @override
  List<Edge> others() => [Edge(a, b, name), Edge(b, a, name)];

  @override
  List<String> children() => [name, a, b];
}

class Edge(super.name, final String start, final String middle)
    extends Instruction {
  @override
  String toString() => 'Edge($name, $start, $middle)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Edge &&
        other.name == name &&
        other.start == start &&
        other.middle == middle;
  }

  @override
  int get hashCode => name.hashCode ^ start.hashCode ^ middle.hashCode;

  @override
  List<Edge> others() => [];

  @override
  List<String> children() => [name, start, middle];
}

class Offset(super.name, final String other, final int dx, final int dy)
    extends Instruction {
  @override
  String toString() => 'Offset($name, $other, $dx, $dy)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Offset &&
        other.name == name &&
        other.other == this.other &&
        other.dx == dx &&
        other.dy == dy;
  }

  @override
  int get hashCode =>
      name.hashCode ^ other.hashCode ^ dx.hashCode ^ dy.hashCode;

  @override
  List<Offset> others() => [Offset(other, name, -dx, -dy)];

  @override
  List<String> children() => [name, other];
}

extension MultimapSyntax<K, V> on Map<K, Set<V>> {
  void add(K key, V value) => (this[key] ??= {}).add(value);
  void addSet(K key, Set<V> value) => (this[key] ??= {}).addAll(value);
  void setSolved(K key, V value) => this[key] = {value};
}
