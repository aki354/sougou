import 'package:flutter/material.dart';
import '../../shared/move.dart';
import '../../state/settings.dart';
import 'engine.dart';
import 'cpu.dart';
import 'widgets.dart';

class ShogiController extends StatefulWidget {
  @override
  _ShogiControllerState createState() => _ShogiControllerState();
}

class _ShogiControllerState extends State<ShogiController> {
  late ShogiEngine engine;
  late EasyShogiCPU easyCpu;
  late NormalShogiCPU normalCpu;
  late HardShogiCPU hardCpu;

  bool isCpuTurn = false;
  bool gameStarted = false;
  CpuLevel cpuLevel = CpuLevel.easy;
  int? selectedX;
  int? selectedY;

  @override
  void initState() {
    super.initState();
    engine = ShogiEngine();
    easyCpu = EasyShogiCPU();
    normalCpu = NormalShogiCPU();
    hardCpu = HardShogiCPU();
  }

  void _startGame() {
    setState(() {
      engine.initialize();
      gameStarted = true;
      isCpuTurn = false;
    });
  }

  void _handleCellTap(int x, int y) {
    if (!gameStarted || isCpuTurn || engine.isGameOver()) return;

    if (selectedX == null) {
      final piece = engine.getBoard().cells[x][y];
      if (piece != null && (piece as ShogiPiece).color == engine.getCurrentPlayer()) {
        setState(() {
          selectedX = x;
          selectedY = y;
        });
      }
    } else {
      List<Move> validMoves = engine.getValidMoves();
      for (Move move in validMoves) {
        if (move.fromX == selectedX &&
            move.fromY == selectedY &&
            move.toX == x &&
            move.toY == y) {
          setState(() {
            engine.makeMove(move);
            selectedX = null;
            selectedY = null;
            isCpuTurn = true;
            _processCpuMove();
          });
          return;
        }
      }
      setState(() {
        selectedX = null;
        selectedY = null;
      });
    }
  }

  void _processCpuMove() {
    Future.delayed(Duration(milliseconds: 500), () {
      if (mounted && isCpuTurn && !engine.isGameOver()) {
        List<Move> cpuMoves = engine.getValidMoves();

        Move selectedMove;
        switch (cpuLevel) {
          case CpuLevel.easy:
            selectedMove = easyCpu.selectMove(engine.getBoard(), cpuMoves, cpuLevel);
            break;
          case CpuLevel.normal:
            selectedMove = normalCpu.selectMove(engine.getBoard(), cpuMoves, cpuLevel);
            break;
          case CpuLevel.hard:
            selectedMove = hardCpu.selectMove(engine.getBoard(), cpuMoves, cpuLevel);
            break;
        }

        setState(() {
          if (cpuMoves.isNotEmpty && selectedMove.toX >= 0) {
            engine.makeMove(selectedMove);
          }
          isCpuTurn = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('将棋')),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!gameStarted)
                  Column(
                    children: [
                      Text(
                        'ゲーム難易度を選択してください',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          cpuLevel = CpuLevel.easy;
                          _startGame();
                        },
                        child: Text('Easy'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          cpuLevel = CpuLevel.normal;
                          _startGame();
                        },
                        child: Text('Normal'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          cpuLevel = CpuLevel.hard;
                          _startGame();
                        },
                        child: Text('Hard'),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      ShogiInfoWidget(
                        currentPlayer: engine.getCurrentPlayer(),
                        capturedPieces: {},
                      ),
                      SizedBox(height: 16),
                      ShogiBoardWidget(
                        board: engine.getBoard(),
                        onTap: _handleCellTap,
                      ),
                      SizedBox(height: 16),
                      if (engine.isGameOver())
                        Column(
                          children: [
                            Text(
                              'ゲーム終了',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  gameStarted = false;
                                });
                              },
                              child: Text('戻る'),
                            ),
                          ],
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
