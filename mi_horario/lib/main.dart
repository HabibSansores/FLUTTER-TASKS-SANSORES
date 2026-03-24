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
      title: 'Mi Horario Académico',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
      ),
      home: const SchedulePage(),
    );
  }
}

class Subject {
  final String name;
  final String teacher;
  final List<String> days;
  final String time; // Formato guardado para lógica interna
  final Color color;

  Subject({
    required this.name,
    required this.teacher,
    required this.days,
    required this.time,
    required this.color,
  });
}

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late List<Subject> subjects;
  final List<String> weekDays = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
  ];

  @override
  void initState() {
    super.initState();
    // Datos iniciales precargados
    subjects = [
      Subject(
        name: 'Desarrollo Back-End',
        teacher: 'Rodrigo Fidel Gaxiola Soto',
        days: ['Miércoles', 'Viernes'],
        time: 'Miércoles: 09:00 – 11:00\nViernes: 10:00 – 13:00',
        color: Colors.green.shade400,
      ),
      Subject(
        name: 'Prog. Apps Móviles',
        teacher: 'Sara Nelly Moreno Cimé',
        days: ['Martes', 'Jueves'],
        time: 'Martes: 14:00 – 17:00\nJueves: 14:00 – 16:00',
        color: Colors.orange.shade400,
      ),
      Subject(
        name: 'Inteligencia Artificial',
        teacher: 'Larissa Jeanette Peniche',
        days: ['Lunes', 'Miércoles'],
        time: 'Lunes: 14:00 – 16:00\nMiércoles: 11:00 – 13:00',
        color: Colors.teal.shade400,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    const double hourHeight = 70.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Calendario Escolar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 2,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSubjectDialog,
        label: const Text('Materia'),
        icon: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Encabezado de Días
                  Row(
                    children: [
                      const SizedBox(
                        width: 60,
                      ), // Espacio para la columna de horas
                      ...weekDays.map(
                        (day) => Container(
                          width: 140,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              day,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Cuerpo del Horario
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Columna de Horas
                      SizedBox(
                        width: 60,
                        child: Column(
                          children: List.generate(14, (index) {
                            return Container(
                              height: hourHeight,
                              alignment: Alignment.topCenter,
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '${(7 + index).toString().padLeft(2, '0')}:00',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      // Columnas de Materias
                      ...weekDays.map(
                        (day) => SizedBox(
                          width: 140,
                          child: _buildDayColumn(day, hourHeight),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDayColumn(String day, double hourHeight) {
    List<Map<String, dynamic>> daySubjects = _getSubjectsForDay(day);
    List<Widget> children = [];
    double currentTime = 7.0;

    for (var subj in daySubjects) {
      double start = subj['start'];
      double end = subj['end'];
      double gap = start - currentTime;

      if (gap > 0) children.add(SizedBox(height: gap * hourHeight));

      double duration = end - start;
      children.add(
        GestureDetector(
          onTap: () => _showSubjectDetails(subj['subject']),
          child: Container(
            height: duration * hourHeight,
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: subj['color'].withOpacity(0.9),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    subj['name'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subj['timeRange'],
                    style: const TextStyle(color: Colors.white70, fontSize: 9),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      currentTime = end;
    }

    return Stack(
      children: [
        Column(children: children),
        // Líneas guía de fondo
        ...List.generate(
          14,
          (i) => Container(
            height: hourHeight,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- LÓGICA DE DATOS ---

  List<Map<String, dynamic>> _getSubjectsForDay(String day) {
    List<Map<String, dynamic>> result = [];
    for (var subject in subjects) {
      if (subject.days.contains(day)) {
        try {
          String subjectTime = subject.time
              .split('\n')
              .firstWhere((t) => t.startsWith(day), orElse: () => '');
          if (subjectTime.isNotEmpty) {
            String timeRange = subjectTime.split(': ')[1];
            double start = _timeToDouble(timeRange.split(' – ')[0]);
            double end = _timeToDouble(timeRange.split(' – ')[1]);
            result.add({
              'subject': subject,
              'name': subject.name,
              'start': start,
              'end': end,
              'timeRange': timeRange,
              'color': subject.color,
            });
          }
        } catch (e) {
          /* Error de parseo silencioso */
        }
      }
    }
    result.sort((a, b) => a['start'].compareTo(b['start']));
    return result;
  }

  double _timeToDouble(String time) {
    List<String> parts = time.trim().split(':');
    return int.parse(parts[0]) + int.parse(parts[1]) / 60.0;
  }

  // --- DIÁLOGOS ---

  void _showSubjectDetails(Subject subject) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(backgroundColor: subject.color, radius: 10),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    subject.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _detailRow(Icons.person, 'Profesor', subject.teacher),
            _detailRow(Icons.calendar_today, 'Días', subject.days.join(', ')),
            _detailRow(Icons.access_time, 'Horarios', subject.time),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              Text(value, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddSubjectDialog() {
    final nameController = TextEditingController();
    final teacherController = TextEditingController();
    TimeOfDay startTime = const TimeOfDay(hour: 8, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 9, minute: 0);
    List<String> selectedDays = [];
    Color selectedColor = Colors.blue.shade400;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nueva Materia'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                TextField(
                  controller: teacherController,
                  decoration: const InputDecoration(labelText: 'Profesor'),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.login),
                      label: Text('Inicio: ${startTime.format(context)}'),
                      onPressed: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: startTime,
                        );
                        if (time != null)
                          setDialogState(() => startTime = time);
                      },
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.logout),
                      label: Text('Fin: ${endTime.format(context)}'),
                      onPressed: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: endTime,
                        );
                        if (time != null) setDialogState(() => endTime = time);
                      },
                    ),
                  ],
                ),
                const Divider(),
                const Text(
                  'Días de clase:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Wrap(
                  spacing: 8,
                  children: weekDays.map((day) {
                    final isSelected = selectedDays.contains(day);
                    return FilterChip(
                      label: Text(day[0]), // Solo inicial para ahorrar espacio
                      selected: isSelected,
                      onSelected: (val) => setDialogState(
                        () => val
                            ? selectedDays.add(day)
                            : selectedDays.remove(day),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && selectedDays.isNotEmpty) {
                  final startStr =
                      '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
                  final endStr =
                      '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';

                  setState(() {
                    subjects.add(
                      Subject(
                        name: nameController.text,
                        teacher: teacherController.text,
                        days: selectedDays,
                        time: selectedDays
                            .map((d) => '$d: $startStr – $endStr')
                            .join('\n'),
                        color: selectedColor,
                      ),
                    );
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
