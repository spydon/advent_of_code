// ignore_for_file: unused_import

import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:collection_ext/all.dart';
import 'package:year2026/common.dart';

void main() {
  final input = readInput(7).map(toInstruction).map((e) => MapEntry(e.name, e));
  final instructions = Map.fromEntries(input);
  final queue = [instructions['SHOVEL']!];
  while (queue.isNotEmpty) {
    final instruction = queue.removeLast();
    if (instruction is Between) {
      if (instructions[instruction.a] is Coordinates &&
          instructions[instruction.b] is Coordinates) {
        final a = (instructions[instruction.a]! as Coordinates);
        final b = (instructions[instruction.b]! as Coordinates);
        instructions[instruction.name] = Coordinates(
          instruction.name,
          (a.x + b.x) ~/ 2,
          (a.y + b.y) ~/ 2,
        );
      } else {
        queue.add(instruction);
        if (instructions[instruction.a] is! Coordinates) {
          queue.add(instructions[instruction.a]!);
        }
        if (instructions[instruction.b] is! Coordinates) {
          queue.add(instructions[instruction.b]!);
        }
      }
    } else if (instruction is Offset) {
      if (instructions[instruction.other] is Coordinates) {
        final other = (instructions[instruction.other]! as Coordinates);
        instructions[instruction.name] = Coordinates(
          instruction.name,
          other.x + instruction.dx,
          other.y + instruction.dy,
        );
      } else {
        queue.add(instruction);
        queue.add(instructions[instruction.other]!);
      }
    }
  }
  final shovel = instructions['SHOVEL'] as Coordinates;
  print('SHOVEL is at ${shovel.x},${shovel.y}');
}

Instruction toInstruction(String line) {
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

sealed class Instruction {
  const Instruction(this.name);
  final String name;
}

class Coordinates(super.name, final int x, final int y) extends Instruction;

class Between(super.name, final String a, final String b) extends Instruction;
class Offset(super.name, final String other, final int dx, final int dy)
    extends Instruction;
