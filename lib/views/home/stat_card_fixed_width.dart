import 'package:flutter/material.dart';

class StatCardFixedWidth extends StatelessWidget {
  final Widget child;
  const StatCardFixedWidth({required this.child, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 180, child: child);
  }
}
