import 'package:flutter/material.dart';
import '../../../services/firebase_auth_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/back_navigation_handler.dart';

// লগইন স্ক্রিন - ব্যবহারকারীর লগইনের জন্য
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  String? _errorMessage;

  // Google লগইন ফাংশন
  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _authService.signInWithGoogle();
      if (result != null && mounted) {
        // সফল লগইনের পর ক্যালকুলেটর পেজে নেভিগেট করুন
        Navigator.pushReplacementNamed(context, AppRoutes.calculator);

        // সফল বার্তা দেখান
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('স্বাগতম ফিরে, ${result.user?.displayName ?? 'ব্যবহারকারী'}!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        if (e.toString().contains('sign_in_canceled') || 
            e.toString().contains('cancelled by the user')) {
          _errorMessage = 'সাইন-ইন বাতিল করা হয়েছে';
        } else if (e.toString().contains('network')) {
          _errorMessage = 'ইন্টারনেট সংযোগ চেক করুন';
        } else if (e.toString().contains('popup_blocked')) {
          _errorMessage = 'পপ-আপ ব্লক করা আছে। অনুমতি দিন';
        } else {
          _errorMessage = 'লগইন ব্যর্থ: অনুগ্রহ করে আবার চেষ্টা করুন';
        }
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackNavigationHandler(
      isMainScreen: false,
      child: Scaffold(
      // অ্যাপ বার - লগইন পেজের টাইটেল
      appBar: AppBar(
        title: const Text('লগইন'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      // মূল বডি - লগইন ফর্ম এলাকা
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withValues(alpha: 0.1),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                // লোগো বা আইকন
                Icon(
                  Icons.login,
                  size: 100,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 32),
                
                // স্বাগতম টেক্সট
                Text(
                  'আবার স্বাগতম!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                
                // বিবরণ টেক্সট
                Text(
                  'আপনার Google অ্যাকাউন্ট দিয়ে লগইন করুন\nএবং আপনার সংরক্ষিত ডেটা অ্যাক্সেস করুন',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 48),
                
                // Google লগইন বাটন
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _signInWithGoogle,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Image.asset(
                          'assets/images/google_logo.png',
                          height: 24,
                          width: 24,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.login, color: Colors.white);
                          },
                        ),
                  label: Text(
                    _isLoading ? 'লগইন হচ্ছে...' : 'Google দিয়ে লগইন',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                ),
                const SizedBox(height: 24),
                
                // ত্রুটি বার্তা
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red[600]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: Colors.red[600],
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 32),
                
                // ফিচার তালিকা
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'আপনার ডেটা অ্যাক্সেস করুন:',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFeatureItem(
                          Icons.history,
                          'ক্যালকুলেশন ইতিহাস',
                          'আপনার পূর্বের সকল ক্যালকুলেশন দেখুন',
                        ),
                        const SizedBox(height: 12),
                        _buildFeatureItem(
                          Icons.checklist,
                          'টুডু তালিকা',
                          'আপনার সংরক্ষিত কাজের তালিকা অ্যাক্সেস করুন',
                        ),
                        const SizedBox(height: 12),
                        _buildFeatureItem(
                          Icons.sync,
                          'সিঙ্ক করা ডেটা',
                          'Google Drive থেকে আপনার ডেটা পুনরুদ্ধার করুন',
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // সাইন আপ লিঙ্ক
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'নতুন ব্যবহারকারী? ',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/signup');
                      },
                      child: Text(
                        'সাইন আপ করুন',
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    )
    );
  }

  // ফিচার আইটেম উইজেট
  Widget _buildFeatureItem(IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Theme.of(context).primaryColor,
          size: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
