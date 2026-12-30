import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/l10n/app_localizations.dart';
import 'package:Kenz/features/auth/presentation/screens/cubit/auth_cubit.dart';
import 'package:Kenz/view_models/cart_view_model.dart';
import 'package:Kenz/view_models/notifications_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

enum PaymentMethod { paypal, creditCard, cash }

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  PaymentMethod _selectedPayment = PaymentMethod.creditCard;
  final double _discount = 4.0;
  final double _deliveryCharges = 2.0;

  void _showAddPaymentMethodSheet() {
    final cardNumberController = TextEditingController();
    final cardHolderController = TextEditingController();
    final expiryController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return GlassSurface(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          blurIntensity: 20,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(sheetContext).viewInsets.bottom + 20,
            ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.add_new_payment_method,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: cardNumberController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Card Number',
                  prefixIcon: const Icon(Icons.credit_card),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: cardHolderController,
                decoration: InputDecoration(
                  labelText: 'Card Holder Name',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: expiryController,
                keyboardType: TextInputType.datetime,
                decoration: InputDecoration(
                  labelText: 'Expiry Date (MM/YY)',
                  prefixIcon: const Icon(Icons.calendar_today_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff5C42E2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    setState(() {
                      _selectedPayment = PaymentMethod.creditCard;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('New card added successfully!'),
                      ),
                    );
                  },
                  child: Text(AppLocalizations.of(context)!.save),
                ),
              ),
            ],
          ),
        ),
        );
      },
    );
  }

  void _processCheckout(double total) {
    final cart = context.read<CartViewModel>();
    final notificationsVm = context.read<NotificationsViewModel>();

    notificationsVm.addNotification(
      title: AppLocalizations.of(context)!.order_success,
      body:
          'Your order of \$${total.toStringAsFixed(2)} has been placed successfully.',
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: GlassSurface(
            borderRadius: BorderRadius.circular(24),
            blurIntensity: 22,
            padding: const EdgeInsets.all(24),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xff5C42E2).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xff5C42E2),
                  size: 64,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)!.order_success,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)!.order_success_msg,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GlassPrimaryButton(
                height: 48,
                borderRadius: 14,
                backgroundColor: const Color(0xff5C42E2),
                onPressed: () {
                  cart.clearCart();
                  Navigator.pop(dialogContext); // Close dialog
                  Navigator.pop(context); // Back from checkout screen
                },
                child: Text(
                  AppLocalizations.of(context)!.continue_shopping,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authCubit = context.watch<AuthCubit>();
    final cart = context.watch<CartViewModel>();

    final itemsCount = cart.totalItemCount > 0 ? cart.totalItemCount : 3;
    final subtotal = cart.totalAmount > 0 ? cart.totalAmount : 423.0;
    final total = (subtotal - _discount + _deliveryCharges).clamp(0.0, 99999.0);

    final addressTitle =
        authCubit.location ?? '325 15th Eighth Avenue, NewYork';
    const addressSubtitle = 'Saepe eaque fugiat ea voluptatum veniam.';
    const deliveryTimeText = '6:00 pm, Wednesday 20';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  GlassSurface(
                    borderRadius: BorderRadius.circular(24),
                    blurIntensity: 12,
                    elevated: false,
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.checkout,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // Balance for back button
                ],
              ),
              const SizedBox(height: 28),

              // Delivery Address Item
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xff5C42E2).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: Color(0xff5C42E2),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          addressTitle,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          addressSubtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Delivery Time Item
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.access_time_filled,
                      color: Colors.blue,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    deliveryTimeText,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Order Summary Card
              GlassSurface(
                padding: const EdgeInsets.all(20),
                borderRadius: BorderRadius.circular(18),
                blurIntensity: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.order_summary,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSummaryRow(
                      AppLocalizations.of(context)!.items,
                      '$itemsCount',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),
                    _buildSummaryRow(
                      AppLocalizations.of(context)!.subtotal,
                      '\$${subtotal.toStringAsFixed(0)}',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),
                    _buildSummaryRow(
                      AppLocalizations.of(context)!.discount,
                      '\$${_discount.toStringAsFixed(0)}',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),
                    _buildSummaryRow(
                      AppLocalizations.of(context)!.delivery_charges,
                      '\$${_deliveryCharges.toStringAsFixed(0)}',
                      isDark: isDark,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(height: 1),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.total,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        Text(
                          '\$${total.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? const Color(0xff8066FF)
                                : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Choose Payment Method Header
              Text(
                AppLocalizations.of(context)!.choose_payment_method,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 14),

              // Payment Method Options
              _buildPaymentOption(
                method: PaymentMethod.paypal,
                title: AppLocalizations.of(context)!.paypal,
                icon: Image.network(
                  'https://upload.wikimedia.org/wikipedia/commons/thumb/b/b5/PayPal.svg/200px-PayPal.svg.png',
                  width: 22,
                  height: 22,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.account_balance_wallet,
                    color: Colors.blue,
                    size: 22,
                  ),
                ),
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _buildPaymentOption(
                method: PaymentMethod.creditCard,
                title: AppLocalizations.of(context)!.credit_card,
                icon: const Icon(
                  Icons.credit_card,
                  color: Colors.blueAccent,
                  size: 22,
                ),
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _buildPaymentOption(
                method: PaymentMethod.cash,
                title: AppLocalizations.of(context)!.cash,
                icon: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.amber,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.attach_money,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                isDark: isDark,
              ),
              const SizedBox(height: 18),

              // Add New Payment Method
              GestureDetector(
                onTap: _showAddPaymentMethodSheet,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.add_new_payment_method,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xff1E1E1E)
                            : const Color(0xffF2F2F7),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 18,
                        color: Color(0xff5C42E2),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Main Checkout Button
              GlassPrimaryButton(
                height: 56,
                borderRadius: 28,
                backgroundColor: const Color(0xff5C42E2),
                onPressed: () => _processCheckout(total),
                child: Text(
                  AppLocalizations.of(context)!.checkout,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    required bool isDark,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentOption({
    required PaymentMethod method,
    required String title,
    required Widget icon,
    required bool isDark,
  }) {
    final isSelected = _selectedPayment == method;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedPayment = method);
      },
      child: GlassSurface(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        borderRadius: BorderRadius.circular(14),
        blurIntensity: 12,
        opacity: isSelected
            ? (isDark ? 0.35 : 0.16)
            : (isDark ? 0.56 : 0.72),
        tintColor: isSelected
            ? const Color(0xff5C42E2)
            : (isDark ? const Color(0xff1E1E1E) : Colors.white),
        elevated: false,
        child: Row(
          children: [
            SizedBox(width: 28, child: Center(child: icon)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? const Color(0xff5C42E2).withValues(alpha: 0.15)
                    : (isDark
                          ? const Color(0xff2C2C2E)
                          : const Color(0xffF2F2F7)),
                border: isSelected
                    ? Border.all(color: const Color(0xff5C42E2), width: 1.5)
                    : null,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Color(0xff5C42E2))
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
