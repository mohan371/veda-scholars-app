import 'package:flutter/material.dart';

class AppRadius {
  static const double s = 8.0;
  static const double m = 16.0; // standard border radius
  static const double l = 24.0;
  static const double full = 999.0;

  static const double card = m;
  static const double button = m;

  static BorderRadius get small => BorderRadius.circular(s);
  static BorderRadius get medium => BorderRadius.circular(m);
  static BorderRadius get large => BorderRadius.circular(l);
  static BorderRadius get circular => BorderRadius.circular(full);
}
