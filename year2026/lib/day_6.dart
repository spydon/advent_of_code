// ignore_for_file: unused_import

import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:a_star_algorithm/a_star_algorithm.dart';
import 'package:collection/collection.dart';
import 'package:collection_ext/all.dart';
import 'package:dijkstra/dijkstra.dart';
import 'package:year2026/common.dart';

void main() {
  final input = readInput(6);
  final map = <int, Set<int>>{};
  for (final line in input) {
    final parts = line.split('-');
    final id = int.parse(parts[0]);
    final connections = parts[1].split(',').map(int.parse).toList();
    map.putIfAbsent(id, () => <int>{}).addAll(connections);
    for (final connectionId in connections) {
      map.putIfAbsent(connectionId, () => <int>{}).add(id);
    }
  }
  final corners = map
      .where((key, value) => value.length == 2)
      .map((e) => e.key)
      .toList();
  final sideIds = map
      .where((key, value) => value.length == 3)
      .map((e) => e.key)
      .toList();
  final diagonalPaths = [
    [corners.first, map[corners.first]!.first],
    [corners.first, map[corners.first]!.last],
  ];
  final sides = <List<int>>[];
  var side = <int>[];
  for (final diagonal in diagonalPaths) {
    var hasCorner = false;
    side = diagonal.toList();
    while (true) {
      final next = map[diagonal.last]!
          .where(
            (e) =>
                (sideIds.contains(e) || corners.contains(e)) &&
                !diagonal.contains(e),
          )
          .first;
      diagonal.add(next);
      side.add(next);
      if (corners.contains(next)) {
        sides.add(side);
        if (hasCorner) {
          break;
        }
        side = [next];
        hasCorner = true;
      }
    }
  }
  final top = sides.first;
  final bottom = sides.firstWhere(
    (e) => !e.contains(top.first) && !e.contains(top.last),
  );
  final middlePoints = (top[top.length ~/ 2], bottom[bottom.length ~/ 2]);
  final middleRow = bfs(map, middlePoints.$1, middlePoints.$2);

  print(middleRow[middleRow.length ~/ 2]);
}

List<int> bfs(Map<int, Set<int>> map, int start, int end) {
  final queue = Queue<int>();
  final visited = <int>{};
  final predecessors = <int, int>{};

  queue.add(start);
  visited.add(start);

  while (queue.isNotEmpty) {
    final current = queue.removeFirst();

    if (current == end) {
      break;
    }

    for (final neighbor in map[current]!) {
      if (!visited.contains(neighbor)) {
        visited.add(neighbor);
        predecessors[neighbor] = current;
        queue.add(neighbor);
      }
    }
  }

  final path = <int>[];
  var current = end;
  while (current != start) {
    path.add(current);
    current = predecessors[current]!;
  }
  path.add(start);
  return path.reversed.toList();
}
