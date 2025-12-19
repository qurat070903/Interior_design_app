import 'package:flutter/material.dart';

class ColorHelper {
  static Color getColorFromName(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      case 'brown':
        return Colors.brown;
      case 'grey':
      case 'gray':
        return Colors.grey;
      case 'white':
        return Colors.white;
      case 'black':
        return Colors.black;
      case 'yellow':
        return Colors.yellow;
      case 'orange':
        return Colors.orange;
      case 'purple':
        return Colors.purple;
      case 'pink':
        return Colors.pink;
      case 'cyan':
        return Colors.cyan;
      case 'teal':
        return Colors.teal;
      case 'indigo':
        return Colors.indigo;
      case 'lime':
        return Colors.lime;
      case 'amber':
        return Colors.amber;
      case 'deep orange':
        return Colors.deepOrange;
      case 'deep purple':
        return Colors.deepPurple;
      case 'light blue':
        return Colors.lightBlue;
      case 'light green':
        return Colors.lightGreen;
      case 'blue grey':
        return Colors.blueGrey;
      case 'warm colors':
        return Colors.orange.shade400;
      case 'cool colors':
        return Colors.blue.shade400;
      case 'neutral colors':
        return Colors.grey.shade400;
      case 'bold colors':
        return Colors.red.shade400;
      case 'pastel colors':
        return Colors.pink.shade200;
      case 'monochrome':
        return Colors.grey.shade600;
      case 'earth tones':
        return Colors.brown.shade400;
      case 'natural colors':
        return Colors.green.shade300;
      default:
        return Colors.grey.shade300;
    }
  }

  static String getColorDescription(String colorStyle) {
    switch (colorStyle.toLowerCase()) {
      case 'natural colors':
      case 'natural':
        return 'Use warm beige, cream, soft browns, and earth tones. Natural wood finishes, light neutrals, and organic color palette';
      case 'warm colors':
      case 'warm':
        return 'Use warm oranges, reds, yellows, terracotta, and gold tones. Create cozy and inviting atmosphere with rich warm hues';
      case 'cool colors':
      case 'cool':
        return 'Use blues, greens, purples, and cool grays. Create calm and serene atmosphere with cool color palette';
      case 'neutral colors':
      case 'neutral':
        return 'Use whites, grays, beiges, and taupes. Minimalist and sophisticated neutral color scheme';
      case 'bold colors':
      case 'bold':
        return 'Use vibrant and saturated colors like deep blues, emerald greens, rich burgundy. Strong color statements with bold accents';
      case 'pastel colors':
      case 'pastel':
        return 'Use soft pinks, baby blues, mint greens, lavender, and pale yellows. Light and airy pastel palette';
      case 'monochrome':
        return 'Use single color in various shades and tones. Create sophisticated monochromatic scheme with depth through different values';
      case 'earth tones':
      case 'earthy':
        return 'Use browns, tans, ochres, olive greens, and rust colors. Natural earth-inspired color palette';
      default:
        return 'Apply the specified $colorStyle color palette throughout the interior design with proper color coordination';
    }
  }
}
