import 'package:flutter/material.dart';
import 'package:dgi_dashboard/screens/home_images/home_images_screen.dart';
import 'package:dgi_dashboard/screens/work/work_screen.dart';
import 'package:dgi_dashboard/screens/clientele/clientele_screen.dart';
import 'package:dgi_dashboard/screens/enquiries/enquiries_screen.dart';
import 'package:dgi_dashboard/screens/newsletter/newsletter_screen.dart';

import 'package:dgi_dashboard/screens/categories/categories_screen.dart';
import 'package:dgi_dashboard/screens/services/services_screen.dart';
import 'package:dgi_dashboard/screens/hero_videos/hero_videos_screen.dart';

class DashboardContentWidget extends StatelessWidget {
  final String selectedMenu;

  const DashboardContentWidget({super.key, required this.selectedMenu});

  @override
  Widget build(BuildContext context) {
    switch (selectedMenu) {
      case 'Work':
        return const WorkScreen(key: ValueKey('work-screen'));
      case 'Clientele':
        return const ClienteleScreen(key: ValueKey('clientele-screen'));
      case 'Enquiries':
        return const EnquiriesScreen(key: ValueKey('enquiries-screen'));
      case 'Categories':
        return const CategoriesScreen(key: ValueKey('categories-screen'));
      case 'Services':
        return const ServicesScreen(key: ValueKey('services-screen'));
      case 'Hero video':
        return const HeroVideosScreen(key: ValueKey('hero-videos-screen'));
      case 'Home images':
        return const HomeImagesScreen(key: ValueKey('home-images-screen'));
      case 'Newsletter':
        return const NewsletterScreen(key: ValueKey('newsletter-screen'));
      default:
        return const WorkScreen(key: ValueKey('work-screen'));
    }
  }
}
