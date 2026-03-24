import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

void main() => runApp(const AnimatedContainerApp());

class AnimatedContainerApp extends StatelessWidget {
  const AnimatedContainerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pro Animation',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _width = 120;
  double _height = 120;
  Color _color = Colors.deepPurple;
  BorderRadiusGeometry _borderRadius = BorderRadius.circular(20);

  void _randomize() {
    final random = Random();

    setState(() {
      _width = random.nextInt(250) + 80;
      _height = random.nextInt(250) + 80;

      _color = Color.fromARGB(
        255,
        random.nextInt(256),
        random.nextInt(256),
        random.nextInt(256),
      );

      _borderRadius = BorderRadius.circular(random.nextInt(80).toDouble());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🌈 Fondo con gradiente
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1E2C), Color(0xFF2A2A40), Color(0xFF3A3A5A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOutCubic,
                width: _width,
                height: _height,
                decoration: BoxDecoration(
                  color: _color.withOpacity(0.85),
                  borderRadius: _borderRadius,
                  boxShadow: [
                    BoxShadow(
                      color: _color.withOpacity(0.6),
                      blurRadius: 25,
                      spreadRadius: 2,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),

      // 🚀 Botón flotante
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _randomize,
        backgroundColor: Colors.deepPurple,
        elevation: 10,
        icon: const Icon(Icons.auto_awesome),
        label: const Text("Animar"),
      ),
    );
  }
}
