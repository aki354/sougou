import 'package:flutter/material.dart';
import '../../shared/move.dart';
import '../../state/settings.dart';
import 'engine.dart';
import 'cpu.dart';
import 'widgets.dart';

class BackgammonController extends StatefulWidget {
  @override
  _BackgammonControllerState createState() => _BackgammonControllerState();
}

class _BackgammonControllerState extends State<BackgammonController> {
  late BackgammonEngine engine;
  late EasyBackgammonCPU easyCpu;
  late NormalBackgammonCPU normalCpu;
  late HardBackgammonCPU hardCpu;

  bool isCpuTurn = false;
  bool gameStarted = false;
  CpuLevel cpuLevel = CpuLevel.easy;
  int dice1 = 0;
  int dice2 = 0;

  @override
  void initState() {
    super.initState();
    engine = BackgammonEngine();
    easyCpu = EasyBackgammonCPU();
    normalCpu = NormalBackgammonCPU();
    hardCpu = HardBackgammonCPU();
  }

  void _startGame() {
    setState(() {
      engine.initialize();
      gameStarted = true;
      isCpuTurn = false;
      _rollDice();
    });
  }

  void _rollDice() {
    engine.rollDice();
    setState(() {
      dice1 = engine.getDiceResult1();
      dice2 = engine.getDiceResult2();
    });
  }

  void _handlePointTap(int pointIndex, int _) {
    if (!gameStarted || isCpuTurn || engine.isGameOver()) return;

    List<Move> validMoves = engine.getValidMoves();
    for (Move move in validMoves) {
      if (move.fromX == pointIndex) {
        setState(() {
          engine.makeMove(move);
          isCpuTurn = true;
          _processCpuMove();
        });
        return;
      }
    }
  }

  void _processCpuMove() {
    Future.delayed(Duration(milliseconds: 500), () {
      if (mounted && isCpuTurn) {
        _rollDice();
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
      appBar: AppBar(title: Text('バックギャモン')),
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
                      BackgammonInfoWidget(
                        currentPlayer: engine.getCurrentPlayer(),
                        bearPieces: engine.getBearPieces(),
                        goalPieces: engine.getGoalPieces(),
                      ),
                      SizedBox(height: 16),
                      if (dice1 > 0)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'サイコロ: $dice1',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            SizedBox(width: 16),
                            Text(
                              '$dice2',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      SizedBox(height: 16),
                      BackgammonBoardWidget(
                        board: engine.getBoard() as BackgammonBoard,
                        onTap: _handlePointTap,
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
