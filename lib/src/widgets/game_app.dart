import 'package:brick_breaker/src/config.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';

import '../brick_breaker.dart';
import 'overlay_screen.dart';
import 'score_card.dart';

class GameApp extends StatefulWidget {
  const GameApp({super.key});

  @override
  State<GameApp> createState() => _GameAppState();
}

class _GameAppState extends State<GameApp> {
  late final BrickBreaker game;

  @override
  void initState() {
    super.initState();
    game = BrickBreaker();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        textTheme: GoogleFonts.pressStart2pTextTheme().apply(
          bodyColor: const Color(0xff184e77),
          displayColor: const Color(0xff184e77),
        ),
      ),
      home: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xffa9d6e5), Color(0xfff2e8cf)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Column(
                  children: [
                    ScoreCard(score: game.score),
                    Expanded(
                      child: FittedBox(
                        child: SizedBox(
                          width: gameWidth,
                          height: gameHeight,
                          child: GameWidget(
                            game: game,
                            overlayBuilderMap: {
                              for (var state in PlayState.values)
                                state.name: (context, game) => OverlayScreen(
                                  title: switch (state) {
                                    .welcome => 'TAP TO PLAY',
                                    .playing => throw ArgumentError.value(
                                      state,
                                    ),
                                    .gameOver => 'G A M E   O V E R',
                                    .won => 'Y O U   W O N ! ! !',
                                  },
                                  subtitle: switch (state) {
                                    .welcome => 'Use arrow keys or swipe',
                                    .playing => throw ArgumentError.value(
                                      state,
                                    ),
                                    .gameOver => 'Tap to Play Again',
                                    .won => 'Tap to Play Again',
                                  },
                                ),
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
