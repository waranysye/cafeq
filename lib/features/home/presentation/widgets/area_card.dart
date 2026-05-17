import 'package:flutter/material.dart';

class AreaCard extends StatelessWidget {
  final String title;
  final String image;

  const AreaCard({super.key, required this.title, required this.image});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,

      decoration: BoxDecoration(borderRadius: BorderRadius.circular(24)),

      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),

            child: Image.asset(
              image,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          Positioned(
            left: 20,
            bottom: 20,

            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
