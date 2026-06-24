import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'views/index_page.dart';
import 'views/splash_screen.dart';
import 'views/tentang_kami_page.dart';
import 'views/documentation_page.dart'; // Add this line
import 'views/auth_page.dart';
import 'views/dashboard_page.dart';
import 'views/problem_framing_page.dart';
import 'views/daftar_data_page.dart';
import 'views/api_user_page.dart';
import 'views/local_storage_page.dart';
import 'views/file_upload_page.dart';
import 'views/full_features_page.dart';
import 'views/project_list_page.dart';
import 'views/project_detail_page.dart';
import 'viewmodels/api_user_viewmodel.dart';
import 'viewmodels/project_viewmodel.dart';
import 'style.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ApiUserViewModel()),
        ChangeNotifierProvider(create: (_) => ProjectViewModel()),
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
      debugShowCheckedModeBanner: false,
      title: 'Intelligence Creation',
      theme: ThemeData(
        textTheme: GoogleFonts.montserratTextTheme(),
        primaryColor: AppColors.primaryPink,
        scaffoldBackgroundColor: AppColors.bgColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/': (context) => const IndexPage(),
        '/about': (context) => const TentangKamiPage(),
        '/documentation': (context) => const DocumentationPage(), // Add this line
        '/auth': (context) => const AuthPage(),
        '/dashboard': (context) => const DashboardPage(),
        '/problem-framing': (context) => const ProblemFramingPage(),
        '/daftar-data': (context) => const DaftarDataPage(),
        '/api-users': (context) => const ApiUserPage(),
        '/local-storage': (context) => const LocalStoragePage(),
        '/file-upload': (context) => const FileUploadPage(),
        '/full-features': (context) => const FullFeaturesPage(),
        '/projects': (context) => const ProjectListPage(),
        '/project-detail': (context) => const ProjectDetailPage(),
      },
    );
  }
}