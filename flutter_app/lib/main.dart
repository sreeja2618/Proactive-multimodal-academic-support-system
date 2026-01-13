import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'config/theme.dart';
import 'config/routes.dart';
import 'providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  try {
    print('📂 Loading .env file...');
    await dotenv.load(fileName: '.env');
    print('✅ .env loaded successfully');
  } catch (e) {
    print('⚠️ Warning: Could not load .env file: $e');
    // Initialize with empty map to avoid NotInitializedError
    dotenv.testLoad(fileInput: '');
  }
  
  runApp(const CampusAssistantApp());
}

class CampusAssistantApp extends StatelessWidget {
  const CampusAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return MaterialApp.router(
            title: 'Campus OS',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            routerConfig: AppRouter.router(authProvider),
          );
        },
      ),
    );
  }
}
