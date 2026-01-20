import 'package:flutter/material.dart';
import '../../../services/firebase_auth_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/back_navigation_handler.dart';

// সাইন আপ স্ক্রিন - নতুন ব্যবহারকারী নিবন্ধনের জন্য
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  String? _errorMessage;

  // Google সাইন আপ ফাংশন - উন্নত error handling সহ
  Future<void> _signUpWithGoogle() async {
    if (_isLoading) return; // Prevent multiple sign-in attempts

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _authService.signInWithGoogle();
      if (result != null && mounted) {
        // সফল সাইন আপের পর ক্যালকুলেটর পেজে নেভিগেট করুন
        Navigator.pushReplacementNamed(context, AppRoutes.calculator);

        // সফল বার্তা দেখান
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('স্বাগতম, ${result.user?.displayName ?? 'ব্যবহারকারী'}!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        // User cancelled sign in
        setState(() {
          _errorMessage = 'সাইন-ইন বাতিল করা হয়েছে';
        });
        return;
      }
    } catch (e) {
      // Google verification সমস্যার জন্য বিশেষ error handling
      String errorMessage = _handleAuthError(e.toString());
      if (mounted) {
        setState(() {
          _errorMessage = errorMessage;
        });
      }
      
      // যদি verification সমস্যা হয়, তাহলে alternative solution দেখান
      if (e.toString().contains('access_denied') || 
          e.toString().contains('verification') ||
          e.toString().contains('blocked')) {
        if (mounted) {
          _showVerificationDialog();
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Error message কে user-friendly করার জন্য
  String _handleAuthError(String error) {
    if (error.contains('access_denied') || error.contains('blocked')) {
      return 'অ্যাপটি এখনো Google verification সম্পূর্ণ করেনি। অনুগ্রহ করে পরে আবার চেষ্টা করুন।';
    } else if (error.contains('network')) {
      return 'ইন্টারনেট সংযোগ পরীক্ষা করুন এবার চেষ্টা করুন।';
    } else if (error.contains('cancelled')) {
      return 'Google সাইন-ইন বাতিল করা হয়েছে।';
    } else {
      return 'সাইন আপ ব্যর্থ: অনুগ্রহ করে আবার চেষ্টা করুন।';
    }
  }

  // Verification সমস্যার জন্য dialog
  void _showVerificationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Google Verification প্রয়োজন'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('এই অ্যাপটি এখনো Google এর verification process সম্পূর্ণ করেনি।'),
              SizedBox(height: 16),
              Text('বিকল্প সমাধান:'),
              SizedBox(height: 8),
              Text('• অ্যাপটি guest mode এ ব্যবহার করুন'),
              Text('• ডেভেলপারের সাথে যোগাযোগ করুন'),
              Text('• পরবর্তী আপডেটের জন্য অপেক্ষা করুন'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Guest mode এ যান
                Navigator.pushReplacementNamed(context, AppRoutes.calculator);
              },
              child: const Text('Guest Mode এ চালিয়ে যান'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('ঠিক আছে'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BackNavigationHandler(
      isMainScreen: false,
      child: Scaffold(
      // অ্যাপ বার - সাইন আপ পেজের টাইটেল
      appBar: AppBar(
        title: const Text('সাইন আপ'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Guest mode বাটন
          TextButton(
            onPressed: () {
              Navigator.pushReplacementNamed(context, AppRoutes.calculator);
            },
            child: const Text(
              'Skip',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      // মূল বডি - সাইন আপ ফর্ম এলাকা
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
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  // লোগো বা আইকন
                  Icon(
                    Icons.account_circle,
                    size: 100,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 32),
                  
                  // স্বাগতম টেক্সট
                  Text(
                    'বাংলা AI ক্যালকুলেটরে\nস্বাগতম',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // বিবরণ টেক্সট
                  Text(
                    'Google অ্যাকাউন্ট দিয়ে সাইন আপ করুন এবং\nআপনার ডেটা Google Drive এ সংরক্ষণ করুন',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 48),
                  
                  // Google সাইন আপ বাটন
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _signUpWithGoogle,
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
                      _isLoading ? 'সাইন আপ হচ্ছে...' : 'Google দিয়ে সাইন আপ',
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
                  
                  const SizedBox(height: 16),
                  
                  // Guest mode বাটন
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, AppRoutes.calculator);
                    },
                    icon: const Icon(Icons.person_outline),
                    label: const Text('Guest Mode এ চালিয়ে যান'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: Theme.of(context).primaryColor),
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
                            'সাইন আপ করার সুবিধা:',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildFeatureItem(
                            Icons.cloud_sync,
                            'Google Drive এ ডেটা সিঙ্ক',
                            'আপনার ক্যালকুলেশন ইতিহাস এবং টুডু তালিকা সংরক্ষণ করুন',
                          ),
                          const SizedBox(height: 12),
                          _buildFeatureItem(
                            Icons.devices,
                            'মাল্টি-ডিভাইস অ্যাক্সেস',
                            'যেকোনো ডিভাইস থেকে আপনার ডেটা অ্যাক্সেস করুন',
                          ),
                          const SizedBox(height: 12),
                          _buildFeatureItem(
                            Icons.backup,
                            'স্বয়ংক্রিয় ব্যাকআপ',
                            'আপনার ডেটা নিরাপদে সংরক্ষিত থাকবে',
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // লগইন লিঙ্ক
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'ইতিমধ্যে অ্যাকাউন্ট আছে? ',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        child: Text(
                          'লগইন করুন',
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        ),
                      

                    
                    const SizedBox(height: 32),
                    ]
                  ),
                ]
                ),
              ),
            ),
          ),
        ),
      ),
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
