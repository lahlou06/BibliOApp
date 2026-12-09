import 'package:flutter/material.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BibliOApp',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  gradient: AppTheme.goldGradient,
                  borderRadius: BorderRadius.circular(35),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.secondary.withValues(alpha: 0.3),
                      blurRadius: 40,
                      spreadRadius: 5,
                      offset: const Offset(0, 15),
                    ),
                    const BoxShadow(
                      color: Colors.black54,
                      blurRadius: 20,
                      offset: Offset(10, 15),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  size: 85,
                  color: AppTheme.primary,
                ),
              ),

              const SizedBox(height: 40),

              const Text(
                'BibliOApp',
                style: TextStyle(
                  fontSize: 55,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.secondary,
                  letterSpacing: 4,
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'VOTRE BIBLIOTHÈQUE NUMÉRIQUE',
                style: TextStyle(
                  fontSize: 15,
                  color: AppTheme.textColor,
                  letterSpacing: 4,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 30),

              Container(
                width: 100,
                height: 3,
                decoration: const BoxDecoration(
                  gradient: AppTheme.goldGradient,
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Explorez. Découvrez. Lisez.',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white54,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}