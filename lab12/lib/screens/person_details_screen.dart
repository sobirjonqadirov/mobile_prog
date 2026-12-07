import 'package:flutter/material.dart';

import '../models/person.dart';
import '../widgets/favourite_star.dart';
import '../widgets/favourite_note.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({super.key, required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final birthday = MaterialLocalizations.of(context)
        .formatMediumDate(person.birthday);
    final details = {
      'Email': person.email,
      'Phone': person.phone,
      'Address': '${person.city}, ${person.postcode}, ${person.country}',
      'Birthday': '$birthday (age ${person.age})',
      'Coordinates': '${person.latitude}, ${person.longitude}',
    };
    return Scaffold(
      appBar: AppBar(
        title: const Text('Person details'),
        actions: [FavouriteStar(person: person)],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ClipOval(
                child: Image.network(
                  person.picture,
                  width: 144,
                  height: 144,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.square(
                        dimension: 144,
                        child: Icon(Icons.person, size: 80),
                      ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              person.fullName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            FavouriteNote(uuid: person.uuid),
            for (final entry in details.entries)
              ListTile(
                title: Text(entry.key),
                subtitle: SelectableText(entry.value),
              ),
          ],
        ),
      ),
    );
  }
}
