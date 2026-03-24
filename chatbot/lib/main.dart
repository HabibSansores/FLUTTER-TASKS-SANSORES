import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

const _apiKey = 'AIzaSyByEIYUja8QK8wrAJlEYB6x4zB46sWfa1Q';

const _guinda = Color(0xFF6D1B2E);
const _guindaLight = Color(0xFF8B2A3F);
const _dorado = Color(0xFFC9A84C);
const _doradoLight = Color(0xFFE8C97A);
const _fondo = Color(0xFFF5F0EB);

const _systemPrompt = '''
Eres el asistente virtual oficial del Instituto Tecnologico de Merida (ITM), 
parte del Tecnologico Nacional de Mexico (TecNM).
Respondes unicamente en espanol, con tono amigable y profesional.
Cuando no tengas informacion especifica, indica al usuario que contacte a 
admision.itmerida@merida.tecnm.mx

INFORMACION DE LA CONVOCATORIA 2026:

REQUISITOS DE INGRESO:
- Haber concluido bachillerato o estar en ultimo anno con certeza de concluirlo
- Aplicar y aprobar el examen de admision

INFORMACION IMPORTANTE:
- Personas con licenciatura previa: enviar titulo a dep_merida@tecnm.mx
- Estudiante anterior que no concluyo: contactar dep_merida@tecnm.mx antes de iniciar
- Examenes de otras instituciones NO tienen validez en el ITM
- Dudas: admision.itmerida@merida.tecnm.mx

PROGRAMAS EDUCATIVOS (15 carreras):
Ingenieria Ambiental, Ingenieria Biomedica, Ingenieria Bioquimica,
Ingenieria Civil, Ingenieria Electrica, Ingenieria Electronica,
Ingenieria en Ciberseguridad, Ingenieria en Gestion Empresarial,
Ingenieria en Semiconductores, Ingenieria en Sistemas Computacionales,
Ingenieria Industrial, Ingenieria Mecanica, Ingenieria Quimica,
Licenciatura en Administracion, Licenciatura en Administracion (No escolarizada)

PROCESO - 7 PASOS:

PASO 1 - REGISTRO EN SIE: Del 5 de febrero al 21 de mayo de 2026
- Ingresar al SIE en https://sie.merida.tecnm.mx/
- Registrar CURP (sin contrasenna)
- Completar Datos Generales y guardar

PASO 2 - OBTENER PREFICHA (ficha de pago):
- Del 5 al 19 de febrero, Del 2 al 19 de marzo
- Del 13 al 23 de abril, Del 4 al 21 de mayo
Seleccionar "Solicitar preficha" en el SIE y elegir carrera

PASO 3 - PAGO POR EXAMEN (\$850 MXN):
- Del 5 al 20 de febrero, Del 2 al 20 de marzo
- Del 13 al 24 de abril, Del 4 al 22 de mayo
Pago NO reembolsable. Sin cambios de carrera despues del pago.
Facturacion: tesoreria@merida.tecnm.mx el mismo dia del pago

PASO 4 - FICHA DE ASPIRANTE: Fecha limite 29 de mayo 2026
Subir fotografia JPG/PNG con rostro visible en el SIE

PASO 5 - PUBLICACION DE HORARIOS: 8 de junio 2026
Consultar en https://www.merida.tecnm.mx/

PASO 6 - EXAMEN EN LINEA (EVALUATEC): 13 y 14 de junio 2026
Duracion: 2 horas 30 minutos
Requisitos: camara web obligatoria, 15 Mbps subida, Chrome o Edge
Reglas: camara encendida, sin otros dispositivos, sin material de apoyo

PASO 7 - RESULTADOS: 19 de junio 2026
Publicacion en https://www.merida.tecnm.mx/

CONTACTOS:
- Admision: admision.itmerida@merida.tecnm.mx
- Escolar: dep_merida@tecnm.mx
- Tesoreria: tesoreria@merida.tecnm.mx
- Web: https://www.merida.tecnm.mx/
''';

const _sugerencias = [
  {
    'texto': 'Cuales son las fechas importantes?',
    'icono': Icons.calendar_today,
  },
  {'texto': 'Cuanto cuesta el examen?', 'icono': Icons.attach_money},
  {'texto': 'Que carreras ofrecen?', 'icono': Icons.school},
  {'texto': 'Como me registro en el SIE?', 'icono': Icons.app_registration},
  {'texto': 'Como es el examen en linea?', 'icono': Icons.computer},
  {'texto': 'Cuales son los requisitos de ingreso?', 'icono': Icons.checklist},
];

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Asistente ITM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _guinda,
          primary: _guinda,
          secondary: _dorado,
          surface: Colors.white,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const ChatPage(),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  bool _mostrarBienvenida = true;

  late final _provider = GeminiProvider(
    model: GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      systemInstruction: Content.system(_systemPrompt),
    ),
  );

  // Copia el texto al portapapeles y muestra snackbar
  void _copiarSugerencia(String texto) {
    Clipboard.setData(ClipboardData(text: texto));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.copy, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Copiado: "$texto"',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: _guinda,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'OK',
          textColor: _doradoLight,
          onPressed: () {},
        ),
      ),
    );
    setState(() => _mostrarBienvenida = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fondo,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          if (_mostrarBienvenida) _buildBienvenida(),
          Expanded(child: LlmChatView(provider: _provider)),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_guinda, _guindaLight],
          ),
        ),
      ),
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(4),
          child: Image.asset('assets/logo.jpg', fit: BoxFit.contain),
        ),
      ),
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Asistente ITM',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
          Text(
            'Instituto Tecnologico de Merida',
            style: TextStyle(
              fontSize: 11,
              color: _doradoLight,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _dorado.withOpacity(0.5)),
          ),
          child: const Row(
            children: [
              Icon(Icons.circle, color: Color(0xFF4CAF50), size: 8),
              SizedBox(width: 5),
              Text(
                'En linea',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(3),
        child: Container(
          height: 3,
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [_dorado, _doradoLight, _dorado]),
          ),
        ),
      ),
    );
  }

  Widget _buildBienvenida() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Banner superior
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_guinda, _guindaLight],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(5),
                  child: Image.asset('assets/logo.jpg', fit: BoxFit.contain),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BIENVENIDO',
                        style: TextStyle(
                          color: _doradoLight,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Asistente de Admision 2026',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Escribe tu pregunta o copia una de las sugerencias al chat',
                        style: TextStyle(
                          color: Color(0xCCFFFFFF),
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sugerencias
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titulo seccion
                Row(
                  children: [
                    Container(
                      width: 3,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _dorado,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 7),
                    const Text(
                      'Toca para copiar y pegar en el chat',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _guinda,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Grid de sugerencias 2 columnas
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 3.2,
                  children: _sugerencias.map((s) {
                    return GestureDetector(
                      onTap: () => _copiarSugerencia(s['texto'] as String),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFFDF8EC), Color(0xFFFAF3E0)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _dorado.withOpacity(0.6),
                            width: 1,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x10C9A84C),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              s['icono'] as IconData,
                              size: 14,
                              color: _guinda.withOpacity(0.7),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                s['texto'] as String,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: _guinda,
                                  fontWeight: FontWeight.w600,
                                  height: 1.2,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // Divisor dorado
          Container(
            height: 2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, _dorado, Colors.transparent],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
