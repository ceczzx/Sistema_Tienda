import 'package:flutter/material.dart';

/// Widget reutilizable para mostrar elementos de lista de productos/transacciones
class ProductTile extends StatelessWidget {
  final String name;
  final String subtitle;
  final String value;
  final Color valueColor;
  final Color? avatarColor;
  final IconData? icon;

  const ProductTile({
    super.key,
    required this.name,
    required this.subtitle,
    required this.value,
    this.valueColor = Colors.green,
    this.avatarColor = Colors.amber,
    this.icon = Icons.star,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: avatarColor,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: Text(
          value,
          style: TextStyle(color: valueColor, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
