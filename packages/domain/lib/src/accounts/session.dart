import 'package:equatable/equatable.dart';

/// Who is signed in on this device.
final class Session extends Equatable {
  const new({required this.userId, required this.isAdmin, this.email = ''});

  final String userId;
  final bool isAdmin;
  final String email;

  @override
  List<Object?> get props => [userId, isAdmin, email];
}
