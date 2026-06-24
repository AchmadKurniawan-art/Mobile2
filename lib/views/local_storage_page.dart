import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../style.dart';
import '../models/problem_framing_model.dart';
import '../viewmodels/local_storage_viewmodel.dart';
import '../widgets/app_sidebar.dart';
import 'dashboard_page.dart';
import 'daftar_data_page.dart';
import 'file_upload_page.dart';

class LocalStoragePage extends StatefulWidget {
  const LocalStoragePage({super.key});

  @override
  State<LocalStoragePage> createState() => _LocalStoragePageState();
}

class _LocalStoragePageState extends State<LocalStoragePage>
    with SingleTickerProviderStateMixin {
  final LocalStorageViewModel _viewModel = LocalStorageViewModel();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Form controllers untuk INSERT & UPDATE
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _viewModel.fetchData();
      _animController.forward();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _animController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────
  //  DIALOG: INSERT baru
  // ─────────────────────────────────────────────────────────────
  void _showInsertDialog() {
    _nameController.clear();
    _descController.clear();
    _showCrudDialog(
      title: 'Tambah Data Baru (CREATE)',
      titleIcon: Icons.add_circle_outline,
      titleColor: const Color(0xFF2E7D32),
      confirmLabel: 'Simpan ke SQLite',
      confirmColor: const Color(0xFF2E7D32),
      onConfirm: () async {
        if (_formKey.currentState!.validate()) {
          Navigator.of(context).pop();
          await _viewModel.insertData(
            namaSistem: _nameController.text,
            deskripsi: _descController.text,
          );
          _showFeedback(_viewModel.successMessage, isError: false);
        }
      },
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  DIALOG: UPDATE data
  // ─────────────────────────────────────────────────────────────
  void _showUpdateDialog(ProblemFramingData data) {
    _nameController.text = data.namaSistem;
    _descController.text = data.deskripsi;
    _showCrudDialog(
      title: 'Edit Data (UPDATE)',
      titleIcon: Icons.edit_outlined,
      titleColor: Colors.blue.shade700,
      confirmLabel: 'Simpan Perubahan',
      confirmColor: Colors.blue.shade700,
      onConfirm: () async {
        if (_formKey.currentState!.validate()) {
          Navigator.of(context).pop();
          await _viewModel.updateData(
            data.id,
            _nameController.text,
            _descController.text,
          );
          _showFeedback(_viewModel.successMessage, isError: false);
        }
      },
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  DIALOG: KONFIRMASI DELETE
  // ─────────────────────────────────────────────────────────────
  void _showDeleteDialog(ProblemFramingData data) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.delete_forever_outlined,
                    color: Colors.red.shade600, size: 32),
              ),
              const SizedBox(height: 16),
              Text('Hapus Data?',
                  style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.darkText)),
              const SizedBox(height: 8),
              Text(
                'Data "${data.namaSistem}" akan dihapus permanen dari database SQLite.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                    color: const Color(0xFF666666), fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('Batal',
                          style: GoogleFonts.montserrat(
                              color: const Color(0xFF666666))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        await _viewModel.deleteData(data.id);
                        _showFeedback(_viewModel.successMessage, isError: false,
                            color: Colors.red.shade700);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('Hapus',
                          style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  GENERIC CRUD DIALOG (dipakai INSERT & UPDATE)
  // ─────────────────────────────────────────────────────────────
  void _showCrudDialog({
    required String title,
    required IconData titleIcon,
    required Color titleColor,
    required String confirmLabel,
    required Color confirmColor,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(titleIcon, color: titleColor, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(title,
                          style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                              color: AppColors.darkText)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF888888)),
                      onPressed: () => Navigator.of(ctx).pop(),
                      splashRadius: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildFormField(
                  controller: _nameController,
                  label: 'Nama Sistem AI',
                  hint: 'Contoh: Sistem Deteksi Fraud',
                  icon: Icons.memory_outlined,
                ),
                const SizedBox(height: 16),
                _buildFormField(
                  controller: _descController,
                  label: 'Deskripsi Masalah',
                  hint: 'Jelaskan masalah yang ingin diselesaikan...',
                  icon: Icons.description_outlined,
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onConfirm,
                    icon: Icon(titleIcon, size: 18),
                    label: Text(confirmLabel,
                        style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: confirmColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: (v) =>
          (v == null || v.trim().isEmpty) ? '$label tidak boleh kosong' : null,
      style: GoogleFonts.montserrat(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: AppColors.primaryPink),
        labelStyle: GoogleFonts.montserrat(
            fontSize: 13, color: const Color(0xFF666666)),
        hintStyle:
            GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFFBBBBBB)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              BorderSide(color: AppColors.primaryPink, width: 1.5),
        ),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  void _showFeedback(String msg,
      {bool isError = false, Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.montserrat(color: Colors.white)),
      backgroundColor:
          isError ? Colors.red.shade700 : (color ?? const Color(0xFF2E7D32)),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  // ─────────────────────────────────────────────────────────────
  //  SIDEBAR
  // ─────────────────────────────────────────────────────────────
  Widget _buildSidebar({bool forDrawer = false}) {
    return AppSidebar(
      activeMenu: 'Local Storage',
      onDashboardTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const DashboardPage()));
      },
      onDaftarDataTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const DaftarDataPage()));
      },
      onLocalStorageTap: () {
        if (forDrawer) Navigator.pop(context);
        // sudah di halaman ini
      },
      onFileUploadTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const FileUploadPage()));
      },
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────────────────────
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
              ? Drawer(child: SafeArea(child: _buildSidebar(forDrawer: true)))
              : null,
          appBar: isMobile
              ? AppBar(
                  backgroundColor: Colors.white,
                  elevation: 1,
                  leading: IconButton(
                    icon: const Icon(Icons.menu, color: AppColors.darkText),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  title: Text('Local Storage (SQLite)',
                      style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkText,
                          fontSize: 16)),
                )
              : null,
          body: Row(
            children: [
              if (!isMobile) _buildSidebar(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isMobile) _buildTopBar(),
                    Expanded(
                      child: FadeTransition(
                        opacity: _fadeAnim,
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(isMobile ? 16 : 50),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInfoBanner(isMobile),
                              const SizedBox(height: 24),
                              _buildActionRow(isMobile),
                              const SizedBox(height: 28),
                              _buildCrudSection(isMobile),
                            ],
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
      },
    );
  }

  // ─── Top bar breadcrumb (desktop) ──────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(50, 40, 50, 0),
      child: RichText(
        text: TextSpan(
          style: GoogleFonts.montserrat(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF888888)),
          children: [
            const TextSpan(text: 'Dashboard'),
            const TextSpan(
                text: ' / ', style: TextStyle(color: Color(0xFFCCCCCC))),
            TextSpan(
              text: 'Local Storage (SQLite)',
              style: GoogleFonts.montserrat(color: AppColors.primaryPink),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Info banner teori ─────────────────────────────────────────────────
  Widget _buildInfoBanner(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryPink.withOpacity(0.08),
            Colors.purple.withOpacity(0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppColors.primaryPink.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryPink.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.storage_outlined,
                    color: AppColors.primaryPink, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Persistence Storage — SQLite (sqflite)',
                  style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 14 : 16,
                      color: AppColors.darkText),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Halaman ini mendemonstrasikan penggunaan SQLite melalui package sqflite '
            'sebagai Persistence Storage — data tetap tersimpan meskipun aplikasi ditutup. '
            'Berbeda dengan SharedPreferences (key-value), SQLite menyimpan data dalam bentuk tabel '
            'dan mendukung operasi CRUD lengkap.',
            style: GoogleFonts.montserrat(
                fontSize: isMobile ? 12 : 13,
                color: const Color(0xFF555555),
                height: 1.6),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip('CREATE', Icons.add_circle_outline, const Color(0xFF2E7D32)),
              _chip('READ', Icons.search, Colors.blue.shade700),
              _chip('UPDATE', Icons.edit_outlined, Colors.orange.shade700),
              _chip('DELETE', Icons.delete_outline, Colors.red.shade600),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: GoogleFonts.montserrat(
                  fontSize: 12, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  // ─── Baris tombol aksi ─────────────────────────────────────────────────
  Widget _buildActionRow(bool isMobile) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        // Tombol CREATE
        _actionButton(
          label: 'Tambah Data',
          icon: Icons.add_circle_outline,
          color: const Color(0xFF2E7D32),
          onTap: _showInsertDialog,
        ),
        // Tombol SEED (isi data contoh)
        _actionButton(
          label: 'Isi Data Contoh',
          icon: Icons.auto_awesome_outlined,
          color: Colors.purple.shade600,
          onTap: () async {
            await _viewModel.seedSampleData();
            _showFeedback(_viewModel.successMessage,
                isError: false, color: Colors.purple.shade600);
          },
        ),
        // Tombol REFRESH
        _actionButton(
          label: 'Refresh (READ)',
          icon: Icons.refresh_outlined,
          color: Colors.blue.shade700,
          onTap: () async {
            await _viewModel.fetchData();
            _showFeedback(
                '${_viewModel.dataList.length} data berhasil dibaca dari SQLite 📖',
                color: Colors.blue.shade700);
          },
        ),
      ],
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 8),
              Text(label,
                  style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Section tabel data SQLite ─────────────────────────────────────────
  Widget _buildCrudSection(bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header tabel
          Container(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: Colors.grey.shade100, width: 1.5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.table_chart_outlined,
                    color: AppColors.primaryPink, size: 20),
                const SizedBox(width: 10),
                Text('Tabel: problem_framing (SQLite)',
                    style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.darkText)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryPink.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_viewModel.dataList.length} baris',
                    style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryPink),
                  ),
                ),
              ],
            ),
          ),

          // Status loading / error / kosong / data
          if (_viewModel.isLoading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primaryPink)),
            )
          else if (_viewModel.dataList.isEmpty)
            Padding(
              padding: const EdgeInsets.all(50),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.inbox_outlined,
                        size: 56, color: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    Text('Tabel masih kosong.',
                        style: GoogleFonts.montserrat(
                            color: AppColors.subtext, fontSize: 15)),
                    const SizedBox(height: 6),
                    Text(
                        'Klik "Tambah Data" atau "Isi Data Contoh" untuk memulai.',
                        style: GoogleFonts.montserrat(
                            color: const Color(0xFFBBBBBB),
                            fontSize: 12)),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _viewModel.dataList.length,
              separatorBuilder: (_, __) => const Divider(
                  height: 1, color: Color(0xFFF5F5F5), indent: 24),
              itemBuilder: (context, index) {
                final data = _viewModel.dataList[index];
                return _buildDataRow(data, isMobile);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildDataRow(ProblemFramingData data, bool isMobile) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ID Badge
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryPink.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '#${data.id}',
              style: GoogleFonts.montserrat(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryPink),
            ),
          ),
          const SizedBox(width: 14),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.namaSistem,
                    style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.bold,
                        fontSize: isMobile ? 13 : 15,
                        color: AppColors.darkText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(data.deskripsi,
                    style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: const Color(0xFF777777),
                        height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(data.tanggal,
                    style: GoogleFonts.montserrat(
                        fontSize: 11, color: const Color(0xFFAAAAAA))),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Tombol aksi UPDATE & DELETE
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _iconAction(
                icon: Icons.edit_outlined,
                color: Colors.blue.shade600,
                tooltip: 'Edit (UPDATE)',
                onTap: () => _showUpdateDialog(data),
              ),
              const SizedBox(width: 8),
              _iconAction(
                icon: Icons.delete_outline,
                color: Colors.red.shade600,
                tooltip: 'Hapus (DELETE)',
                onTap: () => _showDeleteDialog(data),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconAction({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}
