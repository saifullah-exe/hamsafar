import 'package:flutter/material.dart';
import '../../services/stripe_service.dart';
import '../../theme/colors.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int selected = 0; // 0: None, 1: Monthly, 2: Annual

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Premium Access", style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.kPrimaryPink,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Icon(Icons.workspace_premium, size: 80, color: AppColors.kPrimaryPink),
              const SizedBox(height: 10),
              const Text("Unlock Calls & Unlimited Swipes", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              
              // Monthly Option
              _buildOptionCard(1, "Monthly", "Rs 499", "Billed every month"),
              const SizedBox(height: 15),
              // Annual Option
              _buildOptionCard(2, "Annual (Save 25%)", "Rs 4449", "Billed annually"),
              
              const SizedBox(height: 40),
              
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: selected == 0 
                    ? null 
                    : () {
                        // Call Stripe Service
                        StripeService.instance.makePayment();
                      },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.kPrimaryPink,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[300],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                  child: const Text("Proceed to Pay", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard(int index, String title, String price, String sub) {
    bool isSelected = selected == index;
    return GestureDetector(
      onTap: () => setState(() => selected = index),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? AppColors.kPrimaryPink.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.kPrimaryPink : Colors.grey.shade300,
            width: 2,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(sub, style: TextStyle(color: Colors.grey[600])),
              ],
            ),
            Text(price, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.kPrimaryPink)),
          ],
        ),
      ),
    );
  }
}