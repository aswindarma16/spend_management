import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final numberFormatter = NumberFormat.decimalPattern('id_ID');

CircularProgressIndicator loadingProgressIndicator = CircularProgressIndicator(
  backgroundColor: Colors.black12,
  valueColor: const AlwaysStoppedAnimation<Color>(
    Colors.black,
  ),
);