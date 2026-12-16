import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:job_app/core/theme/app_theme.dart';
import 'package:job_app/firebase_options.dart';
import 'package:job_app/providers/appplication_provider.dart';
import 'package:job_app/providers/employer_internship_provider.dart';
import 'package:job_app/providers/internship_post_provider.dart';
import 'package:job_app/providers/student_internship_provider.dart';
import 'package:job_app/screens/auth/login_screen.dart';
import 'package:job_app/screens/main_screen.dart';
import 'package:job_app/providers/bottom_nav_provider.dart';
import 'package:job_app/providers/tab_provider.dart';
import 'package:job_app/providers/app_auth_provider.dart';
import 'package:job_app/screens/auth/complete_profile_setup_screen.dart';
import 'package:job_app/service/application_service.dart';
import 'package:job_app/service/auth_service.dart';
import 'package:job_app/service/drop_box_upload_service.dart';
import 'package:job_app/service/internship_service.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Firebase
  final firebaseAuth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  // Services
  // final driveStorageService = DriveStorageService();
  final authService = AuthService(auth: firebaseAuth, firestore: firestore);
  final dropBoxUploadService = DropBoxUploadService();
  final internshipService = InternshipService(firestore: firestore);
  final applicationService = ApplicationService(firestore: firestore);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BottomNavProvider()),
        ChangeNotifierProvider(create: (_) => TabProvider()),
        ChangeNotifierProvider(
          create: (_) => AppAuthProvider(
            authService: authService,
            dropBoxUploadService: dropBoxUploadService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              InternshipPostProvider(internshipService: internshipService),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              EmployerInternshipProvider(internshipService: internshipService),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              StudentInternshipProvider(internshipService: internshipService),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ApplicationProvider(applicationService: applicationService),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Job App',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: Consumer<AppAuthProvider>(
        builder: (context, provider, child) {
          debugPrint('ROUTING CHECK');
          debugPrint('UID: ${provider.firebaseUser?.uid}');
          debugPrint('Needs Setup: ${provider.needsProfileSetup}');
          debugPrint(
            'SCREEN: ${provider.firebaseUser == null
                ? "LoginScreen"
                : provider.needsProfileSetup
                ? "UploadProfileImageScreen"
                : "MainScreen"}',
          );
          // firebase auth check
          if (!provider.isAuthInitialized || provider.isProfileLoading) {
            return Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          // Not Log in
          if (provider.firebaseUser == null) {
            return LoginScreen();
          }
          // upload profile image requried
          if (provider.needsProfileSetup) {
            return CompleteProfileSetupScreen();
          }

          return MainScreen();
        },
      ),
    );
  }
}
