import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../style.dart';

/// Shared sidebar widget used by Dashboard, Problem Framing, and Daftar Data pages.
/// On desktop (>= 768px), renders as a permanent 260px wide sidebar.
/// On mobile (< 768px), should be used inside a Scaffold.drawer.
class AppSidebar extends StatelessWidget {
  final String activeMenu; // 'Dashboard', 'Daftar Data'
  final String userName;
  final String userRole;
  final String userInitials;
  final VoidCallback? onDashboardTap;

  final VoidCallback? onDaftarDataTap;
  final VoidCallback? onLocalStorageTap;
  final VoidCallback? onFileUploadTap;
  final VoidCallback? onLogOutTap;
  final bool showLogout;

  const AppSidebar({
    super.key,
    required this.activeMenu,
    this.userName = 'Daniel Jefferson',
    this.userRole = 'Founder',
    this.userInitials = 'DJ',
    this.onDashboardTap,
    this.onDaftarDataTap,
    this.onLocalStorageTap,
    this.onFileUploadTap,
    this.onLogOutTap,
    this.showLogout = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(30.0),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.darkText,
                ),
                children: [
                  const TextSpan(text: 'INTELLIGENCE\n'),
                  TextSpan(
                    text: 'CREATION.',
                    style: GoogleFonts.montserrat(
                      color: AppColors.primaryPink,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Column(
              children: [
                _buildMenuItem(
                  Icons.grid_view_rounded,
                  'Development\nModules',
                  isActive: activeMenu == 'Development Modules' || activeMenu == 'Dashboard',
                  onTap: onDashboardTap,
                ),

                _buildMenuItem(
                  Icons.description_outlined,
                  'Daftar Data',
                  isActive: activeMenu == 'Daftar Data',
                  onTap: onDaftarDataTap,
                ),

                _buildMenuItem(
                  Icons.storage_outlined,
                  'Local Storage',
                  isActive: activeMenu == 'Local Storage',
                  onTap: onLocalStorageTap,
                ),

                _buildMenuItem(
                  Icons.cloud_upload_outlined,
                  'File Upload',
                  isActive: activeMenu == 'File Upload',
                  onTap: onFileUploadTap,
                ),
              ],
            ),
          ),
          // User Profile
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primaryPink,
                  child: Text(
                    userInitials,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkText,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        userRole,
                        style: GoogleFonts.montserrat(
                          color: AppColors.subtext,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Log Out button below profile
          if (showLogout)
            GestureDetector(
              onTap: onLogOutTap,
              child: Padding(
                padding: const EdgeInsets.only(left: 20, bottom: 20, top: 5),
                child: Row(
                  children: [
                    const Icon(
                      Icons.logout_rounded,
                      color: AppColors.primaryPink,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Log Out',
                      style: GoogleFonts.montserrat(
                        color: AppColors.primaryPink,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title,
      {required bool isActive, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 15),
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        decoration: BoxDecoration(
          color:
              isActive ? AppColors.primaryPink.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: isActive
              ? const Border(
                  left: BorderSide(color: AppColors.primaryPink, width: 4))
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.primaryPink : AppColors.subtext,
              size: 20,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.montserrat(
                  color: isActive ? AppColors.primaryPink : AppColors.subtext,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
