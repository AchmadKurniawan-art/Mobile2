import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../style.dart';
import '../models/file_upload_model.dart';
import '../viewmodels/file_upload_viewmodel.dart';
import '../widgets/app_sidebar.dart';
import 'dashboard_page.dart';
import 'daftar_data_page.dart';
import 'local_storage_page.dart';

class FileUploadPage extends StatefulWidget {
  const FileUploadPage({super.key});
  @override
  State<FileUploadPage> createState() => _FileUploadPageState();
}

class _FileUploadPageState extends State<FileUploadPage>
    with SingleTickerProviderStateMixin {
  final FileUploadViewModel _vm = FileUploadViewModel();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _vm.loadFiles();
      _animCtrl.forward();
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.montserrat(color: Colors.white)),
      backgroundColor: color ?? const Color(0xFF2E7D32),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  // ── Konfirmasi hapus satu ──
  void _confirmDelete(FileUploadData f) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
              child: Icon(Icons.delete_forever_outlined, color: Colors.red.shade600, size: 32),
            ),
            const SizedBox(height: 16),
            Text('Hapus File?', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.darkText)),
            const SizedBox(height: 8),
            Text('"${f.fileName}" akan dihapus permanen.', textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(color: const Color(0xFF666666), fontSize: 13, height: 1.5)),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: Text('Batal', style: GoogleFonts.montserrat(color: const Color(0xFF666666))),
              )),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _vm.deleteFile(f.id);
                  _snack(_vm.successMessage, color: Colors.red.shade700);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: Text('Hapus', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
              )),
            ]),
          ]),
        ),
      ),
    );
  }

  // ── Konfirmasi hapus semua ──
  void _confirmDeleteAll() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
              child: Icon(Icons.delete_sweep_outlined, color: Colors.red.shade600, size: 32),
            ),
            const SizedBox(height: 16),
            Text('Hapus Semua File?', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.darkText)),
            const SizedBox(height: 8),
            Text('Semua file (${_vm.fileList.length}) akan dihapus permanen dari penyimpanan lokal.', textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(color: const Color(0xFF666666), fontSize: 13, height: 1.5)),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: Text('Batal', style: GoogleFonts.montserrat(color: const Color(0xFF666666))),
              )),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _vm.deleteAllFiles();
                  _snack(_vm.successMessage, color: Colors.red.shade700);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: Text('Hapus Semua', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
              )),
            ]),
          ]),
        ),
      ),
    );
  }

  // ── Preview gambar ──
  void _showPreview(FileUploadData f) {
    if (!f.isImage) return;
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 500),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
              child: Row(children: [
                Expanded(child: Text(f.fileName, style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.darkText), overflow: TextOverflow.ellipsis)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context), splashRadius: 18),
              ]),
            ),
            Flexible(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
                child: Image.memory(base64Decode(f.base64Data), fit: BoxFit.contain),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildSidebar({bool forDrawer = false}) {
    return AppSidebar(
      activeMenu: 'File Upload',
      onDashboardTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
      },
      onDaftarDataTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DaftarDataPage()));
      },
      onLocalStorageTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LocalStoragePage()));
      },
      onFileUploadTap: () {
        if (forDrawer) Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 768;
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.dashboardBg,
        drawer: isMobile ? Drawer(child: SafeArea(child: _buildSidebar(forDrawer: true))) : null,
        appBar: isMobile
            ? AppBar(
                backgroundColor: Colors.white, elevation: 1,
                leading: IconButton(icon: const Icon(Icons.menu, color: AppColors.darkText), onPressed: () => _scaffoldKey.currentState?.openDrawer()),
                title: Text('File Upload', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: AppColors.darkText, fontSize: 16)),
              )
            : null,
        body: Row(children: [
          if (!isMobile) _buildSidebar(),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (!isMobile) _buildTopBar(),
            Expanded(child: FadeTransition(opacity: _fadeAnim, child: SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 16 : 50),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _buildInfoBanner(isMobile),
                const SizedBox(height: 24),
                _buildUploadButtons(isMobile),
                const SizedBox(height: 28),
                _buildFileList(isMobile),
              ]),
            ))),
          ])),
        ]),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(50, 40, 50, 0),
      child: RichText(text: TextSpan(
        style: GoogleFonts.montserrat(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF888888)),
        children: [
          const TextSpan(text: 'Dashboard'),
          const TextSpan(text: ' / ', style: TextStyle(color: Color(0xFFCCCCCC))),
          TextSpan(text: 'File Upload & Kamera', style: GoogleFonts.montserrat(color: AppColors.primaryPink)),
        ],
      )),
    );
  }

  Widget _buildInfoBanner(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.teal.withOpacity(0.08), Colors.cyan.withOpacity(0.06)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.teal.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.teal.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.cloud_upload_outlined, color: Colors.teal, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text('Upload File & Kamera + Kompresi', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: isMobile ? 14 : 16, color: AppColors.darkText))),
        ]),
        const SizedBox(height: 12),
        Text(
          'Halaman ini mendemonstrasikan fitur upload file dari galeri, pengambilan foto dari kamera dengan kompresi otomatis, '
          'serta penyimpanan ke lokal (SharedPreferences sebagai Base64). File yang diupload dapat di-preview dan dihapus.',
          style: GoogleFonts.montserrat(fontSize: isMobile ? 12 : 13, color: const Color(0xFF555555), height: 1.6),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _chip('Upload File', Icons.upload_file_outlined, Colors.teal),
          _chip('Kamera', Icons.camera_alt_outlined, Colors.indigo),
          _chip('Kompresi', Icons.compress_outlined, Colors.orange.shade700),
          _chip('Hapus', Icons.delete_outline, Colors.red.shade600),
        ]),
      ]),
    );
  }

  Widget _chip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.3))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 5),
        Text(label, style: GoogleFonts.montserrat(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
      ]),
    );
  }

  Widget _buildUploadButtons(bool isMobile) {
    return Wrap(spacing: 12, runSpacing: 12, children: [
      _actionBtn(label: 'Upload dari Galeri', icon: Icons.photo_library_outlined, color: Colors.teal, onTap: () async {
        await _vm.pickFromGallery();
        if (_vm.successMessage.isNotEmpty) _snack(_vm.successMessage, color: Colors.teal);
        if (_vm.errorMessage.isNotEmpty) _snack(_vm.errorMessage, color: Colors.red.shade700);
      }),
      _actionBtn(label: 'Ambil dari Kamera', icon: Icons.camera_alt_outlined, color: Colors.indigo, onTap: () async {
        await _vm.captureFromCamera();
        if (_vm.successMessage.isNotEmpty) _snack(_vm.successMessage, color: Colors.indigo);
        if (_vm.errorMessage.isNotEmpty) _snack(_vm.errorMessage, color: Colors.red.shade700);
      }),
      _actionBtn(label: 'Refresh', icon: Icons.refresh_outlined, color: Colors.blue.shade700, onTap: () async {
        await _vm.loadFiles();
        _snack('${_vm.fileList.length} file ditemukan 📂', color: Colors.blue.shade700);
      }),
      if (_vm.fileList.isNotEmpty)
        _actionBtn(label: 'Hapus Semua', icon: Icons.delete_sweep_outlined, color: Colors.red.shade600, onTap: _confirmDeleteAll),
    ]);
  }

  Widget _actionBtn({required String label, required IconData icon, required Color color, required VoidCallback onTap}) {
    return MouseRegion(cursor: SystemMouseCursors.click, child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 8),
          Text(label, style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        ]),
      ),
    ));
  }

  Widget _buildFileList(bool isMobile) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade100, width: 1.5))),
          child: Row(children: [
            const Icon(Icons.folder_outlined, color: Colors.teal, size: 20),
            const SizedBox(width: 10),
            Text('File Tersimpan (SharedPreferences)', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.darkText)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.teal.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: Text('${_vm.fileList.length} file • ${_vm.totalSizeFormatted}', style: GoogleFonts.montserrat(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.teal)),
            ),
          ]),
        ),
        // Content
        if (_vm.isLoading)
          const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: Colors.teal)))
        else if (_vm.fileList.isEmpty)
          Padding(padding: const EdgeInsets.all(50), child: Center(child: Column(children: [
            Icon(Icons.cloud_upload_outlined, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text('Belum ada file diupload.', style: GoogleFonts.montserrat(color: AppColors.subtext, fontSize: 15)),
            const SizedBox(height: 6),
            Text('Klik "Upload dari Galeri" atau "Ambil dari Kamera" untuk memulai.', style: GoogleFonts.montserrat(color: const Color(0xFFBBBBBB), fontSize: 12)),
          ])))
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _vm.fileList.length,
            separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF5F5F5), indent: 24),
            itemBuilder: (_, i) => _buildFileRow(_vm.fileList[i], isMobile),
          ),
      ]),
    );
  }

  Widget _buildFileRow(FileUploadData f, bool isMobile) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        // Thumbnail / Icon
        GestureDetector(
          onTap: () => _showPreview(f),
          child: Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
            child: f.isImage
                ? ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.memory(base64Decode(f.base64Data), fit: BoxFit.cover, width: 52, height: 52))
                : Icon(_fileIcon(f.fileExtension), color: Colors.teal, size: 26),
          ),
        ),
        const SizedBox(width: 14),
        // Info
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(f.fileName, style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: isMobile ? 13 : 14, color: AppColors.darkText), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Row(children: [
            _infoTag(f.fileTypeLabel),
            const SizedBox(width: 6),
            _infoTag(f.fileSizeFormatted),
            const SizedBox(width: 6),
            _infoTag('.${f.fileExtension}'),
          ]),
          const SizedBox(height: 4),
          Text(f.createdAt, style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFFAAAAAA))),
        ])),
        const SizedBox(width: 12),
        // Actions
        Row(mainAxisSize: MainAxisSize.min, children: [
          if (f.isImage) _iconBtn(icon: Icons.visibility_outlined, color: Colors.teal, tooltip: 'Preview', onTap: () => _showPreview(f)),
          const SizedBox(width: 8),
          _iconBtn(icon: Icons.delete_outline, color: Colors.red.shade600, tooltip: 'Hapus', onTap: () => _confirmDelete(f)),
        ]),
      ]),
    );
  }

  Widget _infoTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: GoogleFonts.montserrat(fontSize: 10, color: const Color(0xFF888888), fontWeight: FontWeight.w600)),
    );
  }

  Widget _iconBtn({required IconData icon, required Color color, required String tooltip, required VoidCallback onTap}) {
    return Tooltip(message: tooltip, child: InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(8),
      child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(8)), child: Icon(icon, size: 18, color: color)),
    ));
  }

  IconData _fileIcon(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf': return Icons.picture_as_pdf_outlined;
      case 'doc': case 'docx': return Icons.description_outlined;
      default: return Icons.insert_drive_file_outlined;
    }
  }
}
