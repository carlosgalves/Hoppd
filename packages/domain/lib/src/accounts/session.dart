import 'package:equatable/equatable.dart';

/// Who is signed in on this device.
final class Session extends Equatable {
  const new({required this.userId, required this.isAdmin});

  final String userId;
  final bool isAdmin;

  @override
  List<Object?> get props => [userId, isAdmin];
}
