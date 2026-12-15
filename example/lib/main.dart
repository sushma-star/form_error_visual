// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'account_form_page.dart';
import 'app_colors.dart';
import 'app_strings.dart';
import 'card_payment_page.dart';
import 'checkout_page.dart';

void main() => runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: AppColors.seed,
          inputDecorationTheme:
              const InputDecorationTheme(border: OutlineInputBorder()),
        ),
        home: const HomePage(),
      ),
    );

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          CheckoutPage(),
          CardPaymentPage(),
          AccountFormPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_shipping_outlined),
            label: AppStrings.checkout,
          ),
          NavigationDestination(
            icon: Icon(Icons.credit_card),
            label: AppStrings.payment,
          ),
          NavigationDestination(
            icon: Icon(Icons.person_add_alt),
            label: AppStrings.account,
          ),
        ],
      ),
    );
  }
}
