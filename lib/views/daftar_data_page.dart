import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../style.dart';
import '../models/problem_framing_model.dart';
import '../viewmodels/daftar_data_viewmodel.dart';
import 'dashboard_page.dart';
import 'problem_framing_page.dart';
import 'file_upload_page.dart';
import '../widgets/app_sidebar.dart';

class DaftarDataPage extends StatefulWidget {
  const DaftarDataPage({super.key});

  @override
  State<DaftarDataPage> createState() => _DaftarDataPageState();
}

class _DaftarDataPageState extends State<DaftarDataPage> {
  final DaftarDataViewModel _viewModel = DaftarDataViewModel();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // Load data from Django Backend when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchData();
    });
  }

  void _showDetailModal(ProblemFramingData data) {
    final isMobile = MediaQuery.sizeOf(context).width < 768;

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 40,
            vertical: isMobile ? 24 : 40,
          ),
          child: Container(
            width: isMobile ? double.infinity : 600, // max-width
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 20 : 40,
              vertical: isMobile ? 20 : 30,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Detail Problem Framing',
                        style: GoogleFonts.montserrat(
                          fontSize: isMobile ? 18 : 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkText,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF888888)),
                      onPressed: () => Navigator.of(context).pop(),
                      splashRadius: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDetailItem('Nama Sistem', data.namaSistem),
                        _buildDetailItem('Deskripsi Masalah', data.deskripsi),
                        ...data.detail.entries.map((entry) => 
                           _buildDetailItem(entry.key, entry.value.toString())
                        ),
                        _buildDetailItem('Tanggal Dibuat', data.tanggal),
                      ],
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

  Widget _buildDetailItem(String title, String content) {
    return Container(
      padding: const EdgeInsets.only(bottom: 10, top: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.montserrat(
              color: AppColors.primaryPink,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            content,
            style: GoogleFonts.montserrat(
              color: const Color(0xFF444444),
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar({bool forDrawer = false}) {
    return AppSidebar(
      activeMenu: 'Daftar Data',
      onDashboardTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const DashboardPage()));
      },
      onDaftarDataTap: () {
        if (forDrawer) Navigator.pop(context);
      },
      onLocalStorageTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacementNamed(context, '/local-storage');
      },
      onFileUploadTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const FileUploadPage()));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 768;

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
                    'Daftar Data',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                      fontSize: 18,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Topbar Breadcrumb (desktop only)
                    if (!isMobile)
                      Container(
                        padding: const EdgeInsets.fromLTRB(50, 40, 50, 20),
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.montserrat(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF888888),
                            ),
                            children: [
                              const TextSpan(text: 'Dashboard '),
                              const TextSpan(
                                  text: ' / ',
                                  style: TextStyle(color: Color(0xFFCCCCCC))),
                              TextSpan(
                                text: 'Daftar Data Tersimpan',
                                style: GoogleFonts.montserrat(
                                    color: AppColors.primaryPink),
                              ),
                            ],
                          ),
                        ),
                      ),

                    if (_viewModel.errorMessage.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 16.0 : 50.0),
                        child: Text(
                          _viewModel.errorMessage,
                          style: GoogleFonts.montserrat(
                              color: Colors.red, fontWeight: FontWeight.w500),
                        ),
                      ),

                    // Grid / List Display
                    Expanded(
                      child: _viewModel.isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                  color: AppColors.primaryPink))
                          : _viewModel.dataList.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.inbox_outlined,
                                          size: 64, color: Colors.grey[300]),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Belum ada data tersimpan',
                                        style: GoogleFonts.montserrat(
                                          color: AppColors.subtext,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : GridView.builder(
                                  padding: EdgeInsets.all(isMobile ? 16 : 50),
                                  gridDelegate:
                                      SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: isMobile ? 500 : 400,
                                    mainAxisExtent: isMobile ? 160 : 200,
                                    crossAxisSpacing: isMobile ? 16 : 25,
                                    mainAxisSpacing: isMobile ? 16 : 25,
                                  ),
                                  itemCount: _viewModel.dataList.length,
                                  itemBuilder: (context, index) {
                                    final data = _viewModel.dataList[index];
                                    return _buildDataCard(data,
                                        isMobile: isMobile);
                                  },
                                ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDataCard(ProblemFramingData data, {bool isMobile = false}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _showDetailModal(data),
        child: Container(
          padding: EdgeInsets.all(isMobile ? 16 : 25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
            border: const Border(
                left: BorderSide(color: AppColors.primaryPink, width: 5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      data.namaSistem,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        fontSize: isMobile ? 15 : 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                  ),
                  // Tombol EDIT (Ikon Pensil)
                  InkWell(
                    onTap: () {
                      _viewModel.simulateUpdateData(data.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Simulasi Sistem Berhasil Meng-Update (PUT) Data!'),
                          backgroundColor: Colors.blue,
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.0),
                      child: Icon(Icons.edit, size: 20, color: Colors.blue),
                    ),
                  ),
                  // Tombol DELETE (Ikon Tong Sampah)
                  InkWell(
                    onTap: () {
                      _viewModel.deleteData(data.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Data berhasil dihapus dari sistem!'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.only(left: 4.0),
                      child: Icon(Icons.delete, size: 20, color: Colors.red),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Text(
                  data.deskripsi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.montserrat(
                    fontSize: isMobile ? 12 : 14,
                    color: const Color(0xFF666666),
                    height: 1.4,
                  ),
                ),
              ),
              Text(
                data.tanggal,
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  color: const Color(0xFFAAAAAA),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
