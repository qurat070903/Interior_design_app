import 'package:flutter/material.dart';

class ColorStyleScreen extends StatefulWidget {
  const ColorStyleScreen({super.key});

  @override
  State<ColorStyleScreen> createState() => _ColorStyleScreenState();
}

class _ColorStyleScreenState extends State<ColorStyleScreen> {
  // ✅ 50+ Colors with diverse palette
  final List<Map<String, dynamic>> colorOptions = [
    // Special "None" Option
    {'name': 'None', 'color': null, 'isNone': true},

    // Basic Colors
    {'name': 'White', 'color': Colors.white},
    {'name': 'Black', 'color': Colors.black},
    {'name': 'Grey', 'color': Colors.grey},
    {'name': 'Brown', 'color': Colors.brown},

    // Blues
    {'name': 'Light Blue', 'color': Colors.lightBlue},
    {'name': 'Blue', 'color': Colors.blue},
    {'name': 'Dark Blue', 'color': Colors.blue.shade900},
    {'name': 'Blue Grey', 'color': Colors.blueGrey},
    {'name': 'Cyan', 'color': Colors.cyan},
    {'name': 'Teal', 'color': Colors.teal},
    {'name': 'Indigo', 'color': Colors.indigo},

    // Greens
    {'name': 'Light Green', 'color': Colors.lightGreen},
    {'name': 'Green', 'color': Colors.green},
    {'name': 'Dark Green', 'color': Colors.green.shade900},
    {'name': 'Lime', 'color': Colors.lime},
    {'name': 'Olive', 'color': const Color(0xFF808000)},
    {'name': 'Forest Green', 'color': const Color(0xFF228B22)},

    // Reds & Pinks
    {'name': 'Red', 'color': Colors.red},
    {'name': 'Dark Red', 'color': Colors.red.shade900},
    {'name': 'Pink', 'color': Colors.pink},
    {'name': 'Light Pink', 'color': Colors.pink.shade100},
    {'name': 'Hot Pink', 'color': const Color(0xFFFF69B4)},
    {'name': 'Rose', 'color': const Color(0xFFFF007F)},
    {'name': 'Burgundy', 'color': const Color(0xFF800020)},

    // Purples
    {'name': 'Purple', 'color': Colors.purple},
    {'name': 'Deep Purple', 'color': Colors.deepPurple},
    {'name': 'Lavender', 'color': const Color(0xFFE6E6FA)},
    {'name': 'Violet', 'color': const Color(0xFFEE82EE)},
    {'name': 'Plum', 'color': const Color(0xFFDDA0DD)},

    // Oranges & Yellows
    {'name': 'Orange', 'color': Colors.orange},
    {'name': 'Deep Orange', 'color': Colors.deepOrange},
    {'name': 'Amber', 'color': Colors.amber},
    {'name': 'Yellow', 'color': Colors.yellow},
    {'name': 'Light Yellow', 'color': Colors.yellow.shade200},
    {'name': 'Gold', 'color': const Color(0xFFFFD700)},
    {'name': 'Peach', 'color': const Color(0xFFFFDAB9)},
    {'name': 'Coral', 'color': const Color(0xFFFF7F50)},

    // Browns & Earthy
    {'name': 'Light Brown', 'color': Colors.brown.shade300},
    {'name': 'Dark Brown', 'color': Colors.brown.shade900},
    {'name': 'Tan', 'color': const Color(0xFFD2B48C)},
    {'name': 'Beige', 'color': const Color(0xFFF5F5DC)},
    {'name': 'Khaki', 'color': const Color(0xFFF0E68C)},
    {'name': 'Sand', 'color': const Color(0xFFC2B280)},
    {'name': 'Terracotta', 'color': const Color(0xFFE2725B)},

    // Greys & Neutrals
    {'name': 'Light Grey', 'color': Colors.grey.shade300},
    {'name': 'Dark Grey', 'color': Colors.grey.shade800},
    {'name': 'Charcoal', 'color': const Color(0xFF36454F)},
    {'name': 'Silver', 'color': const Color(0xFFC0C0C0)},
    {'name': 'Slate', 'color': const Color(0xFF708090)},

    // Unique Colors
    {'name': 'Mint', 'color': const Color(0xFF98FF98)},
    {'name': 'Turquoise', 'color': const Color(0xFF40E0D0)},
    {'name': 'Aqua', 'color': const Color(0xFF00FFFF)},
    {'name': 'Navy', 'color': const Color(0xFF000080)},
    {'name': 'Maroon', 'color': const Color(0xFF800000)},
    {'name': 'Magenta', 'color': Colors.pinkAccent},
    {'name': 'Cream', 'color': const Color(0xFFFFFDD0)},
    {'name': 'Ivory', 'color': const Color(0xFFFFFFF0)},
    {'name': 'Salmon', 'color': const Color(0xFFFA8072)},
  ];

  String? selectedColorName;

  final Color mainColor = const Color(0xFFB8895A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6EFE7),
      appBar: AppBar(
        title: const Text("Select Color Style"),
        centerTitle: true,
        backgroundColor: mainColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Header Info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(Icons.palette, color: mainColor, size: 32),
                const SizedBox(height: 8),
                const Text(
                  "Choose your preferred color palette",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  selectedColorName ?? "No color selected",
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          // Color Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: colorOptions.length,
              itemBuilder: (context, index) {
                final option = colorOptions[index];
                final colorName = option['name'] as String;
                final color = option['color'] as Color?;
                final isNone = option['isNone'] as bool? ?? false;
                final isSelected = selectedColorName == colorName;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedColorName = colorName;
                    });
                    // Return color name instead of Color object
                    Navigator.pop(context, colorName);
                  },
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: isNone ? Colors.grey.shade200 : color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              width: isSelected ? 3 : 1.5,
                              color: isSelected
                                  ? mainColor
                                  : Colors.grey.shade400,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: mainColor.withOpacity(0.4),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: isNone
                              ? Center(
                                  child: Icon(
                                    Icons.block,
                                    color: Colors.grey.shade600,
                                    size: 20,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        colorName,
                        style: TextStyle(
                          fontSize: 9,
                          color: isSelected ? mainColor : Colors.grey.shade700,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Confirm Button (Optional - for better UX)
          if (selectedColorName != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, selectedColorName);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Confirm Selection: $selectedColorName',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
