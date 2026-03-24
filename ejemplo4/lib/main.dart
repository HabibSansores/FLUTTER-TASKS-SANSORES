import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pro FAB',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
      home: const ExampleExpandableFab(),
    );
  }
}

@immutable
class ExampleExpandableFab extends StatelessWidget {
  const ExampleExpandableFab({super.key});

  static const actions = [
    {"title": "Crear Post", "icon": Icons.edit},
    {"title": "Subir Foto", "icon": Icons.image},
    {"title": "Subir Video", "icon": Icons.videocam},
  ];

  void _showAction(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            actions[index]["title"] as String,
            style: const TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🌈 Fondo moderno
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1E2C), Color(0xFF2D2D44), Color(0xFF3A3A5A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 16),
          itemCount: 20,
          itemBuilder: (context, index) => const FakeItem(),
        ),
      ),

      floatingActionButton: ExpandableFab(
        distance: 120,
        children: List.generate(actions.length, (i) {
          return ActionButton(
            icon: Icon(actions[i]["icon"] as IconData),
            onPressed: () => _showAction(context, i),
          );
        }),
      ),
    );
  }
}

class ExpandableFab extends StatefulWidget {
  const ExpandableFab({
    super.key,
    required this.distance,
    required this.children,
  });

  final double distance;
  final List<Widget> children;

  @override
  State<ExpandableFab> createState() => _ExpandableFabState();
}

class _ExpandableFabState extends State<ExpandableFab>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _open = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  void _toggle() {
    setState(() {
      _open = !_open;
      _open ? _controller.forward() : _controller.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [..._buildButtons(), _buildMainButton()],
      ),
    );
  }

  List<Widget> _buildButtons() {
    final children = <Widget>[];
    final step = 90.0 / (widget.children.length - 1);

    for (int i = 0; i < widget.children.length; i++) {
      final angle = step * i;

      children.add(
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            final offset = Offset.fromDirection(
              angle * (math.pi / 180),
              _animation.value * widget.distance,
            );

            return Positioned(
              right: 16 + offset.dx,
              bottom: 16 + offset.dy,
              child: Opacity(
                opacity: _animation.value,
                child: Transform.scale(scale: _animation.value, child: child),
              ),
            );
          },
          child: widget.children[i],
        ),
      );
    }

    return children;
  }

  Widget _buildMainButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: FloatingActionButton(
        onPressed: _toggle,
        backgroundColor: Colors.deepPurple,
        elevation: 10,
        child: AnimatedRotation(
          duration: const Duration(milliseconds: 300),
          turns: _open ? 0.125 : 0,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton({super.key, required this.icon, this.onPressed});

  final Widget icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      shape: const CircleBorder(),
      elevation: 8,
      color: Colors.deepPurpleAccent,
      child: IconButton(onPressed: onPressed, icon: icon, color: Colors.white),
    );
  }
}

class FakeItem extends StatelessWidget {
  const FakeItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      height: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withOpacity(0.1),
      ),
    );
  }
}
