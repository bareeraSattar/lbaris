import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  Future<void> _openMaps(String query) async {
    final Uri appUri = Uri.parse('geo:0,0?q=$query');
    final Uri webUri =
        Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');

    if (await canLaunchUrl(appUri)) {
      await launchUrl(appUri, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore Nearby')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _card(Icons.place, 'Nearby Landmarks',
                () => _openMaps('nearby landmarks')),
            _card(Icons.restaurant, 'Restaurants',
                () => _openMaps('restaurants near me')),
            _card(Icons.local_hospital, 'Hospitals',
                () => _openMaps('hospitals near me')),
            _card(Icons.school, 'Education',
                () => _openMaps('schools near me')),
            const Spacer(),
            FilledButton.icon(
              icon: const Icon(Icons.directions),
              label: const Text('Open Navigation'),
              onPressed: () => _openMaps('directions'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(IconData icon, String title, VoidCallback onTap) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
