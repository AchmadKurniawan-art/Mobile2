class ApiConfig {
  // 1. Simpan daftar IP jaringan kamu di sini agar tidak lupa
  static const String network1 = '192.168.1.9'; // Jaringan saat ini
  static const String network2 = '10.24.80.168'; // Jaringan lainnya
  static const String network3 = '192.168.80.180';
  static const String network4 = '10.24.80.189';
  static const String network5 = '10.24.80.22';
  static const String network6 = '10.24.80.137';
  static const String network7 = '192.168.38.1';
  static const String network8 = '10.24.80.91'; // Wi-Fi saat ini
  static const String emulator = '10.0.2.2'; // Untuk Android Emulator
  // 2. Ganti 'serverIp' ke network1 atau network2 sesuai jaringan yang sedang dipakai
  static const String serverIp = network1;

  static const String serverPort = '8000';
  static const String baseUrl = 'http://$serverIp:$serverPort/api';

  // ML Pipeline endpoints (tanpa /api prefix, sesuai Django urls.py)
  static const String mlBaseUrl = 'http://$serverIp:$serverPort';

  // Endpoint khusus
  static const String projectsEndpoint = '$baseUrl/projects/';
  static const String systemsEndpoint = '$baseUrl/systems/';
}
