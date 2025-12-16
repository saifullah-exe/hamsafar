import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hamsafar/viewmodels/onboarding_viewmodel.dart';
import 'package:hamsafar/screens/onboarding/gender_screen.dart';

const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);
const Color kLightPlaceholder = Color(0xFFFFE9F1);

class AgeScreen extends StatefulWidget {
  const AgeScreen({super.key});

  @override
  State<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends State<AgeScreen>
    with SingleTickerProviderStateMixin {
  late FixedExtentScrollController _scrollController;
  late int _selectedAge;
  bool _isLoading = false;
  late AnimationController _confettiController;
  bool _showConfetti = false;

  @override
  void initState() {
    super.initState();
    final initialAge = Provider.of<OnboardingViewModel>(
      context,
      listen: false,
    ).age;
    _selectedAge = initialAge;
    final initialIndex = initialAge - 18;
    _scrollController = FixedExtentScrollController(initialItem: initialIndex);
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _showConfettiEffect() {
    setState(() {
      _showConfetti = true;
    });
    _confettiController.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _showConfetti = false;
        });
      }
    });
  }

  void _handleContinue() {
    setState(() {
      _isLoading = true;
    });
    Provider.of<OnboardingViewModel>(
      context,
      listen: false,
    ).updateAge(_selectedAge);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const GenderScreen()),
    );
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 5,
                    child: _isLoading
                        ? const LinearProgressIndicator(
                            backgroundColor: kLightPlaceholder,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              kPrimaryPink,
                            ),
                          )
                        : Container(color: Colors.transparent),
                  ),
                  const SizedBox(height: 20),

                  Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_showConfetti)
                        ...List.generate(30, (index) {
                          final random = Random(index * 137);
                          final angle = random.nextDouble() * 2 * pi;
                          final startRadius = 20.0;
                          final endRadius = 100.0 + random.nextDouble() * 50.0;
                          final color = [
                            kPrimaryPink,
                            kAccentPink,
                            Colors.white,
                            Colors.orangeAccent,
                            Colors.lightBlueAccent,
                          ][random.nextInt(5)];
                          final size = 6.0 + random.nextDouble() * 6.0;
                          final shape = random.nextBool()
                              ? BoxShape.circle
                              : BoxShape.rectangle;

                          return AnimatedBuilder(
                            animation: _confettiController,
                            builder: (context, child) {
                              final progress = Curves.easeOutQuad.transform(
                                _confettiController.value,
                              );
                              final currentRadius =
                                  startRadius +
                                  (endRadius - startRadius) * progress;
                              final xOffset = currentRadius * cos(angle);
                              final yOffset = currentRadius * sin(angle);
                              final opacity = 1.0 - progress;
                              final rotation =
                                  progress *
                                  pi *
                                  2 *
                                  (random.nextBool() ? 1 : -1);

                              return Transform.translate(
                                offset: Offset(xOffset, yOffset),
                                child: Transform.rotate(
                                  angle: rotation,
                                  child: Opacity(
                                    opacity: opacity > 0 ? opacity : 0,
                                    child: Container(
                                      width: size,
                                      height: size,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: shape,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        }),

                      GestureDetector(
                        onTap: _showConfettiEffect,
                        child: Container(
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
                            Icons.cake_outlined,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    'How old are you?',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your age will be displayed on your profile',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 40),

                  Container(
                    height: 150,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: kPrimaryPink.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chevron_left,
                          color: Colors.grey.shade400,
                          size: 30,
                        ),
                        const SizedBox(width: 10),

                        Expanded(
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: ListWheelScrollView.useDelegate(
                              controller: _scrollController,
                              itemExtent: 65,
                              perspective: 0.005,
                              diameterRatio: 2.0,
                              physics: const FixedExtentScrollPhysics(),
                              onSelectedItemChanged: (index) {
                                setState(() {
                                  _selectedAge = 18 + index;
                                });
                              },
                              childDelegate: ListWheelChildBuilderDelegate(
                                builder: (context, index) {
                                  if (index < 0 || index > 82) {
                                    return const SizedBox.shrink();
                                  }
                                  final age = 18 + index;
                                  final isSelected = age == _selectedAge;

                                  double opacity =
                                      1.0 -
                                      (index - _scrollController.initialItem)
                                              .abs() *
                                          0.4;
                                  opacity = opacity.clamp(0.2, 1.0);

                                  return RotatedBox(
                                    quarterTurns: 1,
                                    child: Center(
                                      child: AnimatedDefaultTextStyle(
                                        duration: const Duration(
                                          milliseconds: 150,
                                        ),
                                        style: TextStyle(
                                          fontSize: isSelected ? 44 : 30,
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                          color: isSelected
                                              ? kPrimaryPink
                                              : Colors.grey.shade600
                                                    .withOpacity(opacity),
                                        ),
                                        child: Text('$age'),
                                      ),
                                    ),
                                  );
                                },
                                childCount: 83,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),
                        Icon(
                          Icons.chevron_right,
                          color: Colors.grey.shade400,
                          size: 30,
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    child: Text(
                      'You must be 18 or older to use Hamsafar',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  SizedBox(
                    width: 250,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _handleContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryPink,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: kAccentPink.withOpacity(0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                        elevation: 5,
                        shadowColor: kShadowColor,
                      ),
                      child: const Text(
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
    );
  }
}
