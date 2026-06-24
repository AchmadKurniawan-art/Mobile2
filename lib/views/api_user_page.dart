import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../viewmodels/api_user_viewmodel.dart';

class ApiUserPage extends StatelessWidget {
  const ApiUserPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          'GET Users API',
          style: GoogleFonts.roboto(
            color: Colors.black87,
            fontWeight: FontWeight.w400,
            fontSize: 20,
          ),
        ),
      ),
      body: Consumer<ApiUserViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Colors.purple));
          }

          if (viewModel.errorMessage.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  viewModel.errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }

          if (viewModel.users.isEmpty) {
            return const Center(
              child: Text("Tekan tombol ungu (panah bawah) untuk mulai mendownload API."),
            );
          }

          return ListView.builder(
            itemCount: viewModel.users.length,
            padding: const EdgeInsets.all(8),
            itemBuilder: (context, index) {
              final user = viewModel.users[index];
              return ListTile(
                title: Text(
                  user.name,
                  style: GoogleFonts.roboto(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  user.email,
                  style: GoogleFonts.roboto(
                    color: Colors.grey[700],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Provider.of<ApiUserViewModel>(context, listen: false).fetchUsers();
        },
        backgroundColor: Colors.purple[100],
        elevation: 0,
        child: const Icon(Icons.arrow_downward, color: Colors.indigo),
      ),
    );
  }
}
