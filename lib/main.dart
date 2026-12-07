
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle, SystemChrome, SystemUiMode, SystemUiOverlay, SystemUiOverlayStyle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PetroApiApp());
}

class PetroApiApp extends StatelessWidget {
  const PetroApiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PetroAPI Pro | by TANIS',
      theme: PetroTheme.lightTheme,
      home: const PetroSplashScreen(),
    );
  }
}


class PetroSplashScreen extends StatefulWidget {
  const PetroSplashScreen({super.key});

  @override
  State<PetroSplashScreen> createState() => _PetroSplashScreenState();
}

class _PetroSplashScreenState extends State<PetroSplashScreen> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _showSplashThenOpenApp();
  }

  Future<void> _showSplashThenOpenApp() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    if (!mounted) return;

    // Se precarga la imagen antes de iniciar el contador.
    // Esto evita que en algunos celulares la pantalla pase directo al home
    // porque el PNG todavía no terminó de decodificarse.
    await precacheImage(
      const AssetImage(PetroConfig.splashAsset),
      context,
    );

    await Future<void>.delayed(const Duration(milliseconds: 1250));

    if (!mounted) return;

    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: PetroTheme.tanisDark,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => const PetroHomePage(),
        transitionDuration: const Duration(milliseconds: 250),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: _SplashArtwork.backgroundColor,
      body: _SplashArtwork(),
    );
  }
}

class _SplashArtwork extends StatelessWidget {
  const _SplashArtwork();

  static const backgroundColor = Color(0xFF061528);
  static const _aspectRatio = 941 / 1672;
  static const _image = AssetImage(PetroConfig.splashAsset);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hasSideSpace =
            constraints.maxWidth > constraints.maxHeight * _aspectRatio;
        final isLandscape = constraints.maxWidth > constraints.maxHeight;
        final fadeStart = hasSideSpace
            ? Alignment.centerLeft
            : Alignment.topCenter;
        final fadeEnd = hasSideSpace
            ? Alignment.centerRight
            : Alignment.bottomCenter;
        final backdrop = ImageFiltered(
          imageFilter: ui.ImageFilter.blur(
            sigmaX: isLandscape ? 14 : 38,
            sigmaY: isLandscape ? 14 : 38,
            tileMode: TileMode.clamp,
          ),
          child: Image(
            image: _image,
            fit: BoxFit.cover,
            alignment: isLandscape ? Alignment.bottomCenter : Alignment.center,
            opacity: const AlwaysStoppedAnimation(0.42),
            excludeFromSemantics: true,
            errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
          ),
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            if (isLandscape)
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.65, -0.85),
                    radius: 1.2,
                    colors: [Color(0xFF173653), backgroundColor],
                  ),
                ),
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.white],
                    stops: [0.28, 0.94],
                  ).createShader(bounds),
                  child: backdrop,
                ),
              ),
            if (!isLandscape) backdrop,
            Center(
              child: AspectRatio(
                aspectRatio: _aspectRatio,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (bounds) => LinearGradient(
                    begin: fadeStart,
                    end: fadeEnd,
                    colors: const [
                      Colors.transparent,
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: isLandscape
                        ? const [0, 0.11, 0.89, 1]
                        : const [0, 0.055, 0.945, 1],
                  ).createShader(bounds),
                  child: Image(
                    image: _image,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                    semanticLabel: 'PetroAPI Pro. Cargando.',
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Text(
                        'PetroAPI Pro',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class PetroTheme {
  static const tanisDark = Color(0xFF061A3D);
  static const tanisNavy = Color(0xFF08296B);
  static const tanisBlue = Color(0xFF002B7F);
  static const tanisGold = Color(0xFFFFCF00);
  static const tanisBg = Color(0xFFEEF2F6);
  static const ink = Color(0xFF111827);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: tanisBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: tanisBlue,
        primary: tanisDark,
        secondary: tanisGold,
        surface: Colors.white,
      ),
      fontFamily: 'Roboto',
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: tanisGold, width: 2),
        ),
      ),
    );
  }
}

enum InputType { sg, density }

enum CorrectionMode { auto, custom, none }

enum CrudeCode { heavy, medium, light }

class PetroConfig {
  static const double waterDensity60F = 999.016;
  static const double baseTempF = 60.0;
  static const double heavyLimit = 22.0;
  static const double mediumMax = 31.0;
  static const double maxScale = 60.0;

  static const String company = 'Grupo TANIS';
  static const String email = 'tanis.dvc@ttanis.com';
  static const String website = 'www.ttanis.com';
  static const String linkedIn = 'https://www.linkedin.com/company/grupo-tanis/';
  static const String logoAsset = 'assets/images/logo.png';
  static const String splashAsset = 'assets/images/splash.png';

  static const Map<CrudeCode, double> alpha = {
    CrudeCode.heavy: 0.00045,
    CrudeCode.medium: 0.00050,
    CrudeCode.light: 0.00060,
  };

  static const Map<CrudeCode, String> texts = {
    CrudeCode.heavy:
        'Crudo pesado: mayor densidad relativa, menor °API y usualmente mayor viscosidad. Puede requerir calentamiento, dilución, bombeo reforzado o estrategias especiales de manejo y transporte.',
    CrudeCode.medium:
        'Crudo medio: comportamiento intermedio. Normalmente ofrece balance entre movilidad, manejo operativo y rendimiento de refinación, aunque debe confirmarse con viscosidad, agua/sedimento y composición.',
    CrudeCode.light:
        'Crudo ligero: menor densidad relativa y mayor °API. Suele tener mejor movilidad y mayor rendimiento de fracciones ligeras, aunque la calidad final depende de azufre, metales y otros parámetros.',
  };
}

class CrudeClassification {
  const CrudeClassification({
    required this.code,
    required this.label,
    required this.color,
  });

  final CrudeCode code;
  final String label;
  final Color color;
}

class ApiResult {
  const ApiResult({
    required this.id,
    required this.dateIso,
    required this.dateText,
    required this.sampleName,
    required this.operatorName,
    required this.inputType,
    required this.inputValue,
    required this.sgObserved,
    required this.temperatureOriginal,
    required this.temperatureF,
    required this.ctl,
    required this.alpha,
    required this.sg60,
    required this.api60,
    required this.crudeType,
    required this.correctionNote,
  });

  final String id;
  final String dateIso;
  final String dateText;
  final String sampleName;
  final String operatorName;
  final String inputType;
  final double inputValue;
  final double sgObserved;
  final String temperatureOriginal;
  final double temperatureF;
  final double ctl;
  final double alpha;
  final double sg60;
  final double api60;
  final String crudeType;
  final String correctionNote;

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateISO': dateIso,
        'dateText': dateText,
        'sampleName': sampleName,
        'operatorName': operatorName,
        'inputType': inputType,
        'inputValue': inputValue,
        'sgObserved': sgObserved,
        'temperatureOriginal': temperatureOriginal,
        'temperatureF': temperatureF,
        'ctl': ctl,
        'alpha': alpha,
        'sg60': sg60,
        'api60': api60,
        'crudeType': crudeType,
        'correctionNote': correctionNote,
      };

  factory ApiResult.fromJson(Map<String, dynamic> json) {
    double readDouble(String key) => (json[key] as num).toDouble();
    return ApiResult(
      id: json['id'] as String,
      dateIso: json['dateISO'] as String,
      dateText: json['dateText'] as String,
      sampleName: json['sampleName'] as String,
      operatorName: json['operatorName'] as String,
      inputType: json['inputType'] as String,
      inputValue: readDouble('inputValue'),
      sgObserved: readDouble('sgObserved'),
      temperatureOriginal: json['temperatureOriginal'] as String,
      temperatureF: readDouble('temperatureF'),
      ctl: readDouble('ctl'),
      alpha: readDouble('alpha'),
      sg60: readDouble('sg60'),
      api60: readDouble('api60'),
      crudeType: json['crudeType'] as String,
      correctionNote: json['correctionNote'] as String,
    );
  }
}

class PetroCalculator {
  static double cToF(double celsius) => (celsius * 9 / 5) + 32;

  static CrudeClassification classifyApi(double api) {
    if (api < PetroConfig.heavyLimit) {
      return const CrudeClassification(
        code: CrudeCode.heavy,
        label: 'Crudo pesado',
        color: Colors.orange,
      );
    }
    if (api <= PetroConfig.mediumMax) {
      return const CrudeClassification(
        code: CrudeCode.medium,
        label: 'Crudo medio',
        color: Colors.green,
      );
    }
    return const CrudeClassification(
      code: CrudeCode.light,
      label: 'Crudo ligero',
      color: Colors.lightBlue,
    );
  }

  static double estimateAlpha(double apiRaw) {
    final cls = classifyApi(apiRaw).code;
    return PetroConfig.alpha[cls]!;
  }

  static double computeCtl(double alpha, double tempF) {
    final deltaT = tempF - PetroConfig.baseTempF;
    if (alpha <= 0 || deltaT == 0) return 1;
    return math.exp(-alpha * deltaT * (1 + 0.8 * alpha * deltaT));
  }

  static ApiResult calculate({
    required String sampleName,
    required String operatorName,
    required InputType inputType,
    required double inputValue,
    required double observedTemperature,
    required String temperatureUnit,
    required CorrectionMode correctionMode,
    required double customAlpha,
  }) {
    final tempF = temperatureUnit == 'C' ? cToF(observedTemperature) : observedTemperature;
    final tempLabel = '${observedTemperature.toStringAsFixed(1)} °$temperatureUnit';

    final sgObserved = inputType == InputType.density
        ? inputValue / PetroConfig.waterDensity60F
        : inputValue;

    final apiRaw = (141.5 / sgObserved) - 131.5;

    double alpha = 0;
    String correctionNote = 'Sin corrección';

    if (correctionMode == CorrectionMode.auto) {
      alpha = estimateAlpha(apiRaw);
      correctionNote = 'Corrección estimada';
    } else if (correctionMode == CorrectionMode.custom) {
      alpha = customAlpha;
      correctionNote = 'Coeficiente personalizado';
    }

    final ctl = correctionMode == CorrectionMode.none ? 1.0 : computeCtl(alpha, tempF);
    final sg60 = sgObserved / ctl;
    final api60 = (141.5 / sg60) - 131.5;
    final classification = classifyApi(api60);

    final now = DateTime.now();
    return ApiResult(
      id: const Uuid().v4(),
      dateIso: now.toIso8601String(),
      dateText: _formatDateMx(now),
      sampleName: sampleName.trim().isEmpty ? 'Muestra sin nombre' : sampleName.trim(),
      operatorName: operatorName.trim().isEmpty ? 'No especificado' : operatorName.trim(),
      inputType: inputType == InputType.sg ? 'Gravedad específica' : 'Densidad kg/m³',
      inputValue: inputValue,
      sgObserved: sgObserved,
      temperatureOriginal: tempLabel,
      temperatureF: tempF,
      ctl: ctl,
      alpha: alpha,
      sg60: sg60,
      api60: api60,
      crudeType: classification.label,
      correctionNote: correctionNote,
    );
  }

  static String? validate({
    required InputType inputType,
    required String inputValueRaw,
    required String temperatureRaw,
    required CorrectionMode correctionMode,
    required String customAlphaRaw,
  }) {
    final inputValue = double.tryParse(inputValueRaw);
    final temp = double.tryParse(temperatureRaw);
    final customAlpha = double.tryParse(customAlphaRaw);
    final errors = <String>[];

    if (inputValueRaw.trim().isEmpty || inputValue == null || inputValue <= 0) {
      errors.add('Ingresa un valor válido de SG o densidad mayor a cero.');
    }

    if (temperatureRaw.trim().isEmpty || temp == null) {
      errors.add('Ingresa una temperatura observada válida.');
    }

    if (inputValue != null && inputType == InputType.sg && inputValue > 1.3) {
      errors.add('La SG observada parece alta. Si estás capturando kg/m³, cambia el tipo de entrada a densidad.');
    }

    if (inputValue != null &&
        inputType == InputType.density &&
        (inputValue < 500 || inputValue > 1200)) {
      errors.add('La densidad debe estar en un rango razonable para hidrocarburos líquidos, por ejemplo 500 a 1200 kg/m³.');
    }

    if (correctionMode == CorrectionMode.custom &&
        (customAlpha == null || customAlpha < 0 || customAlpha > 0.002)) {
      errors.add('El coeficiente alpha personalizado debe estar entre 0 y 0.002 por °F.');
    }

    return errors.isEmpty ? null : errors.join('\n');
  }

  static String _formatDateMx(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    final hour = value.hour == 0 ? 12 : (value.hour > 12 ? value.hour - 12 : value.hour);
    final ampm = value.hour >= 12 ? 'p.m.' : 'a.m.';
    return '${two(value.day)}/${two(value.month)}/${value.year}, ${two(hour)}:${two(value.minute)}:${two(value.second)} $ampm';
  }
}

class HistoryRepository {
  static const _key = 'apiCalculatorHistory';

  Future<List<ApiResult>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key) ?? '[]';
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) => ApiResult.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> setHistory(List<ApiResult> history) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(history.map((e) => e.toJson()).toList());
    await prefs.setString(_key, payload);
  }

  Future<List<ApiResult>> save(ApiResult result) async {
    final history = await getHistory();
    final updated = [result, ...history].take(100).toList();
    await setHistory(updated);
    return updated;
  }

  Future<List<ApiResult>> delete(String id) async {
    final history = await getHistory();
    final updated = history.where((e) => e.id != id).toList();
    await setHistory(updated);
    return updated;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

class PdfReportService {
  static Future<void> shareSingle(ApiResult item) async {
    final bytes = await _buildSingleReport(item);
    final safeName = _safeFilename(item.sampleName);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'reporte_api_${safeName.isEmpty ? 'muestra' : safeName}.pdf',
    );
  }

  static Future<void> shareHistory(List<ApiResult> history) async {
    if (history.isEmpty) return;
    final bytes = await _buildHistoryReport(history);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'historial_petroapi_pro.pdf',
    );
  }

  static Future<Uint8List> _buildSingleReport(ApiResult item) async {
    final pdf = pw.Document();
    final logo = await _loadLogo();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(42),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _header(
                title: 'Reporte PetroAPI Pro',
                subtitle: 'Resultado corregido a 60 F con correccion termica aproximada.',
                logo: logo,
              ),
              pw.SizedBox(height: 22),
              pw.Text(
                'Muestra: ${item.sampleName}',
                style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 6),
              pw.Text('Fecha: ${item.dateText}', style: const pw.TextStyle(fontSize: 10)),
              pw.Text('Responsable / area: ${item.operatorName}', style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: ['Campo', 'Valor'],
                data: [
                  ['Tipo de entrada', item.inputType],
                  ['Valor capturado', item.inputValue.toString()],
                  ['SG observada', item.sgObserved.toStringAsFixed(5)],
                  ['Temperatura observada', item.temperatureOriginal.replaceAll('°', '')],
                  ['Temperatura equivalente', '${item.temperatureF.toStringAsFixed(2)} F'],
                  ['CTL aproximado', item.ctl.toStringAsFixed(6)],
                  ['Coeficiente alpha usado', item.alpha > 0 ? '${item.alpha.toStringAsFixed(6)} por F' : 'No aplicado'],
                  ['SG a 60 F', item.sg60.toStringAsFixed(5)],
                  ['Grados API a 60 F', '${item.api60.toStringAsFixed(2)} API'],
                  ['Tipo de crudo', item.crudeType],
                  ['Metodo de correccion', item.correctionNote],
                ],
                headerStyle: pw.TextStyle(
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
                headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF061A3D)),
                cellStyle: const pw.TextStyle(fontSize: 9),
                cellPadding: const pw.EdgeInsets.all(7),
                border: pw.TableBorder.all(color: PdfColors.grey400),
              ),
              pw.SizedBox(height: 22),
              pw.Text(
                'Nota metodologica',
                style: pw.TextStyle(
                  color: const PdfColor.fromInt(0xFF061A3D),
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 11,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'El calculo de API se basa en la relacion API = 141.5 / SG60 - 131.5. ASTM D287 establece la referencia de 60 F y la correccion oficial debe realizarse con ASTM D1250 / API MPMS 11.1. Este reporte usa una correccion termica aproximada y no sustituye tablas oficiales, equipo calibrado ni procedimientos de custodia.',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.blueGrey700),
              ),
              pw.Spacer(),
              _contactBox(),
              pw.SizedBox(height: 12),
              pw.Divider(color: const PdfColor.fromInt(0xFF061A3D)),
              pw.Text(
                'Documento generado automaticamente por PetroAPI Pro by TANIS.',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.blueGrey500),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static Future<Uint8List> _buildHistoryReport(List<ApiResult> history) async {
    final pdf = pw.Document();
    final logo = await _loadLogo();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(36),
        header: (_) => _header(
          title: 'Historial de calculos API',
          subtitle: '${PetroConfig.company} | ${PetroConfig.email} | ${PetroConfig.website}',
          logo: logo,
        ),
        footer: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Divider(color: const PdfColor.fromInt(0xFF061A3D)),
            pw.Text(
              'Contacto: ${PetroConfig.email} | ${PetroConfig.website} | ${PetroConfig.linkedIn}',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.blueGrey500),
            ),
          ],
        ),
        build: (_) => [
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Fecha', 'Muestra', 'SG60', 'Temp.', 'API', 'Tipo de crudo'],
            data: history
                .map(
                  (item) => [
                    item.dateText,
                    item.sampleName,
                    item.sg60.toStringAsFixed(4),
                    item.temperatureOriginal.replaceAll('°', ''),
                    item.api60.toStringAsFixed(1),
                    item.crudeType,
                  ],
                )
                .toList(),
            headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 8),
            headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF061A3D)),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellPadding: const pw.EdgeInsets.all(5),
            oddRowDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF8FAFC)),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  static Future<pw.MemoryImage?> _loadLogo() async {
    try {
      final data = await rootBundle.load(PetroConfig.logoAsset);
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  static pw.Widget _header({
    required String title,
    required String subtitle,
    required pw.MemoryImage? logo,
  }) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(18),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFF061A3D),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 150,
            height: 64,
            child: logo == null
                ? pw.Center(
                    child: pw.Text(
                      'Grupo TANIS',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  )
                : pw.Image(logo, fit: pw.BoxFit.contain),
          ),
          pw.SizedBox(width: 18),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  title,
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  subtitle,
                  style: const pw.TextStyle(color: PdfColors.blueGrey100, fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _contactBox() {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFFF7FAFF),
        border: pw.Border.all(color: const PdfColor.fromInt(0xFFD2DBE8)),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            PetroConfig.company,
            style: pw.TextStyle(
              color: const PdfColor.fromInt(0xFF061A3D),
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Correo: ${PetroConfig.email}', style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.blueGrey700)),
          pw.Text('Sitio web: ${PetroConfig.website}', style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.blueGrey700)),
          pw.Text('LinkedIn: ${PetroConfig.linkedIn}', style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.blueGrey700)),
        ],
      ),
    );
  }

  static String _safeFilename(String value) {
    return value
        .replaceAll(RegExp(r'[^a-zA-Z0-9áéíóúÁÉÍÓÚñÑüÜ\-_ ]'), '')
        .replaceAll(RegExp(r'\s+'), '_');
  }
}

class PetroHomePage extends StatefulWidget {
  const PetroHomePage({super.key});

  @override
  State<PetroHomePage> createState() => _PetroHomePageState();
}

class _PetroHomePageState extends State<PetroHomePage> {
  final _historyRepo = HistoryRepository();
  final _sampleController = TextEditingController();
  final _operatorController = TextEditingController();
  final _valueController = TextEditingController();
  final _tempController = TextEditingController();
  final _alphaController = TextEditingController(text: '0.00050');

  InputType _inputType = InputType.sg;
  CorrectionMode _correctionMode = CorrectionMode.auto;
  String _temperatureUnit = 'C';
  int _tabIndex = 0;
  String? _errorText;
  ApiResult? _lastResult;
  List<ApiResult> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _valueController.addListener(_validate);
    _tempController.addListener(_validate);
    _alphaController.addListener(_validate);
  }

  @override
  void dispose() {
    _sampleController.dispose();
    _operatorController.dispose();
    _valueController.dispose();
    _tempController.dispose();
    _alphaController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final data = await _historyRepo.getHistory();
    if (mounted) setState(() => _history = data);
  }

  void _validate() {
    final error = PetroCalculator.validate(
      inputType: _inputType,
      inputValueRaw: _valueController.text,
      temperatureRaw: _tempController.text,
      correctionMode: _correctionMode,
      customAlphaRaw: _alphaController.text,
    );
    if (error != _errorText && mounted) setState(() => _errorText = error);
  }

  void _setInputType(InputType value) {
    setState(() {
      _inputType = value;
      _valueController.clear();
      _lastResult = null;
    });
    _validate();
  }

  void _calculate() {
    _validate();
    if (_errorText != null) return;

    final result = PetroCalculator.calculate(
      sampleName: _sampleController.text,
      operatorName: _operatorController.text,
      inputType: _inputType,
      inputValue: double.parse(_valueController.text),
      observedTemperature: double.parse(_tempController.text),
      temperatureUnit: _temperatureUnit,
      correctionMode: _correctionMode,
      customAlpha: double.tryParse(_alphaController.text) ?? 0,
    );

    setState(() => _lastResult = result);
  }

  void _reset() {
    _sampleController.clear();
    _operatorController.clear();
    _valueController.clear();
    _tempController.clear();
    _alphaController.text = '0.00050';
    setState(() {
      _temperatureUnit = 'C';
      _correctionMode = CorrectionMode.auto;
      _lastResult = null;
    });
    _validate();
  }

  Future<void> _saveToHistory() async {
    if (_lastResult == null) return;
    final updated = await _historyRepo.save(_lastResult!);
    setState(() => _history = updated);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registro guardado en historial.')),
      );
    }
  }

  Future<void> _deleteHistoryItem(String id) async {
    final updated = await _historyRepo.delete(id);
    setState(() => _history = updated);
  }

  Future<void> _clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Borrar historial'),
        content: const Text('¿Deseas borrar todo el historial?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Borrar')),
        ],
      ),
    );
    if (confirm != true) return;
    await _historyRepo.clear();
    setState(() => _history = []);
  }

  void _showHelp() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => const HelpSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _CalculatorScreen(
        sampleController: _sampleController,
        operatorController: _operatorController,
        valueController: _valueController,
        tempController: _tempController,
        alphaController: _alphaController,
        inputType: _inputType,
        correctionMode: _correctionMode,
        temperatureUnit: _temperatureUnit,
        errorText: _errorText,
        lastResult: _lastResult,
        onInputTypeChanged: _setInputType,
        onCorrectionModeChanged: (value) {
          setState(() {
            _correctionMode = value;
            if (value != CorrectionMode.custom) _alphaController.text = '0.00050';
          });
          _validate();
        },
        onTemperatureUnitChanged: (value) => setState(() => _temperatureUnit = value),
        onCalculate: _calculate,
        onReset: _reset,
        onSave: _saveToHistory,
        onExport: () async {
          if (_lastResult == null) return;
          await PdfReportService.shareSingle(_lastResult!);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PDF generado. Elige dónde guardarlo o compartirlo.')),
          );
        },
        onHelp: _showHelp,
      ),
      _HistoryScreen(
        history: _history,
        onExportHistory: () async {
          await PdfReportService.shareHistory(_history);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Historial PDF generado. Elige dónde guardarlo o compartirlo.')),
          );
        },
        onDelete: _deleteHistoryItem,
        onClear: _clearHistory,
        onExportItem: (item) async {
          await PdfReportService.shareSingle(item);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PDF generado. Elige dónde guardarlo o compartirlo.')),
          );
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: pages[_tabIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        backgroundColor: Colors.white,
        indicatorColor: PetroTheme.tanisGold.withOpacity(.28),
        onDestinationSelected: (index) {
          setState(() => _tabIndex = index);
          if (index == 1) _loadHistory();
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'Historial'),
        ],
      ),
    );
  }
}

class _CalculatorScreen extends StatelessWidget {
  const _CalculatorScreen({
    required this.sampleController,
    required this.operatorController,
    required this.valueController,
    required this.tempController,
    required this.alphaController,
    required this.inputType,
    required this.correctionMode,
    required this.temperatureUnit,
    required this.errorText,
    required this.lastResult,
    required this.onInputTypeChanged,
    required this.onCorrectionModeChanged,
    required this.onTemperatureUnitChanged,
    required this.onCalculate,
    required this.onReset,
    required this.onSave,
    required this.onExport,
    required this.onHelp,
  });

  final TextEditingController sampleController;
  final TextEditingController operatorController;
  final TextEditingController valueController;
  final TextEditingController tempController;
  final TextEditingController alphaController;
  final InputType inputType;
  final CorrectionMode correctionMode;
  final String temperatureUnit;
  final String? errorText;
  final ApiResult? lastResult;
  final ValueChanged<InputType> onInputTypeChanged;
  final ValueChanged<CorrectionMode> onCorrectionModeChanged;
  final ValueChanged<String> onTemperatureUnitChanged;
  final VoidCallback onCalculate;
  final VoidCallback onReset;
  final VoidCallback onSave;
  final VoidCallback onExport;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        _HeroCard(onHelp: onHelp),
        const SizedBox(height: 16),
        _FormCard(
          sampleController: sampleController,
          operatorController: operatorController,
          valueController: valueController,
          tempController: tempController,
          alphaController: alphaController,
          inputType: inputType,
          correctionMode: correctionMode,
          temperatureUnit: temperatureUnit,
          errorText: errorText,
          onInputTypeChanged: onInputTypeChanged,
          onCorrectionModeChanged: onCorrectionModeChanged,
          onTemperatureUnitChanged: onTemperatureUnitChanged,
          onCalculate: onCalculate,
          onReset: onReset,
        ),
        if (lastResult != null) ...[
          const SizedBox(height: 16),
          _ResultCard(result: lastResult!, onSave: onSave, onExport: onExport),
        ],
        const SizedBox(height: 16),
        const _TechnicalNote(),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onHelp});

  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: PetroTheme.tanisDark,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: PetroTheme.tanisDark.withOpacity(.25),
            blurRadius: 26,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(child: _LogoMark()),
              const SizedBox(width: 12),
              IconButton.filledTonal(
                onPressed: onHelp,
                icon: const Icon(Icons.info_outline),
                color: Colors.white,
                style: IconButton.styleFrom(backgroundColor: Colors.white.withOpacity(.12)),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'PetroAPI Pro',
            style: TextStyle(color: Colors.white, fontSize: 34, height: 1, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          const Text(
            'by TANIS',
            style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 2),
          ),
          const SizedBox(height: 18),
          Text(
            'Calculadora técnica para estimar °API corregidos a 60 °F mediante corrección térmica aproximada.',
            style: TextStyle(color: Colors.white.withOpacity(.86), fontSize: 15, height: 1.45, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.10),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(.16)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Grupo TANIS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                SizedBox(height: 4),
                Text('tanis.dvc@ttanis.com', style: TextStyle(color: Color(0xFFE2E8F0), fontWeight: FontWeight.w700)),
                Text('www.ttanis.com', style: TextStyle(color: Color(0xFFE2E8F0), fontWeight: FontWeight.w700)),
                Text('linkedin.com/company/grupo-tanis', style: TextStyle(color: Color(0xFFE2E8F0), fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();

  // Coordinates in the 1920 × 1080 transparent logo asset.
  static const _artBounds = Rect.fromLTRB(114, 240, 1803, 830);
  static const _symbolBounds = Rect.fromLTRB(114, 240, 690, 830);
  static const _nameBounds = Rect.fromLTRB(690, 410, 1803, 650);
  static const _smallTextBounds = [
    Rect.fromLTRB(690, 240, 1803, 410),
    Rect.fromLTRB(690, 650, 1803, 830),
  ];

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      PetroConfig.logoAsset,
      width: 1920,
      height: 1080,
      excludeFromSemantics: true,
    );

    return Semantics(
      image: true,
      label: 'Grupo TANIS. Altas Soluciones para la industria.',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 278),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: _artBounds.width,
            height: _artBounds.height,
            child: Stack(
              children: [
                Positioned(
                  left: -_artBounds.left,
                  top: -_artBounds.top,
                  child: Stack(
                    children: [
                      ClipPath(
                        clipper: const _LogoRegions([_symbolBounds]),
                        child: logo,
                      ),
                      ClipPath(
                        clipper: const _LogoRegions([_nameBounds]),
                        child: ColorFiltered(
                          colorFilter: const ColorFilter.mode(
                            PetroTheme.tanisGold,
                            BlendMode.srcIn,
                          ),
                          child: logo,
                        ),
                      ),
                      ClipPath(
                        clipper: const _LogoRegions(_smallTextBounds),
                        child: ColorFiltered(
                          colorFilter: const ColorFilter.mode(
                            Color(0xFFF1F5F9),
                            BlendMode.srcIn,
                          ),
                          child: logo,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoRegions extends CustomClipper<Path> {
  const _LogoRegions(this.bounds);

  final List<Rect> bounds;

  @override
  Path getClip(Size size) {
    final clip = Path();
    for (final region in bounds) {
      clip.addRect(region);
    }
    return clip;
  }

  @override
  bool shouldReclip(_LogoRegions oldClipper) => bounds != oldClipper.bounds;
}

class _FormCard extends StatelessWidget {
  const _FormCard({
    required this.sampleController,
    required this.operatorController,
    required this.valueController,
    required this.tempController,
    required this.alphaController,
    required this.inputType,
    required this.correctionMode,
    required this.temperatureUnit,
    required this.errorText,
    required this.onInputTypeChanged,
    required this.onCorrectionModeChanged,
    required this.onTemperatureUnitChanged,
    required this.onCalculate,
    required this.onReset,
  });

  final TextEditingController sampleController;
  final TextEditingController operatorController;
  final TextEditingController valueController;
  final TextEditingController tempController;
  final TextEditingController alphaController;
  final InputType inputType;
  final CorrectionMode correctionMode;
  final String temperatureUnit;
  final String? errorText;
  final ValueChanged<InputType> onInputTypeChanged;
  final ValueChanged<CorrectionMode> onCorrectionModeChanged;
  final ValueChanged<String> onTemperatureUnitChanged;
  final VoidCallback onCalculate;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final inputLabel = inputType == InputType.sg ? 'SG observada' : 'Densidad observada kg/m³';
    final hint = inputType == InputType.sg ? 'Ej. 0.850' : 'Ej. 850.5';

    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Datos de entrada', subtitle: 'Captura la información de la muestra y medición observada.'),
          const SizedBox(height: 16),
          TextField(
            controller: sampleController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Nombre de muestra', hintText: 'Ej. Muestra tanque 01'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: operatorController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Responsable / área', hintText: 'Ej. Laboratorio / Operaciones'),
          ),
          const SizedBox(height: 16),
          SegmentedButton<InputType>(
            selected: {inputType},
            onSelectionChanged: (value) => onInputTypeChanged(value.first),
            segments: const [
              ButtonSegment(value: InputType.sg, label: Text('SG'), icon: Icon(Icons.opacity)),
              ButtonSegment(value: InputType.density, label: Text('kg/m³'), icon: Icon(Icons.scale)),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: valueController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: inputLabel, hintText: hint),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: tempController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: const InputDecoration(labelText: 'Temperatura observada', hintText: 'Ej. 25'),
                  onSubmitted: (_) => onCalculate(),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 96,
                child: DropdownButtonFormField<String>(
                  value: temperatureUnit,
                  decoration: const InputDecoration(labelText: 'Unidad'),
                  items: const [
                    DropdownMenuItem(value: 'C', child: Text('°C')),
                    DropdownMenuItem(value: 'F', child: Text('°F')),
                  ],
                  onChanged: (v) => onTemperatureUnitChanged(v ?? 'C'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<CorrectionMode>(
            value: correctionMode,
            decoration: const InputDecoration(labelText: 'Modo de corrección térmica'),
            items: const [
              DropdownMenuItem(value: CorrectionMode.auto, child: Text('Estimada por tipo de crudo')),
              DropdownMenuItem(value: CorrectionMode.custom, child: Text('Coeficiente personalizado')),
              DropdownMenuItem(value: CorrectionMode.none, child: Text('Sin corrección térmica')),
            ],
            onChanged: (v) => onCorrectionModeChanged(v ?? CorrectionMode.auto),
          ),
          if (correctionMode == CorrectionMode.custom) ...[
            const SizedBox(height: 12),
            TextField(
              controller: alphaController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'alpha por °F', hintText: 'Ej. 0.00050'),
            ),
          ],
          if (errorText != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                border: Border.all(color: const Color(0xFFFECACA)),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(errorText!, style: const TextStyle(color: Color(0xFFB91C1C), fontWeight: FontWeight.w700, height: 1.35)),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: errorText == null ? onCalculate : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: PetroTheme.tanisDark,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: const Text('Calcular °API', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onReset,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: const Text('Limpiar', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.onSave, required this.onExport});

  final ApiResult result;
  final VoidCallback onSave;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    final classification = PetroCalculator.classifyApi(result.api60);
    final percentage = (result.api60 / PetroConfig.maxScale).clamp(0.0, 1.0);

    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Resultado', subtitle: 'Resultado normalizado a 60 °F.'),
          const SizedBox(height: 18),
          Center(
            child: Column(
              children: [
                Text(
                  result.api60.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w900, color: PetroTheme.tanisDark, height: 1),
                ),
                const Text('°API a 60 °F', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF475569))),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: classification.color, borderRadius: BorderRadius.circular(999)),
                  child: Text(classification.label.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: .8)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: const LinearGradient(colors: [Colors.orange, Colors.green, Colors.lightBlue]),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) => Padding(
                  padding: EdgeInsets.only(left: math.max(0, constraints.maxWidth * percentage - 8)),
                  child: Container(
                    width: 16,
                    height: 28,
                    decoration: BoxDecoration(
                      color: PetroTheme.tanisDark,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _MetricChip(label: 'SG60', value: result.sg60.toStringAsFixed(4)),
              _MetricChip(label: 'Temperatura', value: result.temperatureOriginal),
              _MetricChip(label: 'CTL', value: result.ctl.toStringAsFixed(5)),
              _MetricChip(label: 'alpha', value: result.alpha > 0 ? result.alpha.toStringAsFixed(5) : '-'),
              _MetricChip(label: 'Método', value: result.correctionNote),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(18),
              border: Border(left: BorderSide(color: classification.color, width: 5)),
            ),
            child: Text(PetroConfig.texts[classification.code]!, style: const TextStyle(height: 1.45, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onSave,
                  icon: const Icon(Icons.save_alt),
                  label: const Text('Guardar'),
                  style: FilledButton.styleFrom(backgroundColor: PetroTheme.tanisBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onExport,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Guardar PDF'),
                  style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryScreen extends StatelessWidget {
  const _HistoryScreen({
    required this.history,
    required this.onExportHistory,
    required this.onDelete,
    required this.onClear,
    required this.onExportItem,
  });

  final List<ApiResult> history;
  final VoidCallback onExportHistory;
  final ValueChanged<String> onDelete;
  final ValueChanged<ApiResult> onExportItem;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        _WhiteCard(
          child: Row(
            children: [
              const Expanded(
                child: _SectionTitle(
                  title: 'Historial de cálculos',
                  subtitle: 'Registros almacenados localmente en el dispositivo.',
                ),
              ),
              IconButton(
                onPressed: history.isEmpty ? null : onExportHistory,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                tooltip: 'Exportar historial',
              ),
              IconButton(
                onPressed: history.isEmpty ? null : onClear,
                icon: const Icon(Icons.delete_sweep_outlined),
                tooltip: 'Borrar historial',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (history.isEmpty)
          const _EmptyHistory()
        else
          ...history.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _HistoryItem(
                item: item,
                onDelete: () => onDelete(item.id),
                onExport: () => onExportItem(item),
              ),
            ),
          ),
      ],
    );
  }
}

class _HistoryItem extends StatelessWidget {
  const _HistoryItem({required this.item, required this.onDelete, required this.onExport});

  final ApiResult item;
  final VoidCallback onDelete;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.sampleName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: PetroTheme.ink)),
          const SizedBox(height: 4),
          Text(item.dateText, style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetricChip(label: 'SG60', value: item.sg60.toStringAsFixed(4)),
              _MetricChip(label: 'Temp.', value: item.temperatureOriginal),
              _MetricChip(label: '°API', value: item.api60.toStringAsFixed(1)),
              _MetricChip(label: 'Tipo', value: item.crudeType),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton.icon(onPressed: onExport, icon: const Icon(Icons.picture_as_pdf_outlined), label: const Text('Guardar PDF')),
              const Spacer(),
              TextButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Eliminar'),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        children: [
          Icon(Icons.history, size: 48, color: Colors.blueGrey.shade300),
          const SizedBox(height: 12),
          const Text('Aún no hay registros guardados.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('Calcula una muestra y presiona “Guardar”.', style: TextStyle(color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 112),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF64748B), letterSpacing: .8)),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: PetroTheme.ink)),
        ],
      ),
    );
  }
}

class _TechnicalNote extends StatelessWidget {
  const _TechnicalNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        border: Border.all(color: const Color(0xFFFDE68A)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Nota técnica: ', style: TextStyle(fontWeight: FontWeight.w900)),
            TextSpan(
              text: 'ASTM D287 trabaja a 60 °F y remite a ASTM D1250/API MPMS 11.1 para la corrección oficial por temperatura. Esta app usa una corrección térmica exponencial aproximada para uso preliminar; para custodia, dictamen o reporte oficial se deben aplicar tablas/algoritmos oficiales vigentes y equipo calibrado.',
            ),
          ],
        ),
        style: TextStyle(color: Color(0xFF92400E), height: 1.45, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class HelpSheet extends StatelessWidget {
  const HelpSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .90,
      minChildSize: .45,
      maxChildSize: .96,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        children: const [
          Text(
            'PetroAPI Pro · by TANIS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: PetroTheme.tanisGold,
              letterSpacing: 2.4,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Ayuda metodológica y alcance operativo',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: PetroTheme.tanisDark,
              height: 1.08,
            ),
          ),
          SizedBox(height: 18),
          _InfoBlock(
            title: 'Propósito de la aplicación',
            body:
                'PetroAPI Pro está diseñada como una herramienta operativa de alta eficiencia para estimar y estandarizar la densidad de hidrocarburos líquidos. En la industria petrolera, el volumen y la densidad de los fluidos dependen directamente de la temperatura; por ello, las mediciones deben normalizarse a una temperatura de referencia de 60 °F (15.56 °C).\n\n'
                'La herramienta toma como base conceptual los lineamientos de ASTM D287 y ASTM D1250 / API MPMS 11.1, incorporando una corrección térmica aproximada para uso operativo rápido.',
            highlighted: true,
          ),
          SizedBox(height: 14),
          _InfoBlock(
            title: 'ASTM D287',
            body:
                'ASTM D287 establece el método de prueba estándar para determinar la gravedad API mediante hidrómetro de vidrio. La lectura directa solo representa una condición estándar cuando el fluido se encuentra a 60 °F. Cuando la medición se obtiene a otra temperatura, se considera una gravedad observada que debe corregirse mediante tablas o algoritmos de medición del petróleo.',
          ),
          SizedBox(height: 14),
          _InfoBlock(
            title: 'ASTM D1250 / API MPMS 11.1',
            body:
                'ASTM D1250 / API MPMS 11.1 constituye la referencia matemática para corregir mediciones observadas a condiciones base. Sus algoritmos oficiales calculan factores de corrección por temperatura y presión, incluyendo procedimientos iterativos, convergencia numérica, compresibilidad y reglas de redondeo/truncamiento aplicables a medición fiscal o comercial.',
          ),
          SizedBox(height: 18),
          _InfoBlock(
            title: 'Modelo simplificado usado por la aplicación',
            body:
                'Para optimizar la velocidad de respuesta y mantener una operación ligera en móvil, PetroAPI Pro no replica el modelo iterativo oficial completo. En su lugar, emplea una corrección térmica exponencial aproximada, asignando un coeficiente de expansión térmica alpha representativo según la clasificación preliminar del fluido.',
            highlighted: true,
          ),
          SizedBox(height: 14),
          _FormulaBox(
            title: 'Factor de corrección por temperatura',
            formula: 'CTL = exp[-alpha * DeltaT * (1 + 0.8 * alpha * DeltaT)]',
          ),
          SizedBox(height: 12),
          _FormulaBox(
            title: 'Ajuste de gravedad específica',
            formula: 'SG60 = SGobs / CTL',
          ),
          SizedBox(height: 12),
          _FormulaBox(
            title: 'Conversión a grados API estándar',
            formula: '°API = 141.5 / SG60 - 131.5',
          ),
          SizedBox(height: 14),
          Text(
            'Donde DeltaT corresponde a la diferencia entre la temperatura observada y la base de 60 °F. Posteriormente, la gravedad específica observada se ajusta con el CTL calculado y el resultado se transforma a grados API estándar.',
            style: TextStyle(
              height: 1.45,
              color: Color(0xFF334155),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 18),
          _InfoBlock(
            title: 'Aplicaciones recomendadas',
            body:
                'El método ofrece un equilibrio práctico entre agilidad operativa y precisión estimada. Es adecuado para monitoreo diario en baterías de separación, estimaciones rápidas de calidad en campo, verificaciones internas de rutina, revisión preliminar de muestras y apoyo operativo antes de validar resultados mediante procedimientos oficiales.',
          ),
          SizedBox(height: 14),
          _WarningBlock(
            title: 'Restricción operativa y legal',
            body:
                'Debido a la naturaleza aproximada del algoritmo y a que no replica las iteraciones oficiales de API MPMS 11.1, los resultados generados por PetroAPI Pro no son válidos para dictámenes periciales, reportes fiscales oficiales, transferencia de custodia, facturación comercial ni determinación de Net Standard Volume.\n\n'
                'Para cuantificación comercial o fiscal, debe utilizarse el código fuente oficial avalado por API, integrado a sistemas de medición electrónica, instrumentación calibrada y procedimientos metrológicos aplicables.',
          ),
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({
    required this.title,
    required this.body,
    this.highlighted = false,
  });

  final String title;
  final String body;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFFF8FAFC) : Colors.white,
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: PetroTheme.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              height: 1.45,
              color: Color(0xFF334155),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _WarningBlock extends StatelessWidget {
  const _WarningBlock({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        border: Border.all(color: const Color(0xFFFECACA)),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF991B1B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              height: 1.45,
              color: Color(0xFF991B1B),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _FormulaBox extends StatelessWidget {
  const _FormulaBox({required this.title, required this.formula});

  final String title;
  final String formula;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: PetroTheme.tanisBlue, letterSpacing: 1.3)),
          const SizedBox(height: 10),
          Text(formula, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: PetroTheme.ink)),
        ],
      ),
    );
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: PetroTheme.ink)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600, height: 1.35)),
      ],
    );
  }
}
