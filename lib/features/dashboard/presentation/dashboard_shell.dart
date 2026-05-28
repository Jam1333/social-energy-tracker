import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DashboardShell extends StatelessWidget {
  const DashboardShell({
    super.key,
    required this.child,
    required this.location,
  });

  final Widget child;
  final String location;

  int _indexForLocation(String location) {
    if (location.startsWith('/people')) return 1;
    if (location.startsWith('/insights')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final index = _indexForLocation(location);

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          const _FancyBackground(),
          SafeArea(child: child),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: EdgeInsetsGeometry.all(14),
        child: FloatingActionButton.extended(
          onPressed: () => context.push('/log'),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Log'),
        ),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          boxShadow: [
            BoxShadow(
              blurRadius: 30,
              offset: const Offset(0, 14),
              color: Colors.black.withValues(alpha: 0.25),
            ),
          ],
        ),
        child: Row(
          children: [
            _NavItem(
              icon: Icons.home_rounded,
              label: 'Home',
              selected: index == 0,
              onTap: () => context.go('/'),
            ),
            _NavItem(
              icon: Icons.group_rounded,
              label: 'People',
              selected: index == 1,
              onTap: () => context.go('/people'),
            ),
            const SizedBox(width: 72),
            _NavItem(
              icon: Icons.auto_graph_rounded,
              label: 'Insights',
              selected: index == 2,
              onTap: () => context.go('/insights'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FancyBackground extends StatelessWidget {
  const _FancyBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF0F172A),
                const Color(0xFF111827),
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.24),
              ],
            ),
          ),
        ),
        Positioned(
          top: -80,
          left: -60,
          child: _GlowBlob(color: const Color(0xFF8C7BFF), size: 240),
        ),
        Positioned(
          top: 140,
          right: -90,
          child: _GlowBlob(color: const Color(0xFF42D3B3), size: 220),
        ),
        Positioned(
          bottom: 100,
          left: -70,
          child: _GlowBlob(color: const Color(0xFFF59E0B), size: 180),
        ),
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: const SizedBox.expand(),
        ),
      ],
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.45), Colors.transparent],
        ),
      ),
    );
  }
}
