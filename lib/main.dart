import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:iedc_voting_app/services/voting_service.dart';
import 'package:iedc_voting_app/providers/voting_provider.dart';
import 'package:iedc_voting_app/screens/voting_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://rfgptuycvomovlndyxnj.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJmZ3B0dXljdm9tb3ZsbmR5eG5qIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQxNzMzNDIsImV4cCI6MjA3OTc0OTM0Mn0.iuGJmfXBsjlx5X07Oa2rWeXpH9zVVR8nnPC8Ms3jLu8',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VotingProvider()),
      ],
      child: MaterialApp(
        title: 'IEDC ASET Voting',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE94560)),
        ),
        home: const VotingScreen(),
      ),
    );
  }
}
