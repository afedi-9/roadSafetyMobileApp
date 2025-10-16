import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildFAQItem(
            'How do I report a hazard?',
            'Tap the "Report Hazard" button on the dashboard, select the hazard type, add a description, and submit.',
          ),
          _buildFAQItem(
            'How does fatigue detection work?',
            'The app monitors your driving patterns and alerts you when it detects signs of fatigue, such as irregular steering or long driving hours.',
          ),
          _buildFAQItem(
            'How do I view my trip history?',
            'Go to the main menu and select "Trip History" to view your past trips and statistics.',
          ),
          const Divider(),
          const SizedBox(height: 16),
          const Text(
            'Contact Support',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Email Support'),
            subtitle: const Text('support@roadsafetygh.com'),
            onTap: () => _launchURL('mailto:support@roadsafetygh.com'),
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text('Call Support'),
            subtitle: const Text('+233 XX XXX XXXX'),
            onTap: () => _launchURL('tel:+233XXXXXXXXX'),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Visit Our Website'),
            subtitle: const Text('www.roadsafetygh.com'),
            onTap: () => _launchURL('https://www.roadsafetygh.com'),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return ExpansionTile(
      title: Text(
        question,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(answer),
        ),
      ],
    );
  }
}
