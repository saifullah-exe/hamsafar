import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hamsafar/viewmodels/onboarding_viewmodel.dart';
import 'package:hamsafar/screens/onboarding/marital_status_screen.dart';


const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);
const Color kLightPlaceholder = Color(0xFFFFE9F1);

class FamilyBioScreen extends StatefulWidget {
  const FamilyBioScreen({super.key});

  @override
  State<FamilyBioScreen> createState() => _FamilyBioScreenState();
}

class _FamilyBioScreenState extends State<FamilyBioScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  late TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    final viewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    _bioController = TextEditingController(text: viewModel.familyInfo ?? '');
  }

  @override
  void dispose() {
    _bioController.dispose();
    super.dispose();
  }

  
  void _handleContinue() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      final onboardingViewModel = Provider.of<OnboardingViewModel>(
        context,
        listen: false,
      );
      onboardingViewModel.updateFamilyBio(_bioController.text.trim());
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const MaritalStatusScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSplashBackground,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kPrimaryPink),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 0),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom -
                  kToolbarHeight,
            ),
            child: IntrinsicHeight(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: kLightPlaceholder,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: 0.8, 
                        child: Container(
                          decoration: BoxDecoration(
                            color: kPrimaryPink,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [kPrimaryPink, kAccentPink],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: kShadowColor,
                            blurRadius: 25,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.family_restroom,
                        size: 50,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),

                    
                    const Text(
                      'Tell us about yourself',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Share a bit about your family and yourself',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 40),

                    
                    TextFormField(
                      controller: _bioController,
                      enabled: !_isLoading,
                      maxLines: 7, 
                      maxLength: 500,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: _inputDecoration(
                        
                        label: 'About You & Your Family',
                        hint:
                            'Tell us about yourself, your family, values, etc...',
                        
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please share something about yourself';
                        }
                        if (value.trim().length < 50) {
                          return 'Please write at least 50 characters';
                        }
                        return null;
                      },
                    ),
                    const Spacer(), 

                    const SizedBox(height: 20), 
                    
                    SizedBox(
                      width: 250,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryPink,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: kAccentPink.withOpacity(0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          elevation: _isLoading ? 0 : 5,
                          shadowColor: kShadowColor,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Continue', 
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 40), 
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  
  
  InputDecoration _inputDecoration({
    required String label,
    required String hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      
      alignLabelWithHint: true,
      
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kPrimaryPink, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      filled: true,
      fillColor: Colors.white.withOpacity(0.8),
      
      contentPadding: const EdgeInsets.symmetric(
        vertical: 16.0,
        horizontal: 16.0,
      ),
    );
  }
}
