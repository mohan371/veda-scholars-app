import 'package:flutter/material.dart';

import '../../features/students/students_screen.dart';
import '../../features/partners/partner_screen.dart';
import '../../features/contact/contact_screen.dart';

class AppRoutes {
  static const String students = '/students';
  static const String partner = '/partner';
  static const String contact = '/contact';

  static Map<String, WidgetBuilder> routes = {
    students: (context) => const StudentsScreen(),
    partner: (context) => const PartnerScreen(),
    contact: (context) => const ContactScreen(),
  };
}