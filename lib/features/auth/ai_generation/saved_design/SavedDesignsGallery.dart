import 'package:flutter/material.dart';
import 'saved_design_service.dart';
import 'Saveddesignscreen.dart';

class SavedDesignsGallery extends StatefulWidget {
  const SavedDesignsGallery({super.key});

  @override
  State<SavedDesignsGallery> createState() => _SavedDesignsGalleryState();
}

class _SavedDesignsGalleryState extends State<SavedDesignsGallery> {
  List<SavedDesign> allDesigns = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDesigns();
  }

  Future<void> _fetchDesigns() async {
    final designs = await SavedDesignService.getAllDesigns();
    setState(() {
      allDesigns = designs;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6EFE7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB8895A),
        title: const Text('My Gallery', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : allDesigns.isEmpty
          ? const Center(child: Text("No designs found!"))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.8,
              ),
              itemCount: allDesigns.length,
              itemBuilder: (context, index) {
                final design = allDesigns[index];
                return _buildGalleryCard(design);
              },
            ),
    );
  }

  Widget _buildGalleryCard(SavedDesign design) {
    return GestureDetector(
      onTap: () => _showFullScreenImage(design.generatedImageUrl),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(15),
                ),
                child: Image.network(
                  design.generatedImageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.broken_image,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    design.roomType,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                    onPressed: () async {
                      await SavedDesignService.deleteDesign(design.id);
                      _fetchDesigns();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFullScreenImage(String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(child: Image.network(url)),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
