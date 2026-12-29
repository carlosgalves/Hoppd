import 'package:domain/accounts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Removes the session from this browser, even without a connection (UC-BO-02).
Future<void> signOutOfBackoffice(BuildContext context) {
  return SignOut(context.read<AccountRepository>())(allDevices: false);
}
