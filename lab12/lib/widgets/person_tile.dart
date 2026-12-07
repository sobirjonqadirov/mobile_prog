import 'package:flutter/material.dart';

import '../models/person.dart';
import 'favourite_star.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.person, required this.onTap});

  final Person person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipOval(
        child: SizedBox.square(
          dimension: 48,
          child: Image.network(
            person.thumbnail,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.person);
            },
          ),
        ),
      ),
      title: Text(person.fullName),
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      trailing: FavouriteStar(person: person),
      onTap: onTap,
    );
  }
}
