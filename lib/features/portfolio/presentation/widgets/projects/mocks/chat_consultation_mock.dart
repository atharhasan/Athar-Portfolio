import 'dart:math' as math;

import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/mocks/mock_loop.dart';
import 'package:flutter/material.dart';

/// Legal consultation app: messages land one by one, the lawyer types, a
/// document is shared, then a video consultation rings through.
class ChatConsultationMock extends StatelessWidget {
  const ChatConsultationMock({required this.accent, super.key});

  final Color accent;

  static const List<({String text, bool incoming, double at})> _messages =
      <({String text, bool incoming, double at})>[
    (text: 'Hi, I need advice on a\ncontract clause.', incoming: true, at: 0.06),
    (text: 'Sure — send it over and\nwe can review it live.', incoming: false, at: 0.20),
    (text: 'Uploaded ✓', incoming: true, at: 0.46),
  ];

  @override
  Widget build(BuildContext context) {
    return MockLoop(
      duration: const Duration(seconds: 11),
      builder: (context, t) {
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _ChatHeader(accent: accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    // Pinned to the bottom like a real chat, and immune to the
                    // thread growing taller than the phone screen.
                    child: SingleChildScrollView(
                      reverse: true,
                      physics: const NeverScrollableScrollPhysics(),
                      child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (final message in _messages)
                          _Bubble(
                            text: message.text,
                            incoming: message.incoming,
                            progress: stepProgress(t, message.at, 0.07),
                            accent: accent,
                          ),
                        if (t > 0.30 && t < 0.46)
                          _TypingBubble(t: t, accent: accent)
                        else
                          const SizedBox(height: 22),
                        _DocumentChip(progress: stepProgress(t, 0.54, 0.08), accent: accent),
                      ],
                      ),
                    ),
                  ),
                ),
                _Composer(accent: accent),
              ],
            ),
            _IncomingCallCard(progress: stepProgress(t, 0.70, 0.08), pulse: t, accent: accent),
          ],
        );
      },
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: <Color>[accent, accent.withValues(alpha: 0.4)],
              ),
            ),
            alignment: Alignment.center,
            child: const Text('S', style: TextStyle(fontSize: 10, color: Colors.white)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Adv. Sarah M.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.mono(color: Colors.white, fontSize: 9, letterSpacing: 0),
              ),
              Row(
                children: <Widget>[
                  Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF34D399),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'online',
                    style: AppTextStyles.mono(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 7,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.videocam_rounded, size: 14, color: accent),
          const SizedBox(width: 8),
          Icon(Icons.call_rounded, size: 13, color: Colors.white.withValues(alpha: 0.6)),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.text,
    required this.incoming,
    required this.progress,
    required this.accent,
  });

  final String text;
  final bool incoming;
  final double progress;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0) return const SizedBox.shrink();

    return Align(
      alignment: incoming ? Alignment.centerLeft : Alignment.centerRight,
      child: Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset((incoming ? -14 : 14) * (1 - progress), 8 * (1 - progress)),
          child: Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
            constraints: const BoxConstraints(maxWidth: 150),
            decoration: BoxDecoration(
              color: incoming
                  ? Colors.white.withValues(alpha: 0.08)
                  : accent.withValues(alpha: 0.22),
              border: Border.all(
                color: incoming
                    ? Colors.white.withValues(alpha: 0.10)
                    : accent.withValues(alpha: 0.45),
              ),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(10),
                topRight: const Radius.circular(10),
                bottomLeft: Radius.circular(incoming ? 2 : 10),
                bottomRight: Radius.circular(incoming ? 10 : 2),
              ),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 8.5,
                height: 1.35,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.t, required this.accent});

  final double t;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
            bottomRight: Radius.circular(10),
            bottomLeft: Radius.circular(2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int index = 0; index < 3; index++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: Transform.translate(
                  // Each dot bounces a third of a cycle behind the previous.
                  offset: Offset(0, -2 * math.sin((t * 26 + index * 0.9) * math.pi).abs()),
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DocumentChip extends StatelessWidget {
  const _DocumentChip({required this.progress, required this.accent});

  final double progress;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0) return const SizedBox(height: 34);

    return Opacity(
      opacity: progress,
      child: Transform.scale(
        scale: 0.9 + 0.1 * progress,
        child: Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.description_rounded, size: 14, color: accent),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'contract_v3.pdf',
                      style: AppTextStyles.mono(color: Colors.white, fontSize: 7.5, letterSpacing: 0),
                    ),
                    const SizedBox(height: 2),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 2,
                        backgroundColor: Colors.white.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Container(
              height: 22,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Text(
                'Message…',
                style: TextStyle(fontSize: 8, color: Colors.white.withValues(alpha: 0.35)),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
            child: const Icon(Icons.send_rounded, size: 11, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}

class _IncomingCallCard extends StatelessWidget {
  const _IncomingCallCard({
    required this.progress,
    required this.pulse,
    required this.accent,
  });

  final double progress;
  final double pulse;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0) return const SizedBox.shrink();

    final ring = 1 + 0.12 * math.sin(pulse * 24 * math.pi).abs();

    return Align(
      alignment: Alignment.bottomCenter,
      child: Transform.translate(
        offset: Offset(0, 60 * (1 - Curves.easeOutBack.transform(progress))),
        child: Container(
          margin: const EdgeInsets.all(10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF11172B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent.withValues(alpha: 0.5)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: accent.withValues(alpha: 0.35),
                blurRadius: 26,
                spreadRadius: -6,
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Transform.scale(
                scale: ring,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: 0.2),
                    border: Border.all(color: accent),
                  ),
                  child: Icon(Icons.videocam_rounded, size: 13, color: accent),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Video consultation',
                      style: AppTextStyles.mono(color: Colors.white, fontSize: 8, letterSpacing: 0),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Adv. Sarah is calling…',
                      style: TextStyle(
                        fontSize: 7.5,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF34D399),
                ),
                child: const Icon(Icons.call_rounded, size: 11, color: Colors.black87),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
