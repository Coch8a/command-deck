import '../services/sound_effects.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import 'setup_screen.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameProvider>();
    final subtitle = state.hasGame
        ? '${state.army} · ${state.detachments.isEmpty ? 'No detachment' : state.detachments.join(' + ')}'
        : '${state.defaultArmy} · ${state.defaultDetachments.isEmpty ? 'No detachment' : state.defaultDetachments.join(' + ')}';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
              child: state.loading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _HomeTitleBanner(),
                        const SizedBox(height: 10),
                        Text(subtitle, textAlign: TextAlign.center),
                        const SizedBox(height: 24),
                        if (state.loadError != null)
                          Text(state.loadError!, textAlign: TextAlign.center),
                        ElevatedButton(
                          onPressed: SoundEffects.press(
                            state.catalog == null
                                ? null
                                : () => Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (_) => const SetupScreen(),
                                      ),
                                    ),
                          ),
                          child: const Text('New Game'),
                        ),
                        if (state.hasGame) ...[
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: SoundEffects.press(
                              () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => const GameScreen(),
                                ),
                              ),
                            ),
                            child: const Text('Continue Game'),
                          ),
                        ],
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: SoundEffects.press(
                            () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const SettingsScreen(),
                              ),
                            ),
                          ),
                          child: const Text('Settings'),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Original, programmatically drawn terminal skull. No external artwork.
class _HomeTitleBanner extends StatelessWidget {
  const _HomeTitleBanner();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: 'Command Deck',
      child: ExcludeSemantics(
        child: SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TitleBars(reverse: true, color: color),
                const SizedBox(width: 10),
                Text('C',
                    style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: color)),
                const SizedBox(width: 1),
                CustomPaint(
                  size: const Size(35, 43),
                  painter: _TerminalSkullPainter(color),
                ),
                const SizedBox(width: 1),
                Text('mmand Deck',
                    style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: color)),
                const SizedBox(width: 10),
                _TitleBars(reverse: false, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TitleBars extends StatelessWidget {
  const _TitleBars({required this.reverse, required this.color});
  final bool reverse;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
            reverse ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          _line(38),
          const SizedBox(height: 5),
          _line(27),
          const SizedBox(height: 5),
          _line(16),
        ],
      );

  Widget _line(double length) =>
      Container(width: length, height: 2, color: color);
}

class _TerminalSkullPainter extends CustomPainter {
  const _TerminalSkullPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 58);
    final line = Paint()
      ..color = color
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Dome, cheeks, and jaw are one continuous outline.
    final outline = Path()
      ..moveTo(7, 31)
      ..cubicTo(4, 25, 5, 14, 10, 9)
      ..cubicTo(16, 1, 34, 1, 40, 10)
      ..cubicTo(44, 16, 44, 25, 41, 32)
      ..cubicTo(45, 37, 43, 41, 37, 42)
      ..lineTo(35, 51)
      ..quadraticBezierTo(32, 54, 29, 51)
      ..lineTo(26, 54)
      ..quadraticBezierTo(24, 56, 22, 54)
      ..lineTo(19, 51)
      ..quadraticBezierTo(16, 54, 13, 51)
      ..lineTo(11, 42)
      ..cubicTo(5, 41, 3, 37, 7, 31)
      ..close();
    canvas.drawPath(outline, line);

    final leftEye = Path()
      ..moveTo(10, 28)
      ..cubicTo(11, 22, 19, 22, 22, 27)
      ..cubicTo(22, 34, 16, 37, 11, 34)
      ..cubicTo(8, 32, 9, 30, 10, 28);
    final rightEye = Path()
      ..moveTo(26, 27)
      ..cubicTo(29, 22, 37, 22, 38, 28)
      ..cubicTo(39, 32, 36, 35, 32, 35)
      ..cubicTo(27, 35, 25, 32, 26, 27);
    canvas.drawPath(leftEye, line);
    canvas.drawPath(rightEye, line);
    canvas.drawPath(
      Path()
        ..moveTo(24, 34)
        ..lineTo(20, 42)
        ..quadraticBezierTo(24, 45, 28, 42)
        ..close(),
      line,
    );
    canvas.drawLine(const Offset(19, 48), const Offset(19, 52), line);
    canvas.drawLine(const Offset(24, 49), const Offset(24, 54), line);
    canvas.drawLine(const Offset(29, 48), const Offset(29, 52), line);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TerminalSkullPainter oldDelegate) =>
      oldDelegate.color != color;
}
