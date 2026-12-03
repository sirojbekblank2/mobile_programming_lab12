import 'package:flutter/material.dart';

import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.onTap,
    this.isFavourite = false,
    this.onFavouritePressed,
  });

  final Person person;
  final VoidCallback onTap;
  final bool isFavourite;
  final VoidCallback? onFavouritePressed;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const SizedBox(
            width: 52,
            height: 52,
            child: Icon(Icons.person, size: 32),
          ),
        ),
      ),
      title: Text(person.fullName),
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      trailing: IconButton(
        tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
        onPressed: onFavouritePressed,
        icon: Icon(
          isFavourite ? Icons.star : Icons.star_border,
          color: isFavourite ? Colors.amber : null,
        ),
      ),
      onTap: onTap,
    );
  }
}
