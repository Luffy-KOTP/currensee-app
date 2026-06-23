import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const CurrenSeeApp());
}

class AppColors {
  static const Color primary = Color(0xFF0A2540);
  static const Color secondary = Color(0xFF00D4AA);
  static const Color accent = Color(0xFFFF6B6B);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color chartLine = Color(0xFF00D4AA);
  static const Color chartFill = Color(0x1A00D4AA);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        background: AppColors.background,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.secondary,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.secondary, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class Currency {
  final String code, name, symbol, flagUrl, countryCode;
  final double rate;
  const Currency({required this.code, required this.name, required this.symbol, required this.flagUrl, required this.rate, required this.countryCode});
}

class ConversionRecord {
  final String id, fromCurrency, toCurrency;
  final double amount, result, rate;
  final DateTime date;
  ConversionRecord({required this.id, required this.fromCurrency, required this.toCurrency, required this.amount, required this.result, required this.rate, required this.date});
}

class RateAlert {
  final String id, fromCurrency, toCurrency;
  final double targetRate;
  final bool isAbove, isActive;
  RateAlert({required this.id, required this.fromCurrency, required this.toCurrency, required this.targetRate, required this.isAbove, this.isActive = true});
}

class NewsArticle {
  final String id, title, summary, category, readTime, imageUrl;
  final DateTime publishedAt;
  NewsArticle({required this.id, required this.title, required this.summary, required this.category, required this.publishedAt, required this.readTime, required this.imageUrl});
}

class FAQItem {
  final String question, answer;
  bool isExpanded;
  FAQItem({required this.question, required this.answer, this.isExpanded = false});
}

class MockData {
  static final List<Currency> currencies = [
    const Currency(code: 'USD', name: 'US Dollar', symbol: r'$', flagUrl: 'https://flagcdn.com/w80/us.png', rate: 1.0, countryCode: 'us'),
    const Currency(code: 'EUR', name: 'Euro', symbol: 'EUR', flagUrl: 'https://flagcdn.com/w80/eu.png', rate: 0.92, countryCode: 'eu'),
    const Currency(code: 'GBP', name: 'British Pound', symbol: 'GBP', flagUrl: 'https://flagcdn.com/w80/gb.png', rate: 0.79, countryCode: 'gb'),
    const Currency(code: 'JPY', name: 'Japanese Yen', symbol: 'JPY', flagUrl: 'https://flagcdn.com/w80/jp.png', rate: 149.50, countryCode: 'jp'),
    const Currency(code: 'AUD', name: 'Australian Dollar', symbol: 'AUD', flagUrl: 'https://flagcdn.com/w80/au.png', rate: 1.52, countryCode: 'au'),
    const Currency(code: 'CAD', name: 'Canadian Dollar', symbol: 'CAD', flagUrl: 'https://flagcdn.com/w80/ca.png', rate: 1.35, countryCode: 'ca'),
    const Currency(code: 'CHF', name: 'Swiss Franc', symbol: 'CHF', flagUrl: 'https://flagcdn.com/w80/ch.png', rate: 0.88, countryCode: 'ch'),
    const Currency(code: 'CNY', name: 'Chinese Yuan', symbol: 'CNY', flagUrl: 'https://flagcdn.com/w80/cn.png', rate: 7.19, countryCode: 'cn'),
    const Currency(code: 'INR', name: 'Indian Rupee', symbol: 'INR', flagUrl: 'https://flagcdn.com/w80/in.png', rate: 83.12, countryCode: 'in'),
    const Currency(code: 'BRL', name: 'Brazilian Real', symbol: 'BRL', flagUrl: 'https://flagcdn.com/w80/br.png', rate: 4.95, countryCode: 'br'),
    const Currency(code: 'SGD', name: 'Singapore Dollar', symbol: 'SGD', flagUrl: 'https://flagcdn.com/w80/sg.png', rate: 1.34, countryCode: 'sg'),
    const Currency(code: 'KRW', name: 'South Korean Won', symbol: 'KRW', flagUrl: 'https://flagcdn.com/w80/kr.png', rate: 1330.0, countryCode: 'kr'),
    const Currency(code: 'MXN', name: 'Mexican Peso', symbol: 'MXN', flagUrl: 'https://flagcdn.com/w80/mx.png', rate: 17.05, countryCode: 'mx'),
    const Currency(code: 'ZAR', name: 'South African Rand', symbol: 'ZAR', flagUrl: 'https://flagcdn.com/w80/za.png', rate: 18.92, countryCode: 'za'),
    const Currency(code: 'SEK', name: 'Swedish Krona', symbol: 'SEK', flagUrl: 'https://flagcdn.com/w80/se.png', rate: 10.35, countryCode: 'se'),
    const Currency(code: 'NZD', name: 'New Zealand Dollar', symbol: 'NZD', flagUrl: 'https://flagcdn.com/w80/nz.png', rate: 1.62, countryCode: 'nz'),
    const Currency(code: 'AED', name: 'UAE Dirham', symbol: 'AED', flagUrl: 'https://flagcdn.com/w80/ae.png', rate: 3.67, countryCode: 'ae'),
    const Currency(code: 'SAR', name: 'Saudi Riyal', symbol: 'SAR', flagUrl: 'https://flagcdn.com/w80/sa.png', rate: 3.75, countryCode: 'sa'),
    const Currency(code: 'THB', name: 'Thai Baht', symbol: 'THB', flagUrl: 'https://flagcdn.com/w80/th.png', rate: 35.80, countryCode: 'th'),
    const Currency(code: 'IDR', name: 'Indonesian Rupiah', symbol: 'IDR', flagUrl: 'https://flagcdn.com/w80/id.png', rate: 15650.0, countryCode: 'id'),
  ];

  static final List<NewsArticle> news = [
    NewsArticle(id: '1', title: 'Federal Reserve Signals Potential Rate Cuts', summary: 'The Federal Reserve has indicated interest rate cuts may be on the horizon as inflation shows signs of cooling. Markets reacted positively to the dovish tone from the central bank.', category: 'Central Banks', publishedAt: DateTime.now().subtract(const Duration(hours: 2)), readTime: '4 min', imageUrl: 'https://img.andrewprokos.com/0470efc341d8ffe8ae0b1de7dad2001fc568aaff.jpg'),
    NewsArticle(id: '2', title: 'Euro Strengthens Against Dollar', summary: 'The Euro gained 1.2% against USD as Eurozone data exceeds expectations. Manufacturing PMI data came in stronger than anticipated, boosting confidence in the single currency.', category: 'Market Analysis', publishedAt: DateTime.now().subtract(const Duration(hours: 5)), readTime: '3 min', imageUrl: 'https://c8.alamy.com/5012683ca85f3d77a527b6d9abedd8105b6e5a85.jpg'),
    NewsArticle(id: '3', title: 'Asian Markets Rally on China Stimulus', summary: 'China unveiled a 500 billion stimulus package boosting regional currencies. The move signals strong government support for economic recovery across Asia-Pacific markets.', category: 'Asia Pacific', publishedAt: DateTime.now().subtract(const Duration(hours: 8)), readTime: '5 min', imageUrl: 'https://media.istockphoto.com/67fb5f20fc87c8c4cfa54de31ff76bbc98a1b88b.jpg'),
    NewsArticle(id: '4', title: 'Crypto Markets Show Volatility', summary: 'Bitcoin experienced significant swings following regulatory announcements from the SEC. Ethereum and altcoins followed the turbulent price action as traders reassess positions.', category: 'Crypto', publishedAt: DateTime.now().subtract(const Duration(hours: 12)), readTime: '6 min', imageUrl: 'https://images.unsplash.com/photo-1518546305927-5a555bb7020d?w=600'),
    NewsArticle(id: '5', title: 'Oil Prices Impact Emerging Currencies', summary: 'Rising oil prices put pressure on emerging market currencies. Energy-importing nations face widening trade deficits as crude benchmarks hit multi-month highs.', category: 'Commodities', publishedAt: DateTime.now().subtract(const Duration(days: 1)), readTime: '4 min', imageUrl: 'https://maintenanceandcure.com/b111f42f4da2a921945a4a186a48fc89a3ec1623.jpg'),
  ];

  static final List<FAQItem> faqs = [
    FAQItem(question: 'How accurate are the exchange rates?', answer: 'Our rates update in real-time from global forex markets every 30 seconds.'),
    FAQItem(question: 'Is my financial data secure?', answer: 'Yes, we use bank-level 256-bit AES encryption for all data.'),
    FAQItem(question: 'Can I use the app offline?', answer: 'Live rates need internet, but we cache last known rates for offline use.'),
    FAQItem(question: 'How do rate alerts work?', answer: 'Set a target rate and get a push notification when the market reaches it.'),
    FAQItem(question: 'What currencies are supported?', answer: 'Over 170 currencies including all major world currencies.'),
    FAQItem(question: 'How do I contact support?', answer: 'Reach us 24/7 via in-app chat, email, or toll-free number.'),
  ];

  static List<double> generateHistoricalData(int days) {
    final random = math.Random(42);
    final data = <double>[];
    double value = 1.0;
    for (int i = 0; i < days; i++) {
      value += (random.nextDouble() - 0.48) * 0.02;
      data.add(value);
    }
    return data;
  }

  static double convert(double amount, String from, String to) {
    final fromRate = currencies.firstWhere((c) => c.code == from).rate;
    final toRate = currencies.firstWhere((c) => c.code == to).rate;
    return (amount / fromRate) * toRate;
  }
}

class AppState extends ChangeNotifier {
  bool isLoggedIn = false;
  String userName = '', userEmail = '', userPhone = '', userPhotoUrl = '';
  String defaultBaseCurrency = 'USD', defaultTargetCurrency = 'EUR';
  bool notificationsEnabled = true, darkMode = false;
  final List<ConversionRecord> history = [];
  final List<RateAlert> alerts = [];

  void login(String name, String email, {String phone = '', String photoUrl = ''}) {
    isLoggedIn = true; userName = name; userEmail = email; userPhone = phone; userPhotoUrl = photoUrl;
    notifyListeners();
  }

  void updateProfile({String? name, String? email, String? phone, String? photoUrl}) {
    if (name != null) userName = name;
    if (email != null) userEmail = email;
    if (phone != null) userPhone = phone;
    if (photoUrl != null) userPhotoUrl = photoUrl;
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false; userName = ''; userEmail = ''; userPhone = ''; userPhotoUrl = '';
    notifyListeners();
  }

  void addToHistory(ConversionRecord record) { history.insert(0, record); notifyListeners(); }
  void addAlert(RateAlert alert) { alerts.add(alert); notifyListeners(); }
  void removeAlert(String id) { alerts.removeWhere((a) => a.id == id); notifyListeners(); }
  void toggleNotifications() { notificationsEnabled = !notificationsEnabled; notifyListeners(); }
  void setDefaultCurrencies(String base, String target) { defaultBaseCurrency = base; defaultTargetCurrency = target; notifyListeners(); }
}

class CurrenSeeApp extends StatefulWidget {
  const CurrenSeeApp({super.key});
  @override
  State<CurrenSeeApp> createState() => _CurrenSeeAppState();
}

class _CurrenSeeAppState extends State<CurrenSeeApp> {
  final AppState appState = AppState();

  @override
  void initState() {
    super.initState();
    // Listen to Firebase auth state changes
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user != null) {
        appState.login(
          user.displayName ?? user.email?.split('@')[0] ?? 'User',
          user.email ?? '',
          phone: user.phoneNumber ?? '',
          photoUrl: user.photoURL ?? '',
        );
      } else {
        appState.logout();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, child) => MaterialApp(
        title: 'CurrenSee',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: appState.isLoggedIn ? MainScreen(appState: appState) : AuthScreen(appState: appState),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  final AppState appState;
  const AuthScreen({super.key, required this.appState});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _loginEmail = TextEditingController();
  final _loginPass = TextEditingController();
  final _signupName = TextEditingController();
  final _signupEmail = TextEditingController();
  final _signupPass = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmail.dispose();
    _loginPass.dispose();
    _signupName.dispose();
    _signupEmail.dispose();
    _signupPass.dispose();
    super.dispose();
  }

  void _showError(String message) {
    setState(() => _errorMessage = message);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  void _clearError() => setState(() => _errorMessage = null);

  Future<void> _login() async {
    _clearError();
    if (_loginEmail.text.trim().isEmpty || _loginPass.text.isEmpty) {
      _showError('Please enter email and password');
      return;
    }
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _loginEmail.text.trim(),
        password: _loginPass.text,
      );
    } on FirebaseAuthException catch (e) {
      _showError(_getAuthErrorMessage(e));
    } catch (e) {
      _showError('An unexpected error occurred. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signup() async {
    _clearError();
    if (_signupName.text.trim().isEmpty) {
      _showError('Please enter your full name');
      return;
    }
    if (_signupEmail.text.trim().isEmpty) {
      _showError('Please enter your email');
      return;
    }
    if (_signupPass.text.length < 6) {
      _showError('Password must be at least 6 characters');
      return;
    }
    setState(() => _isLoading = true);
    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _signupEmail.text.trim(),
        password: _signupPass.text,
      );
      // Update display name
      await credential.user?.updateDisplayName(_signupName.text.trim());
      // Save user data to Firestore
      await FirebaseFirestore.instance.collection('users').doc(credential.user!.uid).set({
        'name': _signupName.text.trim(),
        'email': _signupEmail.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'photoUrl': '',
        'phone': '',
      });
    } on FirebaseAuthException catch (e) {
      _showError(_getAuthErrorMessage(e));
    } catch (e) {
      _showError('An unexpected error occurred. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      // Note: Requires google_sign_in package. Placeholder for now.
      _showError('Google Sign-In requires google_sign_in package setup');
    } catch (e) {
      _showError('Google Sign-In failed');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _forgotPassword() async {
    if (_loginEmail.text.trim().isEmpty) {
      _showError('Enter your email address first');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: _loginEmail.text.trim());
      _showError('Password reset email sent!');
    } on FirebaseAuthException catch (e) {
      _showError(_getAuthErrorMessage(e));
    }
  }

  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Invalid email address format.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, Color(0xFF1A3A5C)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.currency_exchange, size: 40, color: AppColors.secondary),
              ),
              const SizedBox(height: 16),
              const Text(
                'CurrenSee',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1),
              ),
              const Text('by ABC Finance Ltd.', style: TextStyle(fontSize: 14, color: Colors.white70)),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(12)),
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white60,
                    tabs: const [Tab(text: 'Sign In'), Tab(text: 'Sign Up')],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [_buildLoginForm(), _buildSignupForm()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          TextField(
            controller: _loginEmail,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.emailAddress,
            decoration: _authInput('Email Address', Icons.email_outlined),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _loginPass,
            obscureText: _obscure,
            style: const TextStyle(color: Colors.white),
            decoration: _authInput(
              'Password',
              Icons.lock_outline,
              suffix: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.white60),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _isLoading ? null : _forgotPassword,
              child: const Text('Forgot Password?', style: TextStyle(color: AppColors.secondary)),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Sign In', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Or continue with', style: TextStyle(color: Colors.white60)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _socialBtn(Icons.g_mobiledata, _signInWithGoogle),
              const SizedBox(width: 16),
              _socialBtn(Icons.apple, () => _showError('Apple Sign-In requires setup')),
              const SizedBox(width: 16),
              _socialBtn(Icons.facebook, () => _showError('Facebook Sign-In requires setup')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSignupForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          TextField(
            controller: _signupName,
            style: const TextStyle(color: Colors.white),
            textCapitalization: TextCapitalization.words,
            decoration: _authInput('Full Name', Icons.person_outline),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _signupEmail,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.emailAddress,
            decoration: _authInput('Email Address', Icons.email_outlined),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _signupPass,
            obscureText: _obscure,
            style: const TextStyle(color: Colors.white),
            decoration: _authInput(
              'Password',
              Icons.lock_outline,
              suffix: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.white60),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _signup,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Create Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'By signing up, you agree to our Terms and Privacy Policy',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ],
      ),
    );
  }

  InputDecoration _authInput(String hint, IconData icon, {Widget? suffix}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white60),
    prefixIcon: Icon(icon, color: Colors.white60),
    suffixIcon: suffix,
    filled: true,
    fillColor: Colors.white.withOpacity(0.1),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
  );

  Widget _socialBtn(IconData icon, VoidCallback onPressed) => Container(
    width: 50,
    height: 50,
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
    child: IconButton(icon: Icon(icon, color: Colors.white), onPressed: onPressed),
  );
}

class MainScreen extends StatefulWidget {
  final AppState appState;
  const MainScreen({super.key, required this.appState});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(appState: widget.appState),
      const CurrenciesScreen(),
      HistoryScreen(appState: widget.appState),
      const NewsScreen(),
      ProfileScreen(appState: widget.appState),
    ];
    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: 'Convert'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Currencies'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.article_outlined), label: 'News'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final AppState appState;
  const HomeScreen({super.key, required this.appState});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _from = 'USD', _to = 'EUR';
  final _amountCtrl = TextEditingController(text: '1000');
  double _converted = 0;
  bool _showChart = false;

  @override
  void initState() {
    super.initState();
    _from = widget.appState.defaultBaseCurrency;
    _to = widget.appState.defaultTargetCurrency;
    _convert();
  }

  void _convert() {
    final amt = double.tryParse(_amountCtrl.text) ?? 0;
    setState(() => _converted = MockData.convert(amt, _from, _to));
  }

  void _swap() {
    setState(() {
      final t = _from;
      _from = _to;
      _to = t;
      _convert();
    });
  }

  void _save() {
    final amt = double.tryParse(_amountCtrl.text) ?? 0;
    final r = MockData.convert(1, _from, _to);
    widget.appState.addToHistory(ConversionRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fromCurrency: _from,
      toCurrency: _to,
      amount: amt,
      result: _converted,
      rate: r,
      date: DateTime.now(),
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Conversion saved'), backgroundColor: AppColors.success),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fromC = MockData.currencies.firstWhere((c) => c.code == _from);
    final toC = MockData.currencies.firstWhere((c) => c.code == _to);
    final rate = MockData.convert(1, _from, _to);
    return Scaffold(
      appBar: AppBar(
        title: const Text('CurrenSee'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AlertsScreen(appState: widget.appState)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello, ${widget.appState.userName}', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text('Convert currencies with real-time rates', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _currSel('From', fromC, () => _pick(true)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        hintText: '0.00',
                        hintStyle: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (_) => _convert(),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.1), shape: BoxShape.circle),
                      child: IconButton(
                        icon: const Icon(Icons.swap_vert, color: AppColors.secondary, size: 28),
                        onPressed: _swap,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _currSel('To', toC, () => _pick(false)),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${toC.symbol}${_converted.toStringAsFixed(2)}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          const SizedBox(height: 4),
                          Text('1 $_from = ${rate.toStringAsFixed(4)} $_to', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _save,
                            icon: const Icon(Icons.save_outlined, size: 18),
                            label: const Text('Save'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => setState(() => _showChart = !_showChart),
                            icon: Icon(_showChart ? Icons.visibility_off : Icons.show_chart, size: 18),
                            label: Text(_showChart ? 'Hide Chart' : 'Trend'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.secondary,
                              side: const BorderSide(color: AppColors.secondary),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_showChart) ...[
              const SizedBox(height: 24),
              Text('30-Day Trend', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: 200,
                    child: CustomPaint(
                      size: const Size(double.infinity, 200),
                      painter: ChartPainter(
                        data: MockData.generateHistoricalData(30),
                        lineColor: AppColors.chartLine,
                        fillColor: AppColors.chartFill,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
            Text('Market Overview', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                itemBuilder: (context, i) {
                  final pairs = [
                    ('EUR/USD', 1.0850, 0.32),
                    ('GBP/USD', 1.2650, -0.15),
                    ('USD/JPY', 149.50, 0.78),
                    ('USD/CAD', 1.3500, -0.22),
                    ('AUD/USD', 0.6580, 0.45),
                  ];
                  final p = pairs[i];
                  final pos = p.$3 >= 0;
                  return Container(
                    width: 160,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.$1, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        const Spacer(),
                        Text(p.$2.toStringAsFixed(4), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(pos ? Icons.arrow_upward : Icons.arrow_downward, size: 14, color: pos ? AppColors.success : AppColors.error),
                            Text('${p.$3.abs().toStringAsFixed(2)}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: pos ? AppColors.success : AppColors.error)),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _currSel(String label, Currency c, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.network(
              c.flagUrl,
              width: 32,
              height: 22,
              fit: BoxFit.cover,
              errorBuilder: (ctx, e, s) => CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: Text(c.code.substring(0, 1)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                Text('${c.code} - ${c.name}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ],
            ),
          ),
          const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
        ],
      ),
    ),
  );

  void _pick(bool isFrom) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => CurrencyPickerSheet(
      onSelect: (c) {
        setState(() {
          if (isFrom) _from = c.code;
          else _to = c.code;
          _convert();
        });
        Navigator.pop(ctx);
      },
    ),
  );
}

class CurrencyPickerSheet extends StatefulWidget {
  final Function(Currency) onSelect;
  const CurrencyPickerSheet({super.key, required this.onSelect});
  @override
  State<CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<CurrencyPickerSheet> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final f = MockData.currencies.where((c) => c.code.toLowerCase().contains(_q.toLowerCase()) || c.name.toLowerCase().contains(_q.toLowerCase())).toList();
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text('Select Currency', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: const InputDecoration(hintText: 'Search currencies...', prefixIcon: Icon(Icons.search)),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: f.length,
              itemBuilder: (ctx, i) {
                final c = f[i];
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(
                      c.flagUrl,
                      width: 32,
                      height: 22,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, e, s) => CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        child: Text(c.code.substring(0, 1)),
                      ),
                    ),
                  ),
                  title: Text(c.name),
                  subtitle: Text(c.code),
                  trailing: Text(c.symbol, style: const TextStyle(fontSize: 16, color: AppColors.textSecondary)),
                  onTap: () => widget.onSelect(c),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CurrenciesScreen extends StatefulWidget {
  const CurrenciesScreen({super.key});
  @override
  State<CurrenciesScreen> createState() => _CurrenciesScreenState();
}

class _CurrenciesScreenState extends State<CurrenciesScreen> {
  String _q = '', _cat = 'All';
  @override
  Widget build(BuildContext context) {
    final f = MockData.currencies.where((c) => (_cat == 'All' || _getCat(c.code) == _cat) && (c.code.toLowerCase().contains(_q.toLowerCase()) || c.name.toLowerCase().contains(_q.toLowerCase()))).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Currencies')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _q = v),
                  decoration: const InputDecoration(hintText: 'Search currencies...', prefixIcon: Icon(Icons.search)),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['All', 'Major', 'Asia', 'Europe', 'Americas']
                        .map((c) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(c),
                                selected: _cat == c,
                                onSelected: (s) => setState(() => _cat = c),
                                selectedColor: AppColors.secondary,
                                labelStyle: TextStyle(color: _cat == c ? Colors.white : AppColors.textPrimary),
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: f.length,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemBuilder: (ctx, i) {
                final c = f[i];
                final r = MockData.convert(1, 'USD', c.code);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        c.flagUrl,
                        width: 40,
                        height: 28,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, e, s) => CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          child: Text(c.code.substring(0, 1)),
                        ),
                      ),
                    ),
                    title: Text(c.name),
                    subtitle: Text('${c.code} - ${c.symbol}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(r.toStringAsFixed(4), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        const Text('per USD', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                    onTap: () => _detail(c),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getCat(String code) {
    final a = ['JPY', 'CNY', 'INR', 'SGD', 'KRW', 'THB', 'IDR', 'AED', 'SAR'];
    final e = ['EUR', 'GBP', 'CHF', 'SEK'];
    final am = ['CAD', 'BRL', 'MXN'];
    if (a.contains(code)) return 'Asia';
    if (e.contains(code)) return 'Europe';
    if (am.contains(code)) return 'Americas';
    return 'Major';
  }

  void _detail(Currency c) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => Container(
      height: MediaQuery.of(ctx).size.height * 0.6,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  c.flagUrl,
                  width: 56,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, e, s) => CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text(c.code.substring(0, 1), style: const TextStyle(fontSize: 24)),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name, style: Theme.of(ctx).textTheme.headlineMedium),
                    Text(c.code, style: const TextStyle(fontSize: 18, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _row('Symbol', c.symbol),
          _row('Current Rate (vs USD)', MockData.convert(1, 'USD', c.code).toStringAsFixed(4)),
          _row('Inverse Rate', (1 / MockData.convert(1, 'USD', c.code)).toStringAsFixed(6)),
          const SizedBox(height: 24),
          Text('90-Day Trend', style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 12),
          Expanded(
            child: CustomPaint(
              size: const Size(double.infinity, 150),
              painter: ChartPainter(
                data: MockData.generateHistoricalData(90),
                lineColor: AppColors.chartLine,
                fillColor: AppColors.chartFill,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _row(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(l, style: const TextStyle(color: AppColors.textSecondary)),
        Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

class HistoryScreen extends StatelessWidget {
  final AppState appState;
  const HistoryScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: appState,
    builder: (ctx, child) => Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          if (appState.history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                appState.history.clear();
                appState.notifyListeners();
              },
            ),
        ],
      ),
      body: appState.history.isEmpty
          ? _empty()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appState.history.length,
              itemBuilder: (ctx, i) {
                final r = appState.history[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                _badge(r.fromCurrency),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  child: Icon(Icons.arrow_forward, size: 16, color: AppColors.textSecondary),
                                ),
                                _badge(r.toCurrency),
                              ],
                            ),
                            Text(_fmt(r.date), style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${r.amount.toStringAsFixed(2)} ${r.fromCurrency}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text('Rate: ${r.rate.toStringAsFixed(4)}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              ],
                            ),
                            Text('${r.result.toStringAsFixed(2)} ${r.toCurrency}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.secondary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    ),
  );

  Widget _empty() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.history, size: 64, color: Colors.grey.shade300),
        const SizedBox(height: 16),
        const Text('No conversions yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        const Text('Your conversion history will appear here', style: TextStyle(color: AppColors.textSecondary)),
      ],
    ),
  );

  Widget _badge(String code) {
    final c = MockData.currencies.firstWhere((x) => x.code == code);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Image.network(
              c.flagUrl,
              width: 16,
              height: 12,
              fit: BoxFit.cover,
              errorBuilder: (ctx, e, s) => Text(c.code.substring(0, 1), style: const TextStyle(fontSize: 10)),
            ),
          ),
          const SizedBox(width: 4),
          Text(code, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, "0")}:${d.minute.toString().padLeft(2, "0")}';
}

class AlertsScreen extends StatefulWidget {
  final AppState appState;
  const AlertsScreen({super.key, required this.appState});
  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final _rateCtrl = TextEditingController();
  String _from = 'USD', _to = 'EUR';
  bool _above = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rate Alerts')),
    body: AnimatedBuilder(
      animation: widget.appState,
      builder: (ctx, child) => Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Set New Alert', style: Theme.of(ctx).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _alertSel('From', _from, (c) => setState(() => _from = c))),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Icon(Icons.arrow_forward, color: AppColors.textSecondary),
                      ),
                      Expanded(child: _alertSel('To', _to, (c) => setState(() => _to = c))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: true, label: Text('Above'), icon: Icon(Icons.arrow_upward)),
                            ButtonSegment(value: false, label: Text('Below'), icon: Icon(Icons.arrow_downward)),
                          ],
                          selected: {_above},
                          onSelectionChanged: (s) => setState(() => _above = s.first),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _rateCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(hintText: 'Target rate', prefixIcon: Icon(Icons.attach_money)),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_rateCtrl.text.isNotEmpty) {
                          widget.appState.addAlert(
                            RateAlert(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              fromCurrency: _from,
                              toCurrency: _to,
                              targetRate: double.parse(_rateCtrl.text),
                              isAbove: _above,
                            ),
                          );
                          _rateCtrl.clear();
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(content: Text('Alert created'), backgroundColor: AppColors.success),
                          );
                        }
                      },
                      child: const Text('Create Alert'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Active Alerts', style: Theme.of(ctx).textTheme.titleLarge),
                Text('${widget.appState.alerts.length} active', style: const TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: widget.appState.alerts.isEmpty
                ? _emptyAlerts()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: widget.appState.alerts.length,
                    itemBuilder: (ctx, i) {
                      final a = widget.appState.alerts[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: a.isAbove ? AppColors.success.withOpacity(0.1) : AppColors.error.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              a.isAbove ? Icons.arrow_upward : Icons.arrow_downward,
                              color: a.isAbove ? AppColors.success : AppColors.error,
                            ),
                          ),
                          title: Text('${a.fromCurrency}/${a.toCurrency}', style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${a.isAbove ? "Above" : "Below"} ${a.targetRate.toStringAsFixed(4)}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.error),
                            onPressed: () => widget.appState.removeAlert(a.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    ),
  );

  Widget _alertSel(String label, String code, Function(String) onChanged) {
    final c = MockData.currencies.firstWhere((x) => x.code == code);
    return InkWell(
      onTap: () => showModalBottomSheet(
        context: context,
        builder: (_) => CurrencyPickerSheet(onSelect: (x) => onChanged(x.code)),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: Image.network(
                    c.flagUrl,
                    width: 20,
                    height: 14,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, e, s) => CircleAvatar(
                      radius: 10,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: Text(c.code.substring(0, 1), style: const TextStyle(fontSize: 8)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(c.code, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyAlerts() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.notifications_none, size: 64, color: Colors.grey.shade300),
        const SizedBox(height: 16),
        const Text('No alerts set', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        const Text('Create an alert to get notified when rates change', style: TextStyle(color: AppColors.textSecondary)),
      ],
    ),
  );
}

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Market News')),
    body: ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: MockData.news.length,
      itemBuilder: (ctx, i) {
        final a = MockData.news[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: InkWell(
            onTap: () => _detail(ctx, a),
            borderRadius: BorderRadius.circular(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: CachedNetworkImage(
                    imageUrl: a.imageUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 180,
                      color: AppColors.primary.withOpacity(0.1),
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      child: Center(
                        child: Icon(_catIcon(a.category), size: 48, color: AppColors.primary.withOpacity(0.3)),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                        child: Text(a.category, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondary)),
                      ),
                      const SizedBox(height: 12),
                      Text(a.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.4)),
                      const SizedBox(height: 8),
                      Text(
                        a.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(_ago(a.publishedAt), style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          const SizedBox(width: 16),
                          const Icon(Icons.menu_book, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(a.readTime, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  IconData _catIcon(String c) {
    switch (c) {
      case 'Central Banks':
        return Icons.account_balance;
      case 'Market Analysis':
        return Icons.analytics;
      case 'Asia Pacific':
        return Icons.public;
      case 'Crypto':
        return Icons.currency_bitcoin;
      case 'Commodities':
        return Icons.oil_barrel;
      default:
        return Icons.article;
    }
  }

  void _detail(BuildContext ctx, NewsArticle a) => showModalBottomSheet(
    context: ctx,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => Container(
      height: MediaQuery.of(ctx).size.height * 0.7,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: a.imageUrl,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                height: 200,
                color: AppColors.primary.withOpacity(0.1),
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                height: 200,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(_catIcon(a.category), size: 64, color: AppColors.primary.withOpacity(0.3)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text(a.category, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondary)),
          ),
          const SizedBox(height: 16),
          Text(a.title, style: Theme.of(ctx).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(_ago(a.publishedAt), style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(width: 16),
              const Icon(Icons.menu_book, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(a.readTime, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                a.summary + "\n\n" + a.summary + "\n\n" + a.summary,
                style: const TextStyle(fontSize: 16, height: 1.6, color: AppColors.textPrimary),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.share),
              label: const Text('Share Article'),
            ),
          ),
        ],
      ),
    ),
  );
}

String _ago(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}

class EditProfileScreen extends StatefulWidget {
  final AppState appState;
  const EditProfileScreen({super.key, required this.appState});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameCtrl, _emailCtrl, _phoneCtrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.appState.userName);
    _emailCtrl = TextEditingController(text: widget.appState.userEmail);
    _phoneCtrl = TextEditingController(text: widget.appState.userPhone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name and email required'), backgroundColor: AppColors.error),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.updateDisplayName(_nameCtrl.text.trim());
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'name': _nameCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
        });
      }
      widget.appState.updateProfile(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _pickImage() => showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Change Profile Photo'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt, color: AppColors.secondary),
            title: const Text('Take a photo'),
            onTap: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Camera requires Firebase Storage setup')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library, color: AppColors.secondary),
            title: const Text('Choose from gallery'),
            onTap: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Gallery requires Firebase Storage setup')),
              );
            },
          ),
          if (widget.appState.userPhotoUrl.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.delete, color: AppColors.error),
              title: const Text('Remove photo'),
              onTap: () {
                Navigator.pop(ctx);
                widget.appState.updateProfile(photoUrl: '');
              },
            ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Edit Profile'),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : _save,
          child: _isLoading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ),
      ],
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.secondary.withOpacity(0.2),
                  backgroundImage: widget.appState.userPhotoUrl.isNotEmpty ? NetworkImage(widget.appState.userPhotoUrl) : null,
                  child: widget.appState.userPhotoUrl.isEmpty ? const Icon(Icons.person, size: 50, color: AppColors.secondary) : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined), hintText: 'Optional'),
          ),
        ],
      ),
    ),
  );
}

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _curr = TextEditingController(), _new = TextEditingController(), _confirm = TextEditingController();
  bool _obsc1 = true, _obsc2 = true, _obsc3 = true, _isLoading = false;

  @override
  void dispose() {
    _curr.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _change() async {
    if (_curr.text.isEmpty || _new.text.isEmpty || _confirm.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All fields required'), backgroundColor: AppColors.error),
      );
      return;
    }
    if (_new.text != _confirm.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match'), backgroundColor: AppColors.error),
      );
      return;
    }
    if (_new.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Min 6 characters'), backgroundColor: AppColors.error),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      final credential = EmailAuthProvider.credential(
        email: user!.email!,
        password: _curr.text,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(_new.text);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password changed successfully'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      String msg = 'Failed to change password';
      if (e.code == 'wrong-password') msg = 'Current password is incorrect';
      else if (e.code == 'weak-password') msg = 'New password is too weak';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.error),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Change Password')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Update your password to keep your account secure.', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          const SizedBox(height: 24),
          TextField(
            controller: _curr,
            obscureText: _obsc1,
            decoration: InputDecoration(
              labelText: 'Current Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obsc1 ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obsc1 = !_obsc1),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _new,
            obscureText: _obsc2,
            decoration: InputDecoration(
              labelText: 'New Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obsc2 ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obsc2 = !_obsc2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _confirm,
            obscureText: _obsc3,
            decoration: InputDecoration(
              labelText: 'Confirm New Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obsc3 ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obsc3 = !_obsc3),
              ),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _change,
              child: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Change Password'),
            ),
          ),
        ],
      ),
    ),
  );
}

class DeleteAccountScreen extends StatefulWidget {
  final AppState appState;
  const DeleteAccountScreen({super.key, required this.appState});
  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _pass = TextEditingController(), _confirm = TextEditingController();
  bool _obsc = true, _isLoading = false, _understand = false;

  @override
  void dispose() {
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (!_understand) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Confirm you understand'), backgroundColor: AppColors.error),
      );
      return;
    }
    if (_confirm.text != 'DELETE') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type DELETE to confirm'), backgroundColor: AppColors.error),
      );
      return;
    }
    if (_pass.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter password'), backgroundColor: AppColors.error),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      final credential = EmailAuthProvider.credential(
        email: user!.email!,
        password: _pass.text,
      );
      await user.reauthenticateWithCredential(credential);
      // Delete Firestore data
      await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
      // Delete auth account
      await user.delete();
      widget.appState.logout();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account deleted permanently'), backgroundColor: AppColors.success),
      );
    } on FirebaseAuthException catch (e) {
      String msg = 'Failed to delete account';
      if (e.code == 'wrong-password') msg = 'Incorrect password';
      else if (e.code == 'requires-recent-login') msg = 'Please re-login and try again';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.error),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Delete Account'), backgroundColor: AppColors.error),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.error.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Warning: This cannot be undone', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.error, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text('Deleting your account permanently removes all data.', style: TextStyle(color: AppColors.error.withOpacity(0.8), fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('What will be deleted:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 12),
          _delItem(Icons.person, 'Profile information'),
          _delItem(Icons.history, 'Conversion history'),
          _delItem(Icons.notifications, 'Rate alerts'),
          _delItem(Icons.settings, 'Preferences'),
          const SizedBox(height: 24),
          CheckboxListTile(
            value: _understand,
            onChanged: (v) => setState(() => _understand = v ?? false),
            title: const Text('I understand this is permanent'),
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppColors.error,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _pass,
            obscureText: _obsc,
            decoration: InputDecoration(
              labelText: 'Current Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obsc ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obsc = !_obsc),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _confirm,
            decoration: const InputDecoration(labelText: 'Type DELETE to confirm', prefixIcon: Icon(Icons.text_fields), hintText: 'DELETE'),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _delete,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
              child: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Permanently Delete Account'),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _isLoading ? null : () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.textSecondary),
              child: const Text('Cancel'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _delItem(IconData i, String t) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(i, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Text(t, style: const TextStyle(color: AppColors.textSecondary)),
      ],
    ),
  );
}

class ProfileScreen extends StatefulWidget {
  final AppState appState;
  const ProfileScreen({super.key, required this.appState});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    widget.appState.logout();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Profile'),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: _logout,
        ),
      ],
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EditProfileScreen(appState: widget.appState)),
              ),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: AppColors.secondary.withOpacity(0.2),
                      backgroundImage: widget.appState.userPhotoUrl.isNotEmpty ? NetworkImage(widget.appState.userPhotoUrl) : null,
                      child: widget.appState.userPhotoUrl.isEmpty ? const Icon(Icons.person, size: 36, color: AppColors.secondary) : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.appState.userName, style: Theme.of(context).textTheme.headlineSmall),
                          const SizedBox(height: 4),
                          Text(widget.appState.userEmail, style: const TextStyle(color: AppColors.textSecondary)),
                          if (widget.appState.userPhone.isNotEmpty)
                            Text(widget.appState.userPhone, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                            child: const Text('Premium Member', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondary)),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.edit, color: AppColors.secondary, size: 20),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Preferences', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_outlined, color: AppColors.primary),
                  title: const Text('Push Notifications'),
                  subtitle: const Text('Rate alerts and market updates'),
                  trailing: Switch(
                    value: widget.appState.notificationsEnabled,
                    onChanged: (_) => widget.appState.toggleNotifications(),
                    activeColor: AppColors.secondary,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.currency_exchange, color: AppColors.primary),
                  title: const Text('Default Base Currency'),
                  subtitle: Text(widget.appState.defaultBaseCurrency),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => showModalBottomSheet(
                    context: context,
                    builder: (_) => CurrencyPickerSheet(
                      onSelect: (c) {
                        widget.appState.setDefaultCurrencies(c.code, widget.appState.defaultTargetCurrency);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.dark_mode_outlined, color: AppColors.primary),
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Coming soon'),
                  trailing: Switch(value: widget.appState.darkMode, onChanged: null),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Account Security', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock_outline, color: AppColors.primary),
                  title: const Text('Change Password'),
                  subtitle: const Text('Update your account password'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined, color: AppColors.primary),
                  title: const Text('Two-Factor Authentication'),
                  subtitle: const Text('Coming soon'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('2FA coming soon')),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Help & Support', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.help_outline, color: AppColors.primary),
                  title: const Text('FAQs'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _faqs(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.support_agent, color: AppColors.primary),
                  title: const Text('Contact Support'),
                  subtitle: const Text('24/7 customer service'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _contact(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.feedback_outlined, color: AppColors.primary),
                  title: const Text('Send Feedback'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _feedback(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('About', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.info_outline, color: AppColors.primary),
                  title: Text('App Version'),
                  trailing: Text('1.0.0'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.primary),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined, color: AppColors.primary),
                  title: const Text('Terms of Service'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Danger Zone', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.error)),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: AppColors.error),
              title: const Text('Delete Account', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
              subtitle: const Text('Permanently remove your account and all data'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.error),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DeleteAccountScreen(appState: widget.appState)),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Center(
            child: Text('CurrenSee by ABC Finance Ltd.', style: TextStyle(color: AppColors.textSecondary.withOpacity(0.6), fontSize: 12)),
          ),
        ],
      ),
    ),
  );

  void _faqs() => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => Container(
      height: MediaQuery.of(ctx).size.height * 0.8,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text('Frequently Asked Questions', style: Theme.of(ctx).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: MockData.faqs.length,
              itemBuilder: (ctx, i) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ExpansionTile(
                  title: Text(MockData.faqs[i].question, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Text(MockData.faqs[i].answer, style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _contact() => showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 24),
          Text('Contact Support', style: Theme.of(ctx).textTheme.headlineMedium),
          const SizedBox(height: 24),
          _contactOpt(Icons.chat_bubble_outline, 'Live Chat', 'Avg response: 2 min'),
          const SizedBox(height: 12),
          _contactOpt(Icons.email_outlined, 'Email', 'support@currensee.com'),
          const SizedBox(height: 12),
          _contactOpt(Icons.phone_outlined, 'Phone', '1-800-CURRENSEE'),
        ],
      ),
    ),
  );

  Widget _contactOpt(IconData i, String t, String s) => InkWell(
    onTap: () {},
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(i, color: AppColors.secondary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                const SizedBox(height: 4),
                Text(s, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
        ],
      ),
    ),
  );

  void _feedback() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Send Feedback'),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Tell us what you think...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Thank you for your feedback!'), backgroundColor: AppColors.success),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}

class ChartPainter extends CustomPainter {
  final List<double> data;
  final Color lineColor, fillColor;

  ChartPainter({required this.data, required this.lineColor, required this.fillColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final minV = data.reduce((a, b) => a < b ? a : b);
    final maxV = data.reduce((a, b) => a > b ? a : b);
    final range = maxV - minV;
    final lp = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final fp = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [fillColor, Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    final p = Path(), fp2 = Path();
    final sx = size.width / (data.length - 1);
    double gy(double v) => size.height - ((v - minV) / range) * size.height * 0.8 - size.height * 0.1;
    p.moveTo(0, gy(data[0]));
    fp2.moveTo(0, size.height);
    fp2.lineTo(0, gy(data[0]));
    for (int i = 1; i < data.length; i++) {
      final x = i * sx, y = gy(data[i]);
      p.lineTo(x, y);
      fp2.lineTo(x, y);
    }
    fp2.lineTo(size.width, size.height);
    fp2.close();
    canvas.drawPath(fp2, fp);
    canvas.drawPath(p, lp);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}