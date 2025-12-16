import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'consts.dart'; // Adjust path to your consts.dart

class StripeService {
  StripeService._();
  static final StripeService instance = StripeService._();

  Future<void> makePayment() async {
    print("makePayment called");
    try {
      // Example: 499 PKR
      String? result = await _createPayment(499, "pkr"); 
      
      if (result == null) {
        print("Payment creation failed");
        return;
      }

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: result,
          merchantDisplayName: "Humsafar",
          style: ThemeMode.light,
        ),
      );
      
      await processPayment();
    } catch (e) {
      print("Stripe Init Error: $e");
    }
  }

  Future<String?> _createPayment(int amount, String currency) async {
    try {
      final Dio dio = Dio();
      Map<String, String> data = {
        'amount': (amount * 100).toString(), // FIXED: Multiplier should be 100 for cents/paisa
        'currency': currency.toLowerCase(),
      };

      var response = await dio.post(
        "https://api.stripe.com/v1/payment_intents",
        data: data,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: {
            "Authorization": "Bearer $stripeSecKey",
          },
        ),
      );

      return response.data['client_secret'];
    } catch (e) {
      print("Error creating payment intent: $e");
      return null;
    }
  }

  Future<void> processPayment() async {
    try {
      await Stripe.instance.presentPaymentSheet();
      print("Payment Successful");
      // Add logic here to enable Premium features in Firebase
    } on StripeException catch (e) {
      print("Stripe Error: ${e.error.localizedMessage}");
    } catch (e) {
      print("General Error: $e");
    }
  }
}