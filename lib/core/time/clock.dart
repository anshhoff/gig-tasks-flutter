import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Now" is injected so date-section logic can be tested with a fixed clock.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
