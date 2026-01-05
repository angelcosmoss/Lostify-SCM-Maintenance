import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/user_service.dart';
import 'item_details_screen.dart';
import 'item_details_from_claim_screen.dart';
import 'report_data.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();

  String _userRole = 'student';
  String _selectedType = 'found';
  
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _filteredReports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchReports(); 
    _searchController.addListener(_runLocalFilter);
    _loadUserRole();
  }

  // FETCH REPORTS
  Future<void> _fetchReports() async {
    setState(() => _isLoading = true);
    
    try {
      final res = await supabase
          .from('reports')
          .select()
          .eq('status', 'active') 
          .eq('report_type', _selectedType)
          .order('created_at', ascending: false);

      setState(() {
        _reports = List<Map<String, dynamic>>.from(res);
        _filteredReports = _reports;
        _isLoading = false;
      });
      
      if (_searchController.text.isNotEmpty) {
        _runLocalFilter();
      }
      
    } catch (e) {
      debugPrint('SEARCH FETCH ERROR: $e');
      setState(() => _isLoading = false);
    }
  }

  // LOCAL TEXT FILTER
  void _runLocalFilter() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _filteredReports = _reports.where((item) {
        final title = item['title'].toString().toLowerCase();
        final brand = (item['brand'] ?? '').toString().toLowerCase();
        return title.contains(query) || brand.contains(query);
      }).toList();
    });
  }

  Future<void> _loadUserRole() async {
    final role = await UserService.getUserRole();
    setState(() {
      _userRole = role;
    });
  }

  // VISUAL SEARCH
  Future<void> _performVisualSearch() async {
    final picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);
    if (photo == null) return;

    try {
      final inputImage = InputImage.fromFilePath(photo.path);
      final labeler = ImageLabeler(
        options: ImageLabelerOptions(confidenceThreshold: 0.5),
      );

      final labels = await labeler.processImage(inputImage);
      labeler.close();

      if (labels.isNotEmpty) {
        setState(() {
          _searchController.text = labels.first.label;
        });
        _runLocalFilter();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Detected: ${labels.first.label}")),
        );
      }
    } catch (e) {
      debugPrint("Visual Search Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchBar(),
                    const SizedBox(height: 20),
                    _buildBanner(),
                    const SizedBox(height: 15),
                    
                    _buildTypeToggles(),
                    const SizedBox(height: 20),
                    
                    _buildResults(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SEARCH BAR
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(30),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          icon: const Icon(Icons.search, color: Colors.grey),
          hintText: _selectedType == 'found' 
              ? "Search found items..." 
              : "Search lost reports...",
          border: InputBorder.none,
          suffixIcon: IconButton(
            icon: const Icon(Icons.center_focus_weak, color: Colors.blue),
            onPressed: _performVisualSearch,
          ),
        ),
      ),
    );
  }

  // BANNER
  Widget _buildBanner() {
    return Center(
      child: Text(
        "What have you lost today?",
        style: GoogleFonts.deliciousHandrawn(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // TOGGLE BUTTONS
  Widget _buildTypeToggles() {
    return Row(
      children: [
        Expanded(
          child: _buildToggleButton("Found Items", 'found'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildToggleButton("Lost Items", 'lost'),
        ),
      ],
    );
  }

  Widget _buildToggleButton(String title, String type) {
    final bool isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () {
        if (_selectedType != type) {
          setState(() {
            _selectedType = type;
          });
          _fetchReports();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(10),
          border: isSelected 
              ? Border.all(color: Colors.black)
              : Border.all(color: Colors.transparent),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // RESULTS
  Widget _buildResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filteredReports.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.search_off, size: 40, color: Colors.grey.shade300),
              const SizedBox(height: 10),
              Text(
                _selectedType == 'found' 
                  ? "No found items match." 
                  : "No lost reports match.",
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 0.7,
      ),
      itemCount: _filteredReports.length,
      itemBuilder: (context, index) {
        final item = _filteredReports[index];
        final reportItem = ReportItem.fromMap(item);

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => 
                _userRole == 'staff'
                ? ItemDetailsScreenFromClaim(item: reportItem)
                : ItemDetailsScreen(item: reportItem),
              ),
            );
          },
          child: _buildBelongingItem(
            reportItem.title,
            reportItem.brand ?? 'Unknown',
            reportItem.imageUrl,
          ),
        );
      },
    );
  }

  Widget _buildBelongingItem(
    String title,
    String brand,
    String? imageUrl,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Colors.grey.shade200,
            ),
            child: imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (c, o, s) => const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  )
                : const Center(
                    child: Icon(
                      Icons.image,
                      size: 40,
                      color: Colors.grey,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          brand,
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }
}