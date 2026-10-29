import 'package:flutter/material.dart';

void main() {
  runApp(const LaserPuzzleApp());
}

class LaserPuzzleApp extends StatelessWidget {
  const LaserPuzzleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Neon Laser Mirror Puzzle',
      theme: ThemeData.dark(useMaterial3: true),
      home: const LaserPuzzleScreen(),
    );
  }
}

enum _CellType { empty, wall, mirrorSlash, mirrorBackslash }

enum _Dir { up, right, down, left }

class _LevelBlueprint {
  final int rows;
  final int cols;
  final (int, int) emitter;
  final _Dir startDir;
  final (int, int) target;
  final List<(int, int)> walls;
  final List<(int, int, _CellType)> mirrors;

  const _LevelBlueprint({
    required this.rows,
    required this.cols,
    required this.emitter,
    required this.startDir,
    required this.target,
    required this.walls,
    required this.mirrors,
  });
}

class LaserPuzzleScreen extends StatefulWidget {
  const LaserPuzzleScreen({super.key});

  @override
  State<LaserPuzzleScreen> createState() => _LaserPuzzleScreenState();
}

class _LaserPuzzleScreenState extends State<LaserPuzzleScreen> {
  static const List<_LevelBlueprint> _levels = [
    _LevelBlueprint(
      rows: 7,
      cols: 6,
      emitter: (5, 0),
      startDir: _Dir.right,
      target: (1, 5),
      walls: [(3, 2), (3, 3), (4, 4)],
      mirrors: [
        (5, 3, _CellType.mirrorBackslash),
        (1, 3, _CellType.mirrorSlash),
      ],
    ),
    _LevelBlueprint(
      rows: 7,
      cols: 6,
      emitter: (0, 1),
      startDir: _Dir.down,
      target: (6, 4),
      walls: [(2, 1), (3, 3), (4, 2)],
      mirrors: [
        (1, 1, _CellType.mirrorSlash),
        (1, 4, _CellType.mirrorBackslash),
        (4, 4, _CellType.mirrorSlash),
        (4, 1, _CellType.mirrorBackslash),
        (6, 1, _CellType.mirrorSlash),
      ],
    ),
    _LevelBlueprint(
      rows: 7,
      cols: 6,
      emitter: (3, 0),
      startDir: _Dir.right,
      target: (3, 5),
      walls: [(3, 2), (3, 3), (1, 4), (5, 1)],
      mirrors: [
        (3, 1, _CellType.mirrorBackslash),
        (0, 1, _CellType.mirrorSlash),
        (0, 4, _CellType.mirrorBackslash),
        (2, 4, _CellType.mirrorSlash),
        (2, 5, _CellType.mirrorBackslash),
      ],
    ),
    _LevelBlueprint(
      rows: 7,
      cols: 6,
      emitter: (6, 0),
      startDir: _Dir.up,
      target: (0, 5),
      walls: [(2, 0), (4, 2), (2, 4), (5, 3)],
      mirrors: [
        (3, 0, _CellType.mirrorBackslash),
        (3, 3, _CellType.mirrorSlash),
        (1, 3, _CellType.mirrorBackslash),
        (1, 5, _CellType.mirrorSlash),
      ],
    ),
  ];

  int _levelIndex = 0;
  int _moves = 0;
  late List<List<_CellType>> _grid;
  List<(int, int)> _beamNodes = [];
  bool _targetHit = false;

  _LevelBlueprint get _bp => _levels[_levelIndex % _levels.length];

  @override
  void initState() {
    super.initState();
    _loadLevel();
  }

  void _loadLevel() {
    final bp = _bp;
    _grid = List.generate(
      bp.rows,
      (_) => List.filled(bp.cols, _CellType.empty),
    );
    for (final w in bp.walls) {
      _grid[w.$1][w.$2] = _CellType.wall;
    }
    for (final m in bp.mirrors) {
      _grid[m.$1][m.$2] = m.$3;
    }
    _moves = 0;
    _traceLaser();
  }

  void _rotateMirror(int r, int c) {
    if (_targetHit) return;
    final current = _grid[r][c];
    if (current != _CellType.mirrorSlash &&
        current != _CellType.mirrorBackslash) {
      return;
    }
    setState(() {
      _grid[r][c] = current == _CellType.mirrorSlash
          ? _CellType.mirrorBackslash
          : _CellType.mirrorSlash;
      _moves++;
      _traceLaser();
    });
  }

  void _traceLaser() {
    final bp = _bp;
    final nodes = <(int, int)>[bp.emitter];
    int r = bp.emitter.$1;
    int c = bp.emitter.$2;
    _Dir dir = bp.startDir;
    bool hit = false;

    for (int step = 0; step < 60; step++) {
      if (dir == _Dir.up) r--;
      if (dir == _Dir.down) r++;
      if (dir == _Dir.left) c--;
      if (dir == _Dir.right) c++;

      if (r < 0 || r >= bp.rows || c < 0 || c >= bp.cols) break;
      nodes.add((r, c));

      if ((r, c) == bp.target) {
        hit = true;
        break;
      }

      final cell = _grid[r][c];
      if (cell == _CellType.wall) {
        break;
      } else if (cell == _CellType.mirrorSlash) {
        // '/' mirror
        dir = switch (dir) {
          _Dir.right => _Dir.up,
          _Dir.left => _Dir.down,
          _Dir.up => _Dir.right,
          _Dir.down => _Dir.left,
        };
      } else if (cell == _CellType.mirrorBackslash) {
        // '\' mirror
        dir = switch (dir) {
          _Dir.right => _Dir.down,
          _Dir.left => _Dir.up,
          _Dir.up => _Dir.left,
          _Dir.down => _Dir.right,
        };
      }
    }

    _beamNodes = nodes;
    _targetHit = hit;
  }

  @override
  Widget build(BuildContext context) {
    final bp = _bp;

    return Scaffold(
      backgroundColor: const Color(0xFF060911),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Neon Laser Optics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => setState(_loadLevel),
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset Mirrors',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _chip('CHAMBER', '${_levelIndex + 1}', Colors.cyanAccent),
                _chip('ROTATIONS', '$_moves', Colors.amberAccent),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    onTapDown: (details) {
                      final cellW = constraints.maxWidth / bp.cols;
                      final cellH = constraints.maxHeight / bp.rows;
                      final c = (details.localPosition.dx / cellW)
                          .floor()
                          .clamp(0, bp.cols - 1);
                      final r = (details.localPosition.dy / cellH)
                          .floor()
                          .clamp(0, bp.rows - 1);
                      _rotateMirror(r, c);
                    },
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A0F1D),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: _targetHit
                              ? Colors.greenAccent.withValues(alpha: 0.6)
                              : Colors.cyanAccent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          children: [
                            CustomPaint(
                              painter: _OpticsGridPainter(
                                rows: bp.rows,
                                cols: bp.cols,
                                grid: _grid,
                                emitter: bp.emitter,
                                target: bp.target,
                                beamNodes: _beamNodes,
                                targetHit: _targetHit,
                              ),
                              size: Size.infinite,
                            ),
                            if (_targetHit)
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.all(22),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF0E1528,
                                    ).withValues(alpha: 0.94),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.greenAccent,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        'RECEIVER CHARGED!',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.greenAccent,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Solved in $_moves mirror rotations',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.white70,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      FilledButton.icon(
                                        onPressed: () {
                                          setState(() {
                                            _levelIndex++;
                                            _loadLevel();
                                          });
                                        },
                                        icon: const Icon(Icons.arrow_forward),
                                        label: const Text('Next Chamber'),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.greenAccent,
                                          foregroundColor: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap cyan mirrors to rotate 90° and guide the laser to the green crystal',
              style: TextStyle(fontSize: 11, color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF101728),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 12, color: Colors.white60),
          ),
          Text(
            val,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _OpticsGridPainter extends CustomPainter {
  final int rows;
  final int cols;
  final List<List<_CellType>> grid;
  final (int, int) emitter;
  final (int, int) target;
  final List<(int, int)> beamNodes;
  final bool targetHit;

  _OpticsGridPainter({
    required this.rows,
    required this.cols,
    required this.grid,
    required this.emitter,
    required this.target,
    required this.beamNodes,
    required this.targetHit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / cols;
    final cellH = size.height / rows;

    Offset centerOf(int r, int c) =>
        Offset((c + 0.5) * cellW, (r + 0.5) * cellH);

    // Subtle grid lines
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1.0;
    for (int r = 1; r < rows; r++) {
      canvas.drawLine(
        Offset(0, r * cellH),
        Offset(size.width, r * cellH),
        gridPaint,
      );
    }
    for (int c = 1; c < cols; c++) {
      canvas.drawLine(
        Offset(c * cellW, 0),
        Offset(c * cellW, size.height),
        gridPaint,
      );
    }

    // Walls and Mirrors
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final cell = grid[r][c];
        final rect = Rect.fromLTWH(
          c * cellW + 5,
          r * cellH + 5,
          cellW - 10,
          cellH - 10,
        );

        if (cell == _CellType.wall) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(8)),
            Paint()..color = const Color(0xFF1E2638),
          );
        } else if (cell == _CellType.mirrorSlash ||
            cell == _CellType.mirrorBackslash) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(10)),
            Paint()..color = Colors.cyanAccent.withValues(alpha: 0.08),
          );
          final mirrorPaint = Paint()
            ..color = Colors.cyanAccent
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round;

          if (cell == _CellType.mirrorSlash) {
            canvas.drawLine(
              Offset(rect.left + 8, rect.bottom - 8),
              Offset(rect.right - 8, rect.top + 8),
              mirrorPaint,
            );
          } else {
            canvas.drawLine(
              Offset(rect.left + 8, rect.top + 8),
              Offset(rect.right - 8, rect.bottom - 8),
              mirrorPaint,
            );
          }
        }
      }
    }

    // Laser Beam Path
    if (beamNodes.length > 1) {
      final beamPath = Path();
      final firstPt = centerOf(beamNodes.first.$1, beamNodes.first.$2);
      beamPath.moveTo(firstPt.dx, firstPt.dy);
      for (int i = 1; i < beamNodes.length; i++) {
        final pt = centerOf(beamNodes[i].$1, beamNodes[i].$2);
        beamPath.lineTo(pt.dx, pt.dy);
      }

      canvas.drawPath(
        beamPath,
        Paint()
          ..color = Colors.pinkAccent.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8.0
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        beamPath,
        Paint()
          ..color = Colors.pinkAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Emitter Node
    final eCenter = centerOf(emitter.$1, emitter.$2);
    canvas.drawCircle(eCenter, 14, Paint()..color = Colors.pinkAccent);
    canvas.drawCircle(eCenter, 6, Paint()..color = Colors.white);

    // Receiver Crystal
    final tCenter = centerOf(target.$1, target.$2);
    canvas.drawCircle(
      tCenter,
      18,
      Paint()
        ..color = Colors.greenAccent.withValues(alpha: targetHit ? 0.38 : 0.16),
    );
    canvas.drawCircle(
      tCenter,
      12,
      Paint()
        ..color = Colors.greenAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    if (targetHit) {
      canvas.drawCircle(tCenter, 7, Paint()..color = Colors.greenAccent);
    }
  }

  @override
  bool shouldRepaint(covariant _OpticsGridPainter oldDelegate) => true;
}
