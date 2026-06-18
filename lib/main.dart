import 'package:flutter/material.dart';

import 'models/report.dart';
import 'services/api_service.dart';
import 'services/connectivity_service.dart';
import 'services/database_service.dart';
import 'services/firestore_service.dart';
import 'services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.instance.init();
  await ConnectivityService.instance.init();
  await FirestoreService.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart News Offline',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F3FF),
        useMaterial3: true,
        cardTheme: CardThemeData(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 4,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 20,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      home: const ReportHomePage(),
    );
  }
}

class ReportHomePage extends StatefulWidget {
  const ReportHomePage({super.key});

  @override
  State<ReportHomePage> createState() => _ReportHomePageState();
}

class _ReportHomePageState extends State<ReportHomePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _summaryController = TextEditingController();
  bool _isConnected = false;
  bool _loading = false;
  List<ReportItem> _reports = [];

  @override
  void initState() {
    super.initState();
    ConnectivityService.instance.onConnectivityChanged.listen((connected) {
      setState(() {
        _isConnected = connected;
      });
      if (connected) {
        _syncPendingReports();
      }
    });
    _refreshReports();
  }

  Future<void> _refreshReports() async {
    setState(() {
      _loading = true;
    });
    final localReports = await DatabaseService.instance.getReports();
    setState(() {
      _reports = localReports;
      _loading = false;
    });
  }

  Future<void> _addManualReport() async {
    final title = _titleController.text.trim();
    final summary = _summaryController.text.trim();

    if (title.isEmpty || summary.isEmpty) {
      _showMessage('Ingresa título y resumen antes de guardar.');
      return;
    }

    final report = ReportItem(
      title: title,
      summary: summary,
      source: 'Manual',
      synced: false,
      createdAt: DateTime.now(),
    );

    await DatabaseService.instance.insertReport(report);
    _titleController.clear();
    _summaryController.clear();
    await _refreshReports();
    _showMessage('Guardado localmente.');

    if (_isConnected) {
      await _syncPendingReports();
    }
  }

  Future<void> _fetchRemoteReports() async {
    setState(() {
      _loading = true;
    });

    try {
      final fetched = await ApiService.instance.fetchRemoteReports();
      for (final report in fetched) {
        await DatabaseService.instance.insertReport(report);
      }
      await _refreshReports();
      _showMessage('Datos externos guardados localmente.');
      if (_isConnected) {
        await _syncPendingReports();
      }
    } catch (error) {
      _showMessage('Error al obtener datos remotos: $error');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _syncPendingReports() async {
    try {
      await SyncService.instance.syncPendingReports();
      await _refreshReports();
      _showMessage('Sincronización completada.');
    } catch (_) {
      _showMessage('No se pudo sincronizar con el servidor remoto.');
    }
  }

  Future<void> _deleteReport(ReportItem report) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar noticia?'),
        content: Text('¿Estás seguro de que quieres eliminar "${report.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseService.instance.deleteReport(report.id ?? 0);
      await _refreshReports();
      _showMessage('Noticia eliminada.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildStatusChip({
    required IconData icon,
    required String label,
    required Color color,
    Color textColor = Colors.black,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha((0.15 * 255).round()),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _reports.where((report) => !report.synced).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Data Parser'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.deepPurple.shade900,
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _isConnected ? Colors.green.shade50 : Colors.red.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isConnected ? Icons.wifi : Icons.wifi_off,
                    color: _isConnected ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _isConnected ? 'Online' : 'Offline',
                  style: TextStyle(
                    color: _isConnected ? Colors.green.shade900 : Colors.red.shade900,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 800;

            if (isWide) {
              return _buildWideLayout(pendingCount);
            } else {
              return _buildMobileLayout(pendingCount);
            }
          },
        ),
      ),
    );
  }

  Widget _buildMobileLayout(int pendingCount) {
    return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                fit: FlexFit.loose,
                child: SingleChildScrollView(
                  child: _buildFormSection(pendingCount),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _buildReportsList(),
              ),
            ],
          ),
        );
  }

  Widget _buildWideLayout(int pendingCount) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: SingleChildScrollView(
              child: _buildFormSection(pendingCount),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 1,
            child: _buildReportsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFormSection(int pendingCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.deepPurple.shade600,
                Colors.deepPurple.shade300,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.deepPurple.shade100.withAlpha((0.6 * 255).round()),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Captura tu idea',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Guarda notas, importa noticias y sincroniza cuando estés listo.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatusChip(
                    icon: _isConnected ? Icons.cloud_done : Icons.cloud_off,
                    label: _isConnected ? 'Conectado' : 'Desconectado',
                    color: _isConnected ? Colors.greenAccent.shade700 : Colors.redAccent.shade700,
                  ),
                  _buildStatusChip(
                    icon: Icons.storage,
                    label: '${_reports.length} items',
                    color: Colors.white70,
                    textColor: Colors.white,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: 'Título',
            hintText: 'Ej. Resumen de reporte técnico',
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _summaryController,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Resumen / contenido',
            hintText: 'Describe aquí tu reporte o noticia',
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: _addManualReport,
          icon: const Icon(Icons.save),
          label: const Text('Guardar local'),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _isConnected ? _fetchRemoteReports : null,
          icon: const Icon(Icons.cloud_download),
          label: const Text('Traer noticias'),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _isConnected ? _syncPendingReports : null,
          icon: const Icon(Icons.sync),
          label: const Text('Sincronizar pendientes'),
        ),
        const SizedBox(height: 18),
        RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.deepPurple.shade900,
                  fontWeight: FontWeight.w600,
                ),
            children: [
              TextSpan(text: 'Registros locales: ${_reports.length}'),
              const TextSpan(text: '  •  '),
              TextSpan(text: 'Pendientes: $pendingCount'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReportsList() {
    return _loading
        ? const Center(child: CircularProgressIndicator())
        : _reports.isEmpty
            ? const Center(
                child: Text(
                  'No hay datos guardados.',
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
              )
            : ListView.builder(
                itemCount: _reports.length,
                itemBuilder: (context, index) {
                  final report = _reports[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      title: Text(
                        report.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          report.summary,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                report.synced ? Icons.check_circle : Icons.schedule,
                                color: report.synced ? Colors.green : Colors.orange,
                                size: 24,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                report.synced ? 'Sincronizado' : 'Pendiente',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: report.synced ? Colors.green.shade700 : Colors.orange.shade700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            color: Colors.red.shade400,
                            onPressed: () => _deleteReport(report),
                            tooltip: 'Eliminar',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
  }
}

