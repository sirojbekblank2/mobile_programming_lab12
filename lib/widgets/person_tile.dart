
import 'package:flutter/material.dart';
import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.onTap,
  });

  final Person person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipOval(
  child: Image.network(
    person.thumbnail,
    width: 52,
    height: 52,
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) =>
        const SizedBox(
          width: 52,
          height: 52,
          child: Icon(Icons.person, size: 32),
        ),
  ),
),
      title: Text(person.fullName),
      subtitle: Text(
        '${person.city}, ${person.country} · ${person.nat}',
      ),
      onTap: onTap,
    );
  }
}
