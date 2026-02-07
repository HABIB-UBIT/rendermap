import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/map_screen.dart';

void main() {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  
  runApp(const LocalEventsApp());
}

class LocalEventsApp extends StatelessWidget {
  const LocalEventsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Local Events',
      debugShowCheckedModeBanner: false,
      
      theme: ThemeData(
        // CUSTOMIZE YOUR APP COLORS HERE
        // This makes it easy to change the entire app's look
        
        primaryColor: const Color(0xFFFF5252), // Red from your screenshot
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF5252),
          brightness: Brightness.light,
        ),
        
        scaffoldBackgroundColor: Colors.white,
        
        // App bar theme
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black87),
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        
        // Use Material 3 design
        useMaterial3: true,
        
        // Font family (you can change this)
        fontFamily: 'SF Pro Text', // iOS-like font, fallback to system font
      ),
      
      home: const MapScreen(),
    );
  }
}