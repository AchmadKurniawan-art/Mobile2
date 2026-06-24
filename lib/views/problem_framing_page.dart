import 'dart:ui' show PathMetric;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../style.dart';
import '../viewmodels/problem_framing_viewmodel.dart'; // Import ViewModel
import '../widgets/app_sidebar.dart';

class ProblemFramingPage extends StatefulWidget {
  const ProblemFramingPage({super.key});

  @override
  State<ProblemFramingPage> createState() => _ProblemFramingPageState();
}

class _ProblemFramingPageState extends State<ProblemFramingPage> {
  final _formKey = GlobalKey<FormState>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  // Initialize ViewModel
  late final ProblemFramingViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProblemFramingViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showCustomAlert() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFFFEDED), width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFEDED),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      '!',
                      style: TextStyle(
                        color: Color(0xFFFF1053),
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Peringatan!',
                  style: GoogleFonts.montserrat(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFF1053),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Harap isi data yang diperlukan sebelum melanjutkan.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    color: AppColors.subtext,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF1053),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: Text(
                      'Mengerti',
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Core Routing Validation Logic ---
  void _attemptNextStep() {
    if (_viewModel.validateCurrentStep()) {
      _viewModel.nextStep();
    } else {
      _showCustomAlert();
    }
  }

  void _submit() async {
    if (_viewModel.validateCurrentStep()) {
      // Panggil API POST (saveToServer)
      bool success = await _viewModel.saveToServer();
      
      if (!mounted) return;
      
      if (success) {
        _showSuccessDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan data. Coba lagi.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      _showCustomAlert();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Green checkmark icon
                Container(
                  width: 70,
                  height: 70,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check,
                      color: Color(0xFF4CAF50),
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Berhasil Disimpan!',
                  style: GoogleFonts.montserrat(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Data entry Anda telah berhasil\ndisimpan ke sistem.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    color: AppColors.subtext,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 30),
                // Lihat Daftar Data button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.pushReplacementNamed(context, '/daftar-data');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryPink,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: Text(
                      'Lihat Daftar Data',
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Selesai button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.pushReplacementNamed(context, '/dashboard');
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      side: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    child: Text(
                      'Selesai',
                      style: GoogleFonts.montserrat(
                        color: AppColors.subtext,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSidebar({bool forDrawer = false}) {
    return AppSidebar(
      activeMenu: 'Development Modules',
      onDashboardTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacementNamed(context, '/dashboard');
      },

      onDaftarDataTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacementNamed(context, '/daftar-data');
      },
      onLocalStorageTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacementNamed(context, '/local-storage');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 768;

    // ListenableBuilder automatically rebuilds when _viewModel calls notifyListeners()
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.dashboardBg,
          drawer: isMobile
              ? Drawer(
                  child: SafeArea(child: _buildSidebar(forDrawer: true)),
                )
              : null,
          appBar: isMobile
              ? AppBar(
                  backgroundColor: Colors.white,
                  elevation: 1,
                  leading: IconButton(
                    icon: const Icon(Icons.menu, color: AppColors.darkText),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  title: Text(
                    '01. Problem Framing',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                      fontSize: 16,
                    ),
                  ),
                )
              : null,
          body: Row(
            children: [
              // Desktop Sidebar
              if (!isMobile) _buildSidebar(),

              // Main Content
              Expanded(
                child: Column(
                  children: [
                    // Breadcrumb (desktop only, mobile uses appBar title)
                    if (!isMobile)
                      Container(
                        padding: const EdgeInsets.fromLTRB(50, 40, 50, 20),
                        alignment: Alignment.centerLeft,
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.montserrat(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF888888),
                            ),
                            children: [
                              const TextSpan(text: 'Dashboard '),
                              const TextSpan(text: ' / ', style: TextStyle(color: Color(0xFFCCCCCC))),
                              TextSpan(
                                text: '01. Problem Framing',
                                style: GoogleFonts.montserrat(color: AppColors.primaryPink),
                              ),
                            ],
                          ),
                        ),
                      ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          isMobile ? 16 : 50,
                          isMobile ? 16 : 0,
                          isMobile ? 16 : 50,
                          isMobile ? 16 : 50,
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(isMobile ? 20 : 50),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 30,
                                offset: const Offset(0, 5),
                              ),
                            ],
                            border: Border.all(color: const Color(0xFFF0F0F0)),
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.only(bottom: 20),
                                  decoration: const BoxDecoration(
                                    border: Border(bottom: BorderSide(color: Color(0xFFEBEBEB))),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Problem Framing',
                                        style: GoogleFonts.montserrat(
                                          fontSize: isMobile ? 22 : 28,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.darkText,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Definisikan masalah, tujuan, dan batasan sistem cerdas yang akan dibangun.',
                                        style: GoogleFonts.montserrat(
                                          fontSize: isMobile ? 13 : 16,
                                          color: const Color(0xFF666666),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: isMobile ? 24 : 40),

                                _buildProgressIndicator(isMobile),
                                SizedBox(height: isMobile ? 30 : 50),

                                // Dynamic Form Content injected from ViewModel logic
                                _buildCurrentStepContent(isMobile),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildCurrentStepContent(bool isMobile) {
    switch (_viewModel.currentStep) {
      case 1:
        return _buildStep1(isMobile);
      case 2:
        return _buildStep2(isMobile);
      case 3:
        return _buildStep3(isMobile);
      case 4:
        return _buildStep4(isMobile);
      case 5:
        return _buildStep5(isMobile);
      case 6:
        return _buildStep6(isMobile);
      default:
        return const SizedBox();
    }
  }

  Widget _buildStep1(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader('1. Identifikasi Masalah'),
        
        _buildLabel('Nama sistem / proyek', subText: '(Bisa lebih dari satu)'),
        ..._viewModel.namaSistemControllers.asMap().entries.map((entry) {
          int idx = entry.key;
          return Padding(
            padding: const EdgeInsets.only(bottom: 15.0),
            child: Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    hint: idx == 0 ? 'Contoh: Sistem Cerdas Deteksi Spam Email' : 'Contoh: Nama sistem lainnya',
                    controller: entry.value,
                  ),
                ),
                if (idx > 0) ...[
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: () {
                      _viewModel.removeNamaSistem(idx);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEDED),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.close, color: Color(0xFFFF4444)),
                    ),
                  )
                ]
              ],
            ),
          );
        }),
        _buildDashedButton('+ Tambah Sistem Lagi', () {
          _viewModel.addNamaSistem();
        }),
        const SizedBox(height: 30),

        _buildLabel('Deskripsi masalah'),
        _buildTextField(
          hint: 'Apa yang salah / tidak efisien saat ini?\nContoh: Email spam memenuhi inbox dan mengganggu produktivitas.',
          maxLines: 3,
          controller: _viewModel.deskripsiMasalahController,
        ),
        const SizedBox(height: 30),

        _buildLabel('Siapa yang terdampak?'),
        _buildTextField(
          hint: 'Contoh: Pengguna email kantoran (User/Stakeholder)',
          controller: _viewModel.siapaTerdampakController,
        ),
        const SizedBox(height: 30),

        _buildLabel('Kenapa perlu sistem cerdas?'),
        _buildTextField(
          hint: 'Jelaskan mengapa masalah ini butuh AI, bukan sekadar sistem aplikasi biasa.',
          maxLines: 2,
          controller: _viewModel.alasanCerdasController,
        ),
        const SizedBox(height: 30),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Expanded(child: _buildNavButton('Next Step', isNext: true, onPressed: _attemptNextStep)),
          ],
        ),
      ],
    );
  }

  Widget _buildStep2(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader('2. Tujuan Sistem'),
        
        _buildLabel('Tujuan utama sistem'),
        _buildTextField(
          hint: 'Apa hasil akhir yang ingin dicapai dari penerapan sistem ini?',
          maxLines: 2,
          controller: _viewModel.tujuanUtamaController,
        ),
        const SizedBox(height: 30),

        _buildLabel('Indikator keberhasilan'),
        _buildTextField(
          hint: 'Bagaimana kita tahu sistem ini berhasil? (Misal: Akurasi deteksi > 95%)',
          maxLines: 2,
          controller: _viewModel.indikatorSuksesController,
        ),
        const SizedBox(height: 30),
        
        _buildNavigationButtons(isMobile),
      ],
    );
  }

  Widget _buildStep3(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader('3. Model Input'),
        
        _buildLabel('Data apa yang masuk ke sistem?', subText: '(Bisa lebih dari satu)'),
        ..._viewModel.dataMasukControllers.asMap().entries.map((entry) {
          int idx = entry.key;
          return Padding(
            padding: const EdgeInsets.only(bottom: 15.0),
            child: Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    hint: idx == 0 ? 'Contoh: Teks email (subject + body)' : 'Contoh: Data input lainnya',
                    controller: entry.value,
                  ),
                ),
                if (idx > 0) ...[
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: () {
                      _viewModel.removeDataMasuk(idx);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEDED),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.close, color: Color(0xFFFF4444)),
                    ),
                  )
                ]
              ],
            ),
          );
        }),
        _buildDashedButton('+ Tambah Data Masuk Lagi', () {
          _viewModel.addDataMasuk();
        }),
        const SizedBox(height: 30),

        _buildLabel('Sumbernya dari mana?'),
        _buildTextField(
          hint: 'Contoh: Database email, manual input, sensor, API',
          controller: _viewModel.sumberDataController,
        ),
        const SizedBox(height: 30),

        _buildLabel('Format datanya?', subText: '(Bisa pilih lebih dari satu)'),
        _buildFormatDataCheckboxes(isMobile),
        const SizedBox(height: 30),
        
        _buildNavigationButtons(isMobile),
      ],
    );
  }

  Widget _buildStep4(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader('4. Model Proses'),
        
        _buildLabel('Sistem cerdas jenis apa yang dipakai?', subText: '(Bisa pilih lebih dari satu)'),
        _buildJenisSistemCheckboxes(isMobile),
        const SizedBox(height: 30),

        _buildLabel('Logika / algoritma apa yang digunakan?'),
        _buildTextField(
          hint: 'Contoh: Klasifikasi Naive Bayes',
          controller: _viewModel.algoritmaController,
        ),
        const SizedBox(height: 30),

        _buildLabel('Ada training data? Kalau iya, dari mana?'),
        _buildTextField(
          hint: 'Jelaskan darimana dataset latih didapatkan.',
          maxLines: 2,
          controller: _viewModel.trainingDataController,
        ),
        const SizedBox(height: 30),
        
        _buildNavigationButtons(isMobile),
      ],
    );
  }

  Widget _buildStep5(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader('5. Model Output'),
        
        _buildLabel('Sistem menghasilkan apa?'),
        _buildTextField(
          hint: 'Contoh: Keputusan, rekomendasi, klasifikasi (Label \'Spam\'/\'Bukan\')',
          controller: _viewModel.sistemMenghasilkanController,
        ),
        const SizedBox(height: 30),

        _buildLabel('Output ditampilkan bagaimana?'),
        _buildTextField(
          hint: 'Contoh: Tabel, dashboard analitik, notifikasi peringatan',
          controller: _viewModel.tampilanOutputController,
        ),
        const SizedBox(height: 30),

        _buildLabel('Siapa yang menggunakan output ini?'),
        _buildTextField(
          hint: 'Contoh: Sistem otomatis memblokir email / Pengguna membaca label',
          controller: _viewModel.penggunaOutputController,
        ),
        const SizedBox(height: 30),
        
        _buildNavigationButtons(isMobile),
      ],
    );
  }

  Widget _buildStep6(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader('6. Batasan Sistem'),
        
        _buildLabel('Apa yang tidak bisa dilakukan sistem ini?'),
        _buildTextField(
          hint: 'Contoh: Sistem tidak bisa menerjemahkan bahasa asing pada email.',
          maxLines: 3,
          controller: _viewModel.batasanSistemController,
        ),
        const SizedBox(height: 30),

        _buildLabel('Keterbatasan data, waktu, atau teknologi?'),
        _buildTextField(
          hint: 'Sebutkan kendala teknis yang ada saat pengembangan.',
          maxLines: 3,
          controller: _viewModel.keterbatasanTeknisController,
        ),
        const SizedBox(height: 30),
        
        isMobile
            ? Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: _buildNavButton('Previous', isNext: false, onPressed: _viewModel.prevStep),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryPink,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: Text(
                        'Complete Module',
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(child: _buildNavButton('Previous', isNext: false, onPressed: _viewModel.prevStep)),
                  const SizedBox(width: 20),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryPink,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: Text(
                        'Complete Module',
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ],
    );
  }

  Widget _buildNavigationButtons(bool isMobile) {
    if (isMobile) {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: _buildNavButton('Previous', isNext: false, onPressed: _viewModel.prevStep),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: _buildNavButton('Next Step', isNext: true, onPressed: _attemptNextStep),
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: _buildNavButton('Previous', isNext: false, onPressed: _viewModel.prevStep)),
        const SizedBox(width: 20),
        Expanded(child: _buildNavButton('Next Step', isNext: true, onPressed: _attemptNextStep)),
      ],
    );
  }

  Widget _buildStepHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25.0),
      child: Text(
        title,
        style: GoogleFonts.montserrat(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.primaryPink,
        ),
      ),
    );
  }

  Widget _buildFormatDataCheckboxes(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEBEBEB)),
      ),
      child: Wrap(
        spacing: isMobile ? 10 : 20,
        runSpacing: isMobile ? 8 : 15,
        children: _viewModel.formatDataOptions.map((option) {
          bool isSelected = _viewModel.selectedFormatData.contains(option);
          return SizedBox(
            width: isMobile ? double.infinity : 200,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: isSelected,
                    onChanged: (bool? value) {
                      _viewModel.toggleFormatData(option, value ?? false);
                    },
                    activeColor: AppColors.primaryPink,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    option,
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF444444),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildJenisSistemCheckboxes(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEBEBEB)),
      ),
      child: Wrap(
        spacing: isMobile ? 10 : 20,
        runSpacing: isMobile ? 8 : 15,
        children: _viewModel.jenisSistemOptions.map((option) {
          bool isSelected = _viewModel.selectedJenisSistem.contains(option);
          return SizedBox(
            width: isMobile ? double.infinity : 200,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: isSelected,
                    onChanged: (bool? value) {
                      _viewModel.toggleJenisSistem(option, value ?? false);
                    },
                    activeColor: AppColors.primaryPink,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    option,
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF444444),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNavButton(String text, {required bool isNext, required VoidCallback onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isNext ? AppColors.primaryPink : const Color(0xFFF4F4F4),
        foregroundColor: isNext ? Colors.white : const Color(0xFF666666),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 0,
      ),
      child: Text(
        text,
        style: GoogleFonts.montserrat(
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(bool isMobile) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              height: 8,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF4F4F4),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            FractionallySizedBox(
              widthFactor: _viewModel.currentStep / 6.0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.primaryPink,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        isMobile
            ? Center(
                child: Text(
                  'STEP ${_viewModel.currentStep} / 6',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryPink,
                    letterSpacing: 0.5,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) {
                  bool isActive = (index + 1) == _viewModel.currentStep;
                  return Text(
                    'STEP ${index + 1}',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isActive ? AppColors.primaryPink : const Color(0xFFCCCCCC),
                      letterSpacing: 0.5,
                    ),
                  );
                }),
              ),
      ],
    );
  }

  Widget _buildDashedButton(String text, VoidCallback onPressed) {
    return CustomPaint(
      painter: DashedBorderPainter(
        color: AppColors.primaryPink,
        strokeWidth: 1.5,
        dashWidth: 6,
        dashSpace: 4,
        borderRadius: 8,
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: GoogleFonts.montserrat(
              color: AppColors.primaryPink,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String mainText, {String? subText}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: RichText(
        text: TextSpan(
          style: GoogleFonts.montserrat(
            fontSize: 15,
            color: AppColors.darkText,
          ),
          children: [
            TextSpan(text: mainText, style: const TextStyle(fontWeight: FontWeight.bold)),
            if (subText != null) TextSpan(text: ' $subText', style: const TextStyle(fontWeight: FontWeight.normal)),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({required String hint, int maxLines = 1, TextEditingController? controller}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: GoogleFonts.montserrat(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.montserrat(color: const Color(0xFFAAAAAA), fontSize: 14),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFEBEBEB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFEBEBEB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primaryPink, width: 2),
        ),
      ),
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;
  final double borderRadius;

  DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1,
    this.dashWidth = 5,
    this.dashSpace = 3,
    this.borderRadius = 8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );

    Path path = Path()..addRRect(rrect);

    Path dashPath = Path();
    for (PathMetric measurePath in path.computeMetrics()) {
      double distance = 0;
      while (distance < measurePath.length) {
        dashPath.addPath(
          measurePath.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}