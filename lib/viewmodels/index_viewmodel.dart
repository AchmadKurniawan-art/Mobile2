import 'package:flutter/material.dart';
import '../models/feature_model.dart';

class IndexViewModel extends ChangeNotifier {
  // === State ===
  List<FeatureModel> _features = [];

  // === Getters ===
  List<FeatureModel> get features => _features;

  // Hero section static content
  String get welcomeLabel => 'WELCOME';
  String get heroTitle => 'INTELLIGENCE\nCREATION.';
  String get heroDescription =>
      'Menyediakan 8 modul lengkap untuk mendokumentasikan seluruh siklus pengembangan model kecerdasan buatan Anda dari awal hingga akhir.';
  String get featuresSectionTitle => '8 Modul Pengembangan';
  String get featuresSectionSubtitle =>
      'Delapan modul utama yang membantu melacak setiap fase dalam siklus ML lifecycle.';

  // === Constructor ===
  IndexViewModel() {
    _loadFeatures();
  }

  /// Memuat data fitur-fitur aplikasi
  void _loadFeatures() {
    _features = [
      FeatureModel(
        id: '01',
        title: 'Problem Framing',
        description:
            'Merekam hasil problem framing dan model sistem cerdas dalam model Input, Proses, Output.',
        icon: Icons.gps_fixed,
      ),
      FeatureModel(
        id: '02',
        title: 'Dataset Definition',
        description:
            'Merekam pendefinisian model dataset yang perlu dibangun.',
        icon: Icons.storage,
      ),
      FeatureModel(
        id: '03',
        title: 'Data Processing',
        description:
            'Merekam aktivitas pemrosesan: univariate, multivariate, rekayasa fitur, penyiapan data, evaluasi, dan test.',
        icon: Icons.show_chart,
      ),
      FeatureModel(
        id: '04',
        title: 'Model Planning',
        description:
            'Merekam perencanaan: model dasar, model cerdas, refinement dan validasi.',
        icon: Icons.account_tree,
      ),
      FeatureModel(
        id: '05',
        title: 'Training & Testing',
        description:
            'Merekam proses training, testing, evaluasi performa dan iterasi.',
        icon: Icons.model_training,
      ),
      FeatureModel(
        id: '06',
        title: 'Model Refining',
        description:
            'Optimasi model untuk peningkatan performa dan efisiensi.',
        icon: Icons.tune,
      ),
      FeatureModel(
        id: '07',
        title: 'Deployment',
        description:
            'Merekam deployment ke production dan monitoring.',
        icon: Icons.cloud_upload,
      ),
      FeatureModel(
        id: '08',
        title: 'Monitoring',
        description:
            'Tracking performa model di production secara berlanjut.',
        icon: Icons.monitor_heart,
      ),
    ];
    notifyListeners();
  }
}
