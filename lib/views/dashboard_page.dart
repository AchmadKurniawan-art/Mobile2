import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../style.dart';
import '../widgets/app_sidebar.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../models/module_model.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Initialize ViewModel
  late final DashboardViewModel _viewModel;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _viewModel = DashboardViewModel();
  }

  Widget _buildSidebar({bool forDrawer = false}) {
    return AppSidebar(
      activeMenu: 'Dashboard',
      userName: _viewModel.userName,
      userRole: _viewModel.userRole,
      userInitials: _viewModel.userInitials,
      showLogout: true,
      onDashboardTap: () {
        if (forDrawer) Navigator.pop(context);
      },

      onDaftarDataTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacementNamed(context, '/daftar-data');
      },
      onLocalStorageTap: () {
        if (forDrawer) Navigator.pop(context);
        Navigator.pushReplacementNamed(context, '/local-storage');
      },
      onLogOutTap: () {
        Navigator.pushReplacementNamed(context, '/');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 768;

    // ListenableBuilder: UI otomatis rebuild saat ViewModel berubah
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
                    'Development Modules',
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
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 20 : 50),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header — data dari ViewModel
                      _buildHeader(isMobile),

                      SizedBox(height: isMobile ? 30 : 50),
                      Text(
                        'Development Modules',
                        style: GoogleFonts.montserrat(
                          fontSize: isMobile ? 18 : 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkText,
                        ),
                      ),
                      SizedBox(height: isMobile ? 20 : 30),

                      // Grid of Modules — data dari ViewModel
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              isMobile ? 1 : (screenWidth < 1100 ? 2 : 3),
                          crossAxisSpacing: isMobile ? 16 : 25,
                          mainAxisSpacing: isMobile ? 16 : 25,
                          childAspectRatio: isMobile ? 2.5 : 1.4,
                        ),
                        itemCount: _viewModel.modules.length,
                        itemBuilder: (context, index) {
                          final module = _viewModel.modules[index];
                          return _buildModuleCard(
                            module,
                            isMobile: isMobile,
                            onTap: module.routeName != null
                                ? () => Navigator.pushNamed(
                                    context, module.routeName!)
                                : null,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isMobile) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Welcome back, ${_viewModel.userName}!',
                  style: GoogleFonts.montserrat(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.darkText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text('👋', style: TextStyle(fontSize: 24)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Here is the status of your current machine learning lifecycle.',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              color: AppColors.subtext,
            ),
          ),

        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      'Welcome back, ${_viewModel.userName}!',
                      style: GoogleFonts.montserrat(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: AppColors.darkText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text('👋', style: TextStyle(fontSize: 32)),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Here is the status of your current machine learning lifecycle.',
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  color: AppColors.subtext,
                ),
              ),
            ],
          ),
        ),

      ],
    );
  }

  Widget _buildModuleCard(ModuleModel module,
      {VoidCallback? onTap, bool isMobile = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isMobile ? 20 : 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  module.number,
                  style: GoogleFonts.montserrat(
                    fontSize: isMobile ? 22 : 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.grey.withOpacity(0.15),
                  ),
                ),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: module.progress > 0
                        ? module.statusColor
                        : Colors.grey.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 10 : 20),
            Text(
              module.title,
              style: GoogleFonts.montserrat(
                fontSize: isMobile ? 15 : 18,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Text(
                module.description,
                style: GoogleFonts.montserrat(
                  fontSize: isMobile ? 12 : 14,
                  color: AppColors.subtext,
                ),
              ),
            ),
            Stack(
              children: [
                Container(
                  height: 6,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: module.progress,
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: module.progress == 1.0
                          ? AppColors.primaryPink
                          : (module.progress > 0
                              ? Colors.red
                              : Colors.transparent),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
