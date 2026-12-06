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
  final grid = <List<int>>[];
  for (var i = 0; i < top.length; i++) {
    final row = bfs(map, top[i], bottom[i]);
    grid.add(row);
  }

  final correct = [(47, 30), (29, 59), (56, 35)];
  final diffs = [
    (correct[0].$1 - correct[1].$1, correct[0].$2 - correct[1].$2),
    (correct[0].$1 - correct[2].$1, correct[0].$2 - correct[2].$2),
    (correct[1].$1 - correct[2].$1, correct[1].$2 - correct[2].$2),
  ];
  final methods = [
    (List<List<int>> grid) => grid.flipHorizontally(),
    (List<List<int>> grid) => grid.flipVertically(),
    (List<List<int>> grid) => grid.rotate(),
  ];
  final allTested = <(int, int, int, int)>{};
  final queue = [grid];
  while (queue.isNotEmpty) {
    final nextGrid = queue.removeLast();
    for (final method in methods) {
      final newGrid = method(nextGrid);
      if (allTested.contains(cornersIn(newGrid))) {
        continue;
      }
      queue.add(newGrid);
      final currentDiffs = [
        (
          at(newGrid, 1).$1 - at(newGrid, 2).$1,
          at(newGrid, 1).$2 - at(newGrid, 2).$2,
        ),
        (
          at(newGrid, 1).$1 - at(newGrid, 3).$1,
          at(newGrid, 1).$2 - at(newGrid, 3).$2,
        ),
        (
          at(newGrid, 2).$1 - at(newGrid, 3).$1,
          at(newGrid, 2).$2 - at(newGrid, 3).$2,
        ),
      ];
      final isCorrect = currentDiffs.fold(
        true,
        (previousValue, element) => previousValue && diffs.contains(element),
      );
      allTested.add(cornersIn(nextGrid));
      if (isCorrect) {
        final translated =
            at(newGrid, 2026) +
            (
              correct[0].$1 - at(newGrid, 1).$1,
              correct[0].$2 - at(newGrid, 1).$2,
            );
        print('The light with id 2026 is at $translated');
        queue.clear();
        break;
      }
    }
  }
}

(int, int) at(List<List<int>> grid, int id) {
  for (var i = 0; i < grid.length; i++) {
    for (var j = 0; j < grid[i].length; j++) {
      if (grid[i][j] == id) {
        return (i, j);
      }
    }
  }
  throw Exception('Id not found');
}

bool isCorrect(List<List<int>> grid, int id, (int, int) coordinates) {
  final (x, y) = coordinates;
  return grid[x][y] == id;
}

(int, int, int, int) cornersIn(List<List<int>> grid) {
  final topLeft = grid[0][0];
  final topRight = grid[0][grid[0].length - 1];
  final bottomLeft = grid[grid.length - 1][0];
  final bottomRight = grid[grid.length - 1][grid[0].length - 1];
  return (topLeft, topRight, bottomLeft, bottomRight);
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
