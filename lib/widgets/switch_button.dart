
import 'package:flutter/material.dart';

class SwitchButton extends StatelessWidget {
  final VoidCallback onSwitch;

  const SwitchButton({
    super.key,
    required this.onSwitch,
  });

  @override
  Widget build(BuildContext context) {
    const Color purple = Color(0xFF3927D9);

    return Center(
      child: Material(
        color: purple,
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onSwitch,
          child: const Padding(
            padding: EdgeInsets.all(10),
            child: Icon(
              Icons.swap_vert,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}
