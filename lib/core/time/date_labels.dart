import 'package:intl/intl.dart';

final _short = DateFormat('EEE d MMM');

/// "Fri 4 Dec": the one date style used across the app.
String shortDate(DateTime date) => _short.format(date);
