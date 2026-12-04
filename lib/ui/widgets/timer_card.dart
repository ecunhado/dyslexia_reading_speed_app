import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';

import '../../l10n/app_strings.dart';
import '../../session/reading_session.dart';
import '../../session/time_format.dart';
import '../../theme/brand.dart';
import '../ui_scale.dart';
import 'brand_button.dart';
import 'brand_card.dart';
import 'section_title.dart';

/// Navy panel with the stopwatch and its Start/Stop and Reset buttons.
class TimerCard extends StatelessWidget {
  const TimerCard({
    super.key,
    required this.session,
    required this.onToggle,
    required this.onReset,
    this.fill = false,
  });

  final ReadingSession session;
  final VoidCallback onToggle;
  final VoidCallback onReset;

  /// Whether to spread the content over all the height the card is given.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final s = AppStrings.of(context);

    return BrandCard(
      tone: CardTone.navy,
      padding: EdgeInsets.fromLTRB(18 * k, 14 * k, 18 * k, 16 * k),
      child: ListenableBuilder(
        listenable: session,
        builder: (context, _) {
          final status = session.status;
          return LayoutBuilder(
            builder: (context, constraints) {
              // Narrow cards stack the buttons and shorten the status pill.
              final narrow = constraints.maxWidth < 250 * k;
              final toggle = StartStopButton(
                status: status,
                onPressed: onToggle,
              );
              final reset = BrandButton(
                label: s.reset,
                icon: Icons.restart_alt_rounded,
                tone: ButtonTone.ghostOnDark,
                onPressed: session.hasData ? onReset : null,
              );
              return Column(
                mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: fill
                    ? MainAxisAlignment.spaceBetween
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SectionTitle(
                          title: s.timeTitle,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8 * k),
                      StatusPill(status: status, showLabel: !narrow),
                    ],
                  ),
                  if (!fill) SizedBox(height: 6 * k),
                  ElapsedTimeText(session: session, fontSize: 52 * k),
                  if (!fill) SizedBox(height: 12 * k),
                  if (narrow)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        toggle,
                        SizedBox(height: 10 * k),
                        reset,
                      ],
                    )
                  else
                    Row(
                      children: [
                        Expanded(flex: 3, child: toggle),
                        SizedBox(width: 10 * k),
                        Expanded(flex: 2, child: reset),
                      ],
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Start, Stop or Continue, depending on the stopwatch.
class StartStopButton extends StatelessWidget {
  const StartStopButton({
    super.key,
    required this.status,
    required this.onPressed,
  });

  final TimerStatus status;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final (label, icon, tone) = switch (status) {
      TimerStatus.idle => (s.start, Icons.play_arrow_rounded, ButtonTone.sky),
      TimerStatus.running => (s.stop, Icons.stop_rounded, ButtonTone.coral),
      TimerStatus.paused => (
        s.resume,
        Icons.play_arrow_rounded,
        ButtonTone.sky,
      ),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: BrandButton(
        key: ValueKey(status),
        label: label,
        icon: icon,
        tone: tone,
        onPressed: onPressed,
      ),
    );
  }
}

/// The elapsed time with tenths of a second, refreshed while running.
class ElapsedTimeText extends StatefulWidget {
  const ElapsedTimeText({
    super.key,
    required this.session,
    required this.fontSize,
  });

  final ReadingSession session;
  final double fontSize;

  @override
  State<ElapsedTimeText> createState() => _ElapsedTimeTextState();
}

class _ElapsedTimeTextState extends State<ElapsedTimeText>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late int _tenths;

  int get _currentTenths => widget.session.elapsed.inMilliseconds ~/ 100;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _tenths = _currentTenths;
    widget.session.addListener(_onSessionChanged);
    if (widget.session.isRunning) _ticker.start();
  }

  @override
  void didUpdateWidget(ElapsedTimeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session != widget.session) {
      oldWidget.session.removeListener(_onSessionChanged);
      widget.session.addListener(_onSessionChanged);
      _onSessionChanged();
    }
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSessionChanged);
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration _) {
    final tenths = _currentTenths;
    if (tenths != _tenths) setState(() => _tenths = tenths);
  }

  void _onSessionChanged() {
    final running = widget.session.isRunning;
    if (running && !_ticker.isActive) _ticker.start();
    if (!running && _ticker.isActive) _ticker.stop();
    setState(() => _tenths = _currentTenths);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final elapsed = Duration(milliseconds: _tenths * 100);
    final parts = splitElapsed(elapsed);
    return Semantics(
      label: s.timeSemantics(elapsed),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: parts.clock),
              TextSpan(
                text: '${s.decimalSeparator}${parts.tenths}',
                style: TextStyle(
                  fontSize: widget.fontSize * 0.56,
                  fontWeight: FontWeight.w600,
                  color: Brand.blueLight,
                ),
              ),
            ],
          ),
          maxLines: 1,
          style: displayStyle(
            widget.fontSize,
            weight: FontWeight.w700,
            color: Colors.white,
            height: 1.1,
            tabularFigures: true,
          ),
        ),
      ),
    );
  }
}

/// Ready / Timing / Paused indicator.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status, this.showLabel = true});

  final TimerStatus status;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final s = AppStrings.of(context);
    final (label, color) = switch (status) {
      TimerStatus.idle => (s.statusReady, Brand.mist),
      TimerStatus.running => (s.statusRunning, Brand.orange),
      TimerStatus.paused => (s.statusPaused, Brand.sun),
    };
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: showLabel
            ? EdgeInsets.symmetric(horizontal: 11 * k, vertical: 6 * k)
            : EdgeInsets.all(8 * k),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PulsingDot(
              color: color,
              size: 8 * k,
              pulsing: status == TimerStatus.running,
            ),
            if (showLabel) ...[
              SizedBox(width: 7 * k),
              Text(
                label,
                style: bodyStyle(
                  13.5 * k,
                  weight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot({
    required this.color,
    required this.size,
    required this.pulsing,
  });

  final Color color;
  final double size;
  final bool pulsing;

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_PulsingDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pulsing != widget.pulsing) _sync();
  }

  void _sync() {
    if (widget.pulsing) {
      _controller.repeat(reverse: true);
    } else {
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color,
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.55 * t),
                blurRadius: widget.size * 1.2 * t,
                spreadRadius: widget.size * 0.35 * t,
              ),
            ],
          ),
        );
      },
    );
  }
}
