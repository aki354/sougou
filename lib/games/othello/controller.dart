import 'package:flutter/material.dart';
import '../../shared/move.dart';
import '../../state/settings.dart';
import 'engine.dart';
import 'cpu.dart';
import 'widgets.dart';

class OthelloController extends StatefulWidget {
  @override
  _OthelloControllerState createState() => _OthelloControllerState();
}

class _OthelloControllerState extends State<OthelloController> {
  late OthelloEngine engine;
  late EasyOthelloCPU easyCpu;
  late NormalOthelloCPU normalCpu;
  late HardOthelloCPU hardCpu;
  
  bool isCpuTurn = false;
  bool gameStarted = false;
  CpuLevel cpuLevel = CpuLevel.easy;

  @override
  void initState() {
    super.initState();
    engine = OthelloEngine();
    easyCpu = EasyOthelloCPU();
    normalCpu = NormalOthelloCPU();
    hardCpu = HardOthelloCPU();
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

    List<Move> validMoves = engine.getValidMoves();
    for (Move move in validMoves) {
      if (move.toX == x && move.toY == y) {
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
      appBar: AppBar(
        title: Text('オセロ'),
      ),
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
                      GameInfoWidget(
                        currentPlayer: engine.getCurrentPlayer(),
                      ),
                      SizedBox(height: 16),
                      OthelloBoardWidget(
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
