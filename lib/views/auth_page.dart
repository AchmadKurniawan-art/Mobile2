import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../style.dart';
import '../viewmodels/auth_viewmodel.dart';

class AuthPage extends StatefulWidget {
  final bool initialIsLogin;
  const AuthPage({super.key, this.initialIsLogin = true});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  // ViewModel mengelola semua state & logic
  late final AuthViewModel _viewModel;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _viewModel = AuthViewModel(initialIsLogin: widget.initialIsLogin);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Menangani aksi tombol auth — memanggil ViewModel lalu bereaksi di View
  void _handleAuth() async {
    if (_formKey.currentState!.validate()) {
      final result = await _viewModel.handleAuth();

      if (!mounted) return;

      switch (result) {
        case AuthResult.success:
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login Berhasil!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushReplacementNamed(context, '/dashboard');
          break;

        case AuthResult.invalidCredentials:
          _showErrorDialog(_viewModel.errorMessage ?? 'Terjadi kesalahan');
          break;

        case AuthResult.emailAlreadyExists:
          _showErrorDialog(_viewModel.errorMessage ?? 'Email sudah terdaftar!');
          break;

        case AuthResult.registrationSuccess:
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registrasi Berhasil! Silahkan Login.'),
              backgroundColor: Colors.green,
            ),
          );
          break;
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF333333),
          title: Text(
            'Intelligence Creation says',
            style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold),
          ),
          content: Text(
            message,
            style:
                GoogleFonts.montserrat(color: Colors.white, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK',
                  style: TextStyle(
                      color: Colors.blue, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder: UI otomatis rebuild saat ViewModel berubah
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(80),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50.0),
              child: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Row(
                  children: [
                    _buildNavLink('HOME',
                        onTap: () => Navigator.pushNamed(context, '/')),
                    _buildNavLink('FEATURES',
                        onTap: () => Navigator.pushNamed(context, '/')),
                    _buildNavLink('ABOUT US',
                        onTap: () =>
                            Navigator.pushNamed(context, '/about')),
                  ],
                ),
                centerTitle: false,
                actions: [
                  TextButton(
                    onPressed: () => _viewModel.toggleMode(true),
                    child: Text(
                      'Log In',
                      style: GoogleFonts.montserrat(
                        color: AppColors.darkText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: () => _viewModel.toggleMode(false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryPink,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Sign Up',
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
          ),
          body: Stack(
            children: [
              // Background Decorations
              Positioned(
                left: 150,
                top: 100,
                child: Transform.rotate(
                  angle: -0.5,
                  child: Container(
                    width: 10,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primaryPink,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 100,
                bottom: 200,
                child: const Icon(
                  Icons.add,
                  color: AppColors.primaryPink,
                  size: 40,
                ),
              ),
              // Main Content
              Center(
                child: SingleChildScrollView(
                  child: Container(
                    width: 450,
                    margin: const EdgeInsets.symmetric(vertical: 40),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Top Pink Border
                          Container(
                            height: 5,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryPink,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(20),
                                topRight: Radius.circular(20),
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          // Tabs
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 40),
                            child: Row(
                              children: [
                                _buildTabItem(
                                    'Log In', _viewModel.isLogin),
                                _buildTabItem(
                                    'Sign Up', !_viewModel.isLogin),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Form Content
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 50),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _viewModel.isLogin
                                      ? 'Welcome Back'
                                      : 'Create Account',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.darkText,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _viewModel.isLogin
                                      ? 'Masuk ke akun Intelligence Creation Anda.'
                                      : 'Mulai dokumentasi model cerdas Anda hari ini.',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 14,
                                    color: AppColors.subtext,
                                  ),
                                ),
                                const SizedBox(height: 40),
                                if (!_viewModel.isLogin) ...[
                                  _buildInputField(
                                    label: 'Full Name',
                                    placeholder: 'John Doe',
                                    icon: Icons.person_outline,
                                    controller:
                                        _viewModel.nameController,
                                    validator: _viewModel.validateName,
                                  ),
                                  const SizedBox(height: 25),
                                ],
                                _buildInputField(
                                  label: 'Email Address',
                                  placeholder:
                                      'e.g. name@company.com',
                                  icon: Icons.email_outlined,
                                  controller:
                                      _viewModel.emailController,
                                  validator: _viewModel.validateEmail,
                                ),
                                const SizedBox(height: 25),
                                _buildInputField(
                                  label: 'Password',
                                  placeholder: _viewModel.isLogin
                                      ? 'Enter your password'
                                      : 'Create a strong password',
                                  icon: Icons.lock_outline,
                                  isPassword: true,
                                  controller:
                                      _viewModel.passwordController,
                                  validator:
                                      _viewModel.validatePassword,
                                ),
                                const SizedBox(height: 40),
                                SizedBox(
                                  width: double.infinity,
                                  height: 60,
                                  child: ElevatedButton(
                                    onPressed: _viewModel.isLoading
                                        ? null
                                        : _handleAuth,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          AppColors.primaryPink,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: _viewModel.isLoading
                                        ? const SizedBox(
                                            height: 25,
                                            width: 25,
                                            child:
                                                CircularProgressIndicator(
                                                    color: Colors
                                                        .white,
                                                    strokeWidth: 2),
                                          )
                                        : Text(
                                            _viewModel.isLogin
                                                ? 'Log In'
                                                : 'Sign Up',
                                            style:
                                                GoogleFonts.montserrat(
                                              fontSize: 18,
                                              fontWeight:
                                                  FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 50),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabItem(String title, bool isActive) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _viewModel.toggleMode(title == 'Log In');
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive
                    ? AppColors.primaryPink
                    : Colors.grey.withOpacity(0.2),
                width: 2,
              ),
            ),
          ),
          child: Center(
            child: Text(
              title,
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isActive ? AppColors.primaryPink : Colors.grey[400],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String placeholder,
    required IconData icon,
    bool isPassword = false,
    required TextEditingController controller,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primaryPink),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.montserrat(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFEEEEEE)),
          ),
          child: TextFormField(
            controller: controller,
            obscureText: isPassword,
            validator: validator,
            style: GoogleFonts.montserrat(fontSize: 14),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: GoogleFonts.montserrat(
                color: Colors.grey[400],
                fontSize: 14,
              ),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 15),
              border: InputBorder.none,
              errorStyle: const TextStyle(
                  height: 0), // Hide default error text to keep UI clean
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavLink(String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0),
      child: TextButton(
        onPressed: onTap,
        child: Text(
          title,
          style: GoogleFonts.montserrat(
            color: AppColors.darkText,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
