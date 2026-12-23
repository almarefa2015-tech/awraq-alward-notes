import 'services/interstitial_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'screens/mode_selection_screen.dart';
import 'screens/editor_screen.dart';
import 'screens/tasks_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> _openNoteById(String noteId) async {
  if (noteId.startsWith('task:')) {
    navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => const TasksScreen()),
    );
    return;
  }
  final note = await StorageService.findNoteById(noteId);
  if (note == null) return;
  final updated = await navigatorKey.currentState?.push(
    MaterialPageRoute(builder: (_) => EditorScreen(note: note)),
  );
  if (updated != null) {
    final notes = await StorageService.loadNotes();
    final idx = notes.indexWhere((n) => n.id == updated.id);
    if (idx >= 0) {
      notes[idx] = updated;
      await StorageService.saveNotes(notes);
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  // إعلانات مناسبة لكل العائلة فقط
  await MobileAds.instance.updateRequestConfiguration(
    RequestConfiguration(maxAdContentRating: MaxAdContentRating.g),
  );
  InterstitialService.preload();
  await NotificationService.init(onTap: _openNoteById);
  final launchNoteId = await NotificationService.getLaunchNoteId();
  runApp(AwraqAlwardApp(initialNoteId: launchNoteId));
}

class AwraqAlwardApp extends StatefulWidget {
  final String? initialNoteId;
  const AwraqAlwardApp({super.key, this.initialNoteId});

  @override
  State<AwraqAlwardApp> createState() => _AwraqAlwardAppState();
}

class _AwraqAlwardAppState extends State<AwraqAlwardApp> {
  @override
  void initState() {
    super.initState();
    if (widget.initialNoteId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openNoteById(widget.initialNoteId!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Floral Note',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [Locale('ar', 'EG')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.cairoTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC59B27),
          surface: const Color(0xFFFDF6F0),
        ),
      ),
      home: const ModeSelectionScreen(),
    );
  }
}
