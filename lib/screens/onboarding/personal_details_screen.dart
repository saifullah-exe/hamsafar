import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:provider/provider.dart';
import 'package:hamsafar/viewmodels/onboarding_viewmodel.dart';
import 'package:hamsafar/screens/onboarding/family_bio_screen.dart';


const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);
const Color kLightPlaceholder = Color(0xFFFFE9F1);

class PersonalDetailsScreen extends StatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  
  late TextEditingController _heightController;
  late TextEditingController _cityController;
  late TextEditingController _countryController;
  late TextEditingController _professionController;
  String? _selectedEducation;

  final List<String> _educationOptions = [
    'High School',
    'Bachelor\'s Degree',
    'Master\'s Degree',
    'PhD',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final viewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    _heightController = TextEditingController(text: viewModel.height ?? '');
    _cityController = TextEditingController(text: viewModel.city ?? '');
    _countryController = TextEditingController(text: viewModel.country ?? '');
    _professionController = TextEditingController(
      text: viewModel.profession ?? '',
    );
    _selectedEducation = viewModel.education;
  }

  @override
  void dispose() {
    _heightController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _professionController.dispose();
    super.dispose();
  }

  
  void _handleNext() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      final onboardingViewModel = Provider.of<OnboardingViewModel>(
        context,
        listen: false,
      );
      onboardingViewModel.updatePersonalDetails(
        newHeight: _heightController.text.trim(),
        newCity: _cityController.text.trim(),
        newCountry: _countryController.text.trim(),
        newProfession: _professionController.text.trim(),
        newEducation: _selectedEducation,
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const FamilyBioScreen()),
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
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.center, 
              children: [
                
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: kLightPlaceholder,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 0.7, 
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
                    Icons.person_outline,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),

                
                const Text(
                  'Personal Details',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tell us more about yourself',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 40),

                
                TextFormField(
                  controller: _heightController,
                  enabled: !_isLoading,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'),
                    ),
                  ],
                  decoration: _inputDecoration(
                    label: 'Height (cm)',
                    hint: 'Enter your height in centimeters',
                    icon: Icons.height,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your height';
                    }
                    final height = double.tryParse(value);
                    if (height == null) return 'Please enter a valid number';
                    if (height < 100 || height > 250) {
                      return 'Please enter a realistic height (100-250 cm)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _cityController,
                  enabled: !_isLoading,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    label: 'City',
                    hint: 'Enter your city',
                    icon: Icons.location_city,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your city';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _countryController,
                  enabled: !_isLoading,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    label: 'Country',
                    hint: 'Enter your country',
                    icon: Icons.flag_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your country';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _professionController,
                  enabled: !_isLoading,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    label: 'Profession',
                    hint: 'Enter your profession',
                    icon: Icons.work_outline,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your profession';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  initialValue: _selectedEducation,
                  decoration: _inputDecoration(
                    label: 'Education',
                    hint:
                        'Select your education level', 
                    icon: Icons.school_outlined,
                  ),
                  items: _educationOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: _isLoading
                      ? null
                      : (String? newValue) {
                          setState(() {
                            _selectedEducation = newValue;
                          });
                        },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select your education level';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 40), 
                
                SizedBox(
                  width: 250,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleNext,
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
    );
  }

  
  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: kPrimaryPink),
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
        horizontal: 12.0,
      ),
    );
  }
}
