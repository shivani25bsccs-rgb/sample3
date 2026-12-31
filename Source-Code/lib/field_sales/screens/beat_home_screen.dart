import 'package:material_ui/material_ui.dart';

class BeatHomeScreen extends StatelessWidget {
  const BeatHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Today\'s beat')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Card(
            child: ListTile(
              leading: Icon(Icons.route),
              title: Text('Beat route'),
              subtitle: Text('Assign customers and sequence before going live'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.location_on_outlined),
              title: Text('Check-in'),
              subtitle: Text('Add GPS capture and visit proof later'),
            ),
          ),
        ],
      ),
    );
  }
}
