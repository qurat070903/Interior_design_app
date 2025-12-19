import 'package:flutter/material.dart';

class RoomTypeScreen extends StatefulWidget {
  const RoomTypeScreen({super.key});

  @override
  State<RoomTypeScreen> createState() => _RoomTypeScreenState();
}

class _RoomTypeScreenState extends State<RoomTypeScreen> {
  final List<String> roomTypes = [
    "Bedroom",
    "Kitchen",
    "Dining Room",
    "Bathroom",
    "Living Room",
    "Kids Room",
  ];

  String? selectedRoomType;

  final Color mainColor = const Color(0xFFB8895A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Room Type"),
        centerTitle: true,
        backgroundColor: mainColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        itemCount: roomTypes.length,
        itemBuilder: (context, index) {
          final type = roomTypes[index];
          final isSelected = selectedRoomType == type;

          return ListTile(
            title: Text(
              type,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? mainColor : Colors.black87,
              ),
            ),
            trailing: isSelected
                ? Icon(Icons.check_circle, color: mainColor)
                : const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              setState(() {
                selectedRoomType = type;
              });
            },
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: selectedRoomType == null
              ? null
              : () {
                  Navigator.pop(context, selectedRoomType);
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: mainColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            "Continue",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
