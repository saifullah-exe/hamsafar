import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}


class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200), 
      vsync: this,
    );
    
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn, 
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, 
        statusBarIconBrightness: Brightness.dark, 
      ),
    );

    return Scaffold(
      backgroundColor: kSplashBackground, 
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    
                    Container(
                      width: 150, 
                      height: 150,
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
                        Icons.favorite, 
                        size: 80,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 30), 

                    
                    const Text(
                      'Hamsafar',
                      style: TextStyle(
                        fontSize: 44, 
                        fontWeight: FontWeight.bold,
                        color: kPrimaryPink, 
                        letterSpacing: 2.5, 
                      ),
                    ),
                    const SizedBox(height: 10), 

                    
                    Text(
                      'Find Your Perfect Match',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade700, 
                        letterSpacing: 0.5,
                        fontWeight: FontWeight.w400, 
                      ),
                    ),
                    
                  ],
                ),
              ),
            ),

            
            const Positioned(
              left: 0,
              right: 0,
              bottom: 60, 
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(kPrimaryPink), 
                  strokeWidth: 3.5, 
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}