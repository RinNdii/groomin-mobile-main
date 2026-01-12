import 'package:flutter/material.dart';
import 'services/api_client.dart';
import 'repositories/auth_repository.dart';
import 'repositories/services_repository.dart';
import 'repositories/booking_repository.dart';
import 'repositories/user_repository.dart';
import 'repositories/cart_repository.dart'; // Tambahkan import
import 'screens/onboarding_page.dart';
import 'screens/login_page.dart';
import 'screens/register_page.dart';
import 'screens/home_page.dart';
import 'screens/services_list_page.dart';
import 'screens/service_detail_page.dart';
import 'screens/service_reviews_page.dart';
import 'screens/booking_schedule_page.dart';
import 'screens/booking_summary_page.dart';
import 'screens/profile_page.dart';
import 'screens/edit_profile_page.dart';
import 'screens/order_success_page.dart';
import 'screens/settings_page.dart';
import 'screens/anabul_saya.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GroominApp());
}

class GroominApp extends StatefulWidget {
  const GroominApp({super.key});

  @override
  State<GroominApp> createState() => _GroominAppState();
}

class _GroominAppState extends State<GroominApp> {
  late final ApiClient api;
  late final AuthRepository auth;
  late final ServicesRepository services;
  late final BookingRepository booking;
  late final UserRepository users;
  late final CartRepository cart; // Tambahkan ini

  @override
  void initState() {
    super.initState();
    api = ApiClient();
    auth = AuthRepository(api);
    services = ServicesRepository(api);
    booking = BookingRepository(api);
    users = UserRepository(api);
    cart = CartRepository(api); // Inisialisasi
    api.loadToken();
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFFCC6A2A);
    const secondary = Color(0xFFF2D6BD);
    return MaterialApp(
      title: 'Groomin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: primary, primary: primary, secondary: secondary),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      routes: {
        '/onboarding': (context) => OnboardingPage(
            onStart: () =>
                Navigator.pushReplacementNamed(context, '/register')),
        '/login': (context) => LoginPage(
            auth: auth,
            onLoggedIn: () => Navigator.pushReplacementNamed(context, '/home')),
        '/register': (context) => RegisterPage(
            auth: auth,
            onRegistered: () =>
                Navigator.pushReplacementNamed(context, '/home')),
        '/home': (context) =>
            HomePage(services: services, users: users, auth: auth),
        '/anabul': (context) => AnabulSayaPage(),
        '/services': (context) =>
            ServicesListPage(services: services, users: users, greeting: '',),
        '/settings': (context) => SettingsPage(auth: auth),
        '/edit_profile': (context) => EditProfilePage(users: users),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/service_detail') {
          final id = settings.arguments as int;
          return MaterialPageRoute(
              builder: (_) => ServiceDetailPage(
                    serviceId: id,
                    services: services,
                    cart: cart, // Pass cart repo
                    users: users, // Pass user repo untuk ambil user ID
                  ));
        }
        if (settings.name == '/service_reviews') {
          final id = settings.arguments as int;
          return MaterialPageRoute(
              builder: (_) =>
                  ServiceReviewsPage(serviceId: id, services: services));
        }
        if (settings.name == '/schedule') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
              builder: (_) => BookingSchedulePage(
                  serviceId: args['serviceId'] as int, booking: booking));
        }
        if (settings.name == '/summary') {
          // Perlu argumen serviceId jika single item, atau user info jika ambil dari cart
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
              builder: (_) => BookingSummaryPage(
                    serviceId: args['serviceId'] as int?,
                    services: services,
                    cart: cart, // Pass cart repo
                    users: users, // Pass user repo
                  ));
        }
        if (settings.name == '/profile') {
          return MaterialPageRoute(
              builder: (_) => ProfilePage(users: users, auth: auth));
        }
        if (settings.name == '/success') {
          return MaterialPageRoute(builder: (_) => const OrderSuccessPage());
        }
        return null;
      },
      initialRoute: '/home',
    );
  }
}
