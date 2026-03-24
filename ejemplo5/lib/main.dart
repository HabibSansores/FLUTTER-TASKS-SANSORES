import 'package:flutter/material.dart';

const routeHome = '/';
const routeSettings = '/settings';
const routePrefixDeviceSetup = '/setup/';
const routeDeviceSetupStartPage = 'find_devices';
const routeDeviceSetupSelectDevicePage = 'select_device';
const routeDeviceSetupConnectingPage = 'connecting';
const routeDeviceSetupFinishedPage = 'finished';
const routeDeviceSetupStart =
    '$routePrefixDeviceSetup$routeDeviceSetupStartPage';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Bulb App',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
      ),
      onGenerateRoute: (settings) {
        late Widget page;

        if (settings.name == routeHome) {
          page = const HomeScreen();
        } else if (settings.name == routeSettings) {
          page = const SettingsScreen();
        } else if (settings.name!.startsWith(routePrefixDeviceSetup)) {
          final subRoute = settings.name!.substring(
            routePrefixDeviceSetup.length,
          );
          page = SetupFlow(setupPageRoute: subRoute);
        } else {
          throw Exception('Ruta desconocida: ${settings.name}');
        }

        return MaterialPageRoute(builder: (_) => page);
      },
    );
  }
}

class SetupFlow extends StatefulWidget {
  const SetupFlow({super.key, required this.setupPageRoute});

  final String setupPageRoute;

  @override
  State<SetupFlow> createState() => _SetupFlowState();
}

class _SetupFlowState extends State<SetupFlow> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  void _next(String route) {
    _navigatorKey.currentState!.pushNamed(route);
  }

  Future<bool> _confirmExit() async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('¿Salir?'),
            content: const Text('Perderás el progreso actual.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Salir'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (_) async {
        if (await _confirmExit()) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Configurando dispositivo'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              if (await _confirmExit()) Navigator.pop(context);
            },
          ),
        ),
        body: Navigator(
          key: _navigatorKey,
          initialRoute: widget.setupPageRoute,
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case routeDeviceSetupStartPage:
                return MaterialPageRoute(
                  builder: (_) => WaitingPage(
                    message: 'Buscando dispositivos...',
                    onDone: () => _next(routeDeviceSetupSelectDevicePage),
                  ),
                );
              case routeDeviceSetupSelectDevicePage:
                return MaterialPageRoute(
                  builder: (_) => SelectDevicePage(
                    onSelect: (_) => _next(routeDeviceSetupConnectingPage),
                  ),
                );
              case routeDeviceSetupConnectingPage:
                return MaterialPageRoute(
                  builder: (_) => WaitingPage(
                    message: 'Conectando...',
                    onDone: () => _next(routeDeviceSetupFinishedPage),
                  ),
                );
              case routeDeviceSetupFinishedPage:
                return MaterialPageRoute(
                  builder: (_) =>
                      FinishedPage(onFinish: () => Navigator.pop(context)),
                );
              default:
                throw Exception('Ruta desconocida');
            }
          },
        ),
      ),
    );
  }
}

class WaitingPage extends StatefulWidget {
  const WaitingPage({super.key, required this.message, required this.onDone});

  final String message;
  final VoidCallback onDone;

  @override
  State<WaitingPage> createState() => _WaitingPageState();
}

class _WaitingPageState extends State<WaitingPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), widget.onDone);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(strokeWidth: 4),
          const SizedBox(height: 20),
          Text(widget.message, style: const TextStyle(fontSize: 18)),
        ],
      ),
    );
  }
}

class SelectDevicePage extends StatelessWidget {
  const SelectDevicePage({super.key, required this.onSelect});

  final Function(String) onSelect;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton.icon(
        icon: const Icon(Icons.lightbulb),
        label: const Text('Seleccionar foco'),
        onPressed: () => onSelect('device_id'),
      ),
    );
  }
}

class FinishedPage extends StatelessWidget {
  const FinishedPage({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [Colors.green, Colors.teal]),
            ),
            child: const Icon(Icons.check, size: 80, color: Colors.white),
          ),
          const SizedBox(height: 20),
          const Text(
            '¡Conectado!',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: onFinish, child: const Text('Finalizar')),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, routeSettings),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Colors.deepPurple, Colors.purpleAccent],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurple.withOpacity(0.6),
                    blurRadius: 40,
                  ),
                ],
              ),
              child: const Icon(Icons.lightbulb, size: 90, color: Colors.white),
            ),
            const SizedBox(height: 20),
            const Text(
              'Agrega tu primer foco 💡',
              style: TextStyle(fontSize: 20),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, routeDeviceSetupStart),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        children: [
          SwitchListTile(
            value: true,
            onChanged: (_) {},
            title: const Text('Modo oscuro'),
          ),
        ],
      ),
    );
  }
}
