import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const MaritimeMusicQuizApp());
}

class MaritimeMusicQuizApp extends StatelessWidget {
  const MaritimeMusicQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Santiano Musik Quiz',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF003B73),
          brightness: Brightness.light,
        ),
      ),
      home: const QuizPage(),
    );
  }
}

class QuizSong {
  final String audio;
  final String title;
  final List<String> answers;

  const QuizSong({
    required this.audio,
    required this.title,
    required this.answers,
  });
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final AudioPlayer player = AudioPlayer();

  int index = 0;
  int score = 0;
  bool isPlaying = false;
  bool answered = false;

  late List<QuizSong> questions;

  final List<QuizSong> allSongs = const [
    QuizSong(
      audio: 'audio/song01.mp3',
      title: 'Lieder der Freiheit',
      answers: [
        'Lieder der Freiheit',
        'Rolling The Woodpile',
        'Under Jolly Roger',
        'Rungholt',
      ],
    ),
    QuizSong(
      audio: 'audio/song02.mp3',
      title: 'Rolling The Woodpile',
      answers: [
        'Rolling The Woodpile',
        'Lieder der Freiheit',
        'Fresenhof',
        'Richtung Freiheit',
      ],
    ),
    QuizSong(
      audio: 'audio/song04.mp3',
      title: 'Johnny Boy',
      answers: [
        'Johnny Boy',
        'Rungholt',
        'Sturmgeboren',
        'Kinder des Kolumbus',
      ],
    ),
    QuizSong(
      audio: 'audio/song05.mp3',
      title: 'Seine Heimat war die See',
      answers: [
        'Seine Heimat war die See',
        'Der Alte und das Meer',
        'Fresenhof',
        'Under Jolly Roger',
      ],
    ),
    QuizSong(
      audio: 'audio/song06.mp3',
      title: 'Fresenhof',
      answers: [
        'Fresenhof',
        'Joho und ne Buddel voll Rum',
        'Lieder der Freiheit',
        'Richtung Freiheit',
      ],
    ),
    QuizSong(
      audio: 'audio/song07.mp3',
      title: 'Joho und ne Buddel voll Rum',
      answers: [
        'Joho und ne Buddel voll Rum',
        'Johnny Boy',
        'Rungholt',
        'Sturmgeboren',
      ],
    ),
    QuizSong(
      audio: 'audio/song08.mp3',
      title: 'Under Jolly Roger',
      answers: [
        'Under Jolly Roger',
        'Rolling The Woodpile',
        'Kinder des Kolumbus',
        'Fresenhof',
      ],
    ),
    QuizSong(
      audio: 'audio/song09.mp3',
      title: 'Der Alte und das Meer',
      answers: [
        'Der Alte und das Meer',
        'Seine Heimat war die See',
        'Rungholt',
        'Lieder der Freiheit',
      ],
    ),
    QuizSong(
      audio: 'audio/song10.mp3',
      title: 'Sturmgeboren',
      answers: [
        'Sturmgeboren',
        'Richtung Freiheit',
        'Johnny Boy',
        'Under Jolly Roger',
      ],
    ),
    QuizSong(
      audio: 'audio/song11.mp3',
      title: 'Richtung Freiheit',
      answers: [
        'Richtung Freiheit',
        'Sturmgeboren',
        'Der Alte und das Meer',
        'Joho und ne Buddel voll Rum',
      ],
    ),
    QuizSong(
      audio: 'audio/song12.mp3',
      title: 'Rungholt',
      answers: [
        'Rungholt',
        'Rolling The Woodpile',
        'Fresenhof',
        'Seine Heimat war die See',
      ],
    ),
    QuizSong(
      audio: 'audio/song13.mp3',
      title: 'Kinder des Kolumbus',
      answers: [
        'Kinder des Kolumbus',
        'Under Jolly Roger',
        'Lieder der Freiheit',
        'Der Alte und das Meer',
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    questions = List<QuizSong>.from(allSongs)..shuffle(Random());
  }

  Future<void> playAudio() async {
    if (index >= questions.length) return;

    try {
      await player.stop();
      setState(() => isPlaying = true);

      await player.play(AssetSource(questions[index].audio));

      Future.delayed(const Duration(seconds: 30), () async {
        if (!mounted) return;
        if (isPlaying) {
          await player.stop();
          setState(() => isPlaying = false);
        }
      });
    } catch (e) {
      debugPrint('Audio Fehler: $e');
      if (mounted) setState(() => isPlaying = false);
    }
  }

  Future<void> stopAudio() async {
    await player.stop();
    if (mounted) setState(() => isPlaying = false);
  }

  Future<void> answerQuestion(String answer) async {
    if (answered) return;

    await stopAudio();
    final current = questions[index];
    final correct = answer == current.title;

    setState(() {
      answered = true;
      if (correct) score++;
    });

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(correct ? 'Richtig ⚓' : 'Falsch ❌'),
        content: Text(correct ? 'Sehr gut!' : 'Richtig war:\n${current.title}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Weiter'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    setState(() {
      index++;
      answered = false;
    });
  }

  Future<void> restartQuiz() async {
    await stopAudio();
    setState(() {
      index = 0;
      score = 0;
      answered = false;
      questions = List<QuizSong>.from(allSongs)..shuffle(Random());
    });
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (index >= questions.length) {
      return Scaffold(
        backgroundColor: const Color(0xFFE9F7FF),
        appBar: _buildAppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.sailing, size: 90, color: Color(0xFF003B73)),
              const SizedBox(height: 20),
              const Text(
                'Quiz beendet!',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Text(
                '$score von ${questions.length} Punkten',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: restartQuiz,
                icon: const Icon(Icons.refresh),
                label: const Text('Quiz neu starten'),
              ),
            ],
          ),
        ),
      );
    }

    final current = questions[index];
    final answers = List<String>.from(current.answers)..shuffle(Random());

    return Scaffold(
      backgroundColor: const Color(0xFFE9F7FF),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Image.asset(
                'assets/images/santiano_banner.png',
                height: 95,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 18),
              ShipQuizCard(
                questionText: 'Frage ${index + 1} von ${questions.length}',
                scoreText: 'Punkte: $score',
                isPlaying: isPlaying,
                onPlay: playAudio,
              ),
              const SizedBox(height: 26),
              ...answers.map(
                    (answer) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: WaveAnswerButton(
                    text: answer,
                    onPressed: () => answerQuestion(answer),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Image.asset(
                'assets/images/santiano_banner.png',
                height: 85,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      centerTitle: true,
      backgroundColor: const Color(0xFF003B73),
      title: Image.asset(
        'assets/images/santiano_banner.png',
        height: 45,
        fit: BoxFit.contain,
      ),
    );
  }
}

class ShipQuizCard extends StatelessWidget {
  final String questionText;
  final String scoreText;
  final bool isPlaying;
  final VoidCallback onPlay;

  const ShipQuizCard({
    super.key,
    required this.questionText,
    required this.scoreText,
    required this.isPlaying,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAEC),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF003B73), width: 2),
        boxShadow: const [
          BoxShadow(
            blurRadius: 18,
            offset: Offset(0, 10),
            color: Color(0x33000000),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 115,
            child: CustomPaint(
              painter: ShipPainter(),
              child: const SizedBox.expand(),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF003B73),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              questionText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            scoreText,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onPlay,
            icon: Icon(isPlaying ? Icons.replay : Icons.play_arrow),
            label: Text(isPlaying ? 'Nochmal abspielen' : 'Song abspielen'),
          ),
        ],
      ),
    );
  }
}

class WaveAnswerButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const WaveAnswerButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 72,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onPressed,
          child: CustomPaint(
            painter: WaveButtonPainter(),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(blurRadius: 3, color: Colors.black45, offset: Offset(1, 1)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WaveButtonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final body = Paint()..color = const Color(0xFF0077B6);
    final dark = Paint()..color = const Color(0xFF005B96);
    final foam = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(28, size.height * 0.55)
      ..cubicTo(size.width * 0.20, -8, size.width * 0.34, 20, size.width * 0.48, 13)
      ..cubicTo(size.width * 0.62, 5, size.width * 0.76, -2, size.width - 28, size.height * 0.34)
      ..quadraticBezierTo(size.width + 5, size.height * 0.50, size.width - 28, size.height * 0.72)
      ..cubicTo(size.width * 0.72, size.height + 4, size.width * 0.32, size.height + 2, 28, size.height * 0.78)
      ..quadraticBezierTo(-6, size.height * 0.65, 28, size.height * 0.55)
      ..close();

    canvas.drawShadow(path, Colors.black38, 4, true);
    canvas.drawPath(path, body);

    final highlight = Path()
      ..moveTo(30, size.height * 0.48)
      ..cubicTo(size.width * 0.22, size.height * 0.18, size.width * 0.42, size.height * 0.28, size.width * 0.58, size.height * 0.18)
      ..cubicTo(size.width * 0.76, size.height * 0.07, size.width * 0.88, size.height * 0.20, size.width - 30, size.height * 0.38);
    canvas.drawPath(highlight, Paint()..color = const Color(0x5538BDF8)..style = PaintingStyle.stroke..strokeWidth = 10..strokeCap = StrokeCap.round);

    final lower = Path()
      ..moveTo(26, size.height * 0.70)
      ..cubicTo(size.width * 0.30, size.height * 0.90, size.width * 0.66, size.height * 0.80, size.width - 24, size.height * 0.66);
    canvas.drawPath(lower, dark..style = PaintingStyle.stroke..strokeWidth = 8..strokeCap = StrokeCap.round);

    final foamPath = Path()
      ..moveTo(24, size.height * 0.47)
      ..cubicTo(size.width * 0.14, size.height * 0.18, size.width * 0.22, size.height * 0.24, size.width * 0.28, size.height * 0.27)
      ..moveTo(size.width - 70, size.height * 0.27)
      ..cubicTo(size.width - 42, size.height * 0.02, size.width - 20, size.height * 0.18, size.width - 22, size.height * 0.42);
    canvas.drawPath(foamPath, foam);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ShipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blue = Paint()
      ..color = const Color(0xFF003B73)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sea = Paint()
      ..color = const Color(0xFF0077B6)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final mastTop = size.height * 0.05;
    final mastBottom = size.height * 0.82;

    canvas.drawLine(Offset(cx, mastTop), Offset(cx, mastBottom), blue);
    canvas.drawLine(Offset(cx - 55, size.height * 0.38), Offset(cx + 55, size.height * 0.38), blue);
    canvas.drawLine(Offset(cx - 40, size.height * 0.58), Offset(cx + 40, size.height * 0.58), blue);

    Path sailLeft = Path()
      ..moveTo(cx - 4, mastTop + 8)
      ..quadraticBezierTo(cx - 55, size.height * 0.30, cx - 8, size.height * 0.38)
      ..quadraticBezierTo(cx - 25, size.height * 0.22, cx - 4, mastTop + 8);
    Path sailRight = Path()
      ..moveTo(cx + 4, mastTop + 14)
      ..quadraticBezierTo(cx + 65, size.height * 0.32, cx + 8, size.height * 0.39)
      ..quadraticBezierTo(cx + 28, size.height * 0.22, cx + 4, mastTop + 14);
    Path sailBottom = Path()
      ..moveTo(cx - 6, size.height * 0.40)
      ..quadraticBezierTo(cx - 60, size.height * 0.56, cx - 8, size.height * 0.60)
      ..moveTo(cx + 6, size.height * 0.40)
      ..quadraticBezierTo(cx + 60, size.height * 0.56, cx + 8, size.height * 0.60);

    canvas.drawPath(sailLeft, blue);
    canvas.drawPath(sailRight, blue);
    canvas.drawPath(sailBottom, blue);

    final hull = Path()
      ..moveTo(cx - 70, size.height * 0.72)
      ..quadraticBezierTo(cx, size.height * 0.95, cx + 70, size.height * 0.72)
      ..quadraticBezierTo(cx + 30, size.height * 0.88, cx - 30, size.height * 0.88)
      ..close();
    canvas.drawPath(hull, blue..style = PaintingStyle.stroke);

    final wave1 = Path()
      ..moveTo(20, size.height * 0.90)
      ..cubicTo(55, size.height * 0.84, 75, size.height * 0.96, 110, size.height * 0.90)
      ..cubicTo(145, size.height * 0.84, 165, size.height * 0.96, 200, size.height * 0.90)
      ..cubicTo(235, size.height * 0.84, 255, size.height * 0.96, size.width - 20, size.height * 0.90);
    canvas.drawPath(wave1, sea);

    for (int i = 0; i < 3; i++) {
      final x = size.width * (0.18 + i * 0.28);
      final y = size.height * (0.20 + (i.isEven ? 0.03 : 0.0));
      final bird = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + 6, y - 5, x + 12, y)
        ..quadraticBezierTo(x + 18, y - 5, x + 24, y);
      canvas.drawPath(bird, blue);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
