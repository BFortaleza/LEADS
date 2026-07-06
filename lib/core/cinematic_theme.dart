import 'package:flutter/material.dart';

// 1. TÍTULO CON EFECTO SUAVE (PING-PONG)
class ShimmerTitle extends StatefulWidget {
  final String text;
  const ShimmerTitle({super.key, required this.text});

  @override
  State<ShimmerTitle> createState() => _ShimmerTitleState();
}

class _ShimmerTitleState extends State<ShimmerTitle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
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
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: const [Colors.white30, Colors.white, Colors.white30],
              stops: const [0.0, 0.5, 1.0],
              begin: Alignment(-1.0 + (_controller.value * 2), 0.0),
              end: Alignment(0.0 + (_controller.value * 2), 0.0),
            ).createShader(bounds);
          },
          child: Text(
            widget.text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 45,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }
}

// 2. TARJETA UNIVERSAL CON EFECTO HOVER
class CinematicCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Color glowColor;

  const CinematicCard({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.glowColor = Colors.blue,
  });

  @override
  State<CinematicCard> createState() => _CinematicCardState();
}

class _CinematicCardState extends State<CinematicCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: Matrix4.identity()..scale(_isHovered ? 1.03 : 1.0),
          decoration: BoxDecoration(
            color: _isHovered
                ? widget.glowColor.withOpacity(0.1)
                : const Color(0xFF0F172A).withOpacity(0.7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isHovered
                  ? widget.glowColor.withOpacity(0.5)
                  : Colors.white.withOpacity(0.1),
              width: _isHovered ? 1.5 : 1,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: widget.glowColor.withOpacity(0.2),
                      blurRadius: 15,
                    ),
                  ]
                : [],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

// 3. BOTÓN PRINCIPAL (Home)
class GlowingButton extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final bool showEdit;
  final bool compact;

  const GlowingButton({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.onEdit,
    this.showEdit = false,
    this.compact = false,
  });

  @override
  State<GlowingButton> createState() => _GlowingButtonState();
}

class _GlowingButtonState extends State<GlowingButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          margin: EdgeInsets.only(bottom: widget.compact ? 10 : 20),
          padding: EdgeInsets.all(widget.compact ? 16 : 24),
          transform: Matrix4.identity()
            ..translate(0.0, _isHovered ? -4.0 : 0.0),
          decoration: BoxDecoration(
            color: _isHovered
                ? widget.color.withOpacity(0.08)
                : const Color(0xFF0F172A).withOpacity(0.4),
            borderRadius: BorderRadius.circular(widget.compact ? 16 : 24),
            border: Border.all(
              color: _isHovered
                  ? widget.color.withOpacity(0.6)
                  : Colors.white.withOpacity(0.05),
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: widget.color.withOpacity(0.2),
                      blurRadius: 25,
                    ),
                  ]
                : [],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(widget.compact ? 8 : 12),
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: widget.color.withOpacity(0.2)),
                  boxShadow: _isHovered
                      ? [
                          BoxShadow(
                            color: widget.color.withOpacity(0.4),
                            blurRadius: 10,
                          ),
                        ]
                      : [],
                ),
                child: Icon(
                  widget.icon,
                  color: widget.color,
                  size: widget.compact ? 20 : 28,
                ),
              ),
              SizedBox(width: widget.compact ? 15 : 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title.toUpperCase(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: widget.compact ? 12 : 14,
                        letterSpacing: 1.5,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.subtitle.toUpperCase(),
                      style: TextStyle(
                        fontSize: widget.compact ? 8 : 9,
                        color: Colors.white.withOpacity(0.4),
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.showEdit)
                IconButton(
                  icon: const Icon(
                    Icons.settings,
                    color: Colors.white24,
                    size: 20,
                  ),
                  onPressed: widget.onEdit,
                )
              else
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: Colors.white.withOpacity(0.3),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// 4. FONDO Y LAYOUT PROFESIONAL
class CinematicScaffold extends StatefulWidget {
  final Widget child;
  const CinematicScaffold({super.key, required this.child});
  @override
  State<CinematicScaffold> createState() => _CinematicScaffoldState();
}

class _CinematicScaffoldState extends State<CinematicScaffold> {
  double _x = 0;
  double _y = 0;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (e) => setState(() {
        _x = (e.position.dx - MediaQuery.of(context).size.width / 2) / 100;
        _y = (e.position.dy - MediaQuery.of(context).size.height / 2) / 100;
      }),
      child: Scaffold(
        backgroundColor: const Color(0xFF020617),
        body: Stack(
          children: [
            Positioned.fill(
              child: Transform.translate(
                offset: Offset(_x, _y),
                child: Transform.scale(
                  scale: 1.05,
                  child: Image.network(
                    'https://i.ibb.co/9kpPs8Sx/FONFO-LEADS2.webp',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Container(
                color: const Color(0xFF020617).withOpacity(0.85),
              ),
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: widget.child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
