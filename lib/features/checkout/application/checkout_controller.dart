import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PaymentMethod { cod, walletLocal }

class ShippingAddress {
  final String name;
  final String phone;
  final String line1;
  final String city;
  const ShippingAddress({required this.name, required this.phone, required this.line1, required this.city});
}

class CheckoutState {
  final ShippingAddress? address;
  final PaymentMethod? method;
  final String? paymentIntentId;
  final String? walletExtRef;
  final File? walletReceipt;
  final String? orderId;

  const CheckoutState({
    this.address,
    this.method,
    this.paymentIntentId,
    this.walletExtRef,
    this.walletReceipt,
    this.orderId,
  });

  CheckoutState copyWith({
    ShippingAddress? address,
    PaymentMethod? method,
    String? paymentIntentId,
    String? walletExtRef,
    File? walletReceipt,
    String? orderId,
  }) {
    return CheckoutState(
      address: address ?? this.address,
      method: method ?? this.method,
      paymentIntentId: paymentIntentId ?? this.paymentIntentId,
      walletExtRef: walletExtRef ?? this.walletExtRef,
      walletReceipt: walletReceipt ?? this.walletReceipt,
      orderId: orderId ?? this.orderId,
    );
  }
}

class CheckoutController extends StateNotifier<CheckoutState> {
  CheckoutController() : super(const CheckoutState());

  void setAddress(ShippingAddress a) => state = state.copyWith(address: a);
  void setPaymentMethod(PaymentMethod m) => state = state.copyWith(method: m);
  void setWalletData({String? extRef, File? receipt}) =>
      state = state.copyWith(walletExtRef: extRef, walletReceipt: receipt);

  void setIntent(String id) => state = state.copyWith(paymentIntentId: id);
  void setOrder(String id) => state = state.copyWith(orderId: id);

  void clear() => state = const CheckoutState();
}

final checkoutControllerProvider = StateNotifierProvider<CheckoutController, CheckoutState>(
  (_) => CheckoutController(),
);
