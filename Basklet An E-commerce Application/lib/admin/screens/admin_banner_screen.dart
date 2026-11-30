import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/api_config.dart';
import '../models/admin_banner_model.dart';
import '../services/admin_service.dart';

class AdminBannerScreen extends StatefulWidget {
  const AdminBannerScreen({super.key});

  @override
  State<AdminBannerScreen> createState() => _AdminBannerScreenState();
}

class _AdminBannerScreenState extends State<AdminBannerScreen> {
  final ImagePicker _picker = ImagePicker();

  List<AdminBannerModel> _banners = [];
  bool _isLoading = true;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _loadBanners();
  }

  Future<void> _loadBanners() async {
    setState(() => _isLoading = true);

    try {
      final response = await AdminService.getBanners();

      final loadedBanners = response.map((item) {
        return AdminBannerModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        _banners = loadedBanners;
        _banners.sort(
              (a, b) => a.displayOrder.compareTo(b.displayOrder),
        );
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      _showMessage(error.toString());
    }
  }

  String _getContentType(String filename) {
    final extension = filename.split('.').last.toLowerCase();

    switch (extension) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'jpg':
      case 'jpeg':
      default:
        return 'image/jpeg';
    }
  }

  String _getImageUrl(String imageUrl) {
    if (imageUrl.startsWith('http://') ||
        imageUrl.startsWith('https://')) {
      return imageUrl;
    }

    return Uri.parse(ApiConfig.baseUrl).resolve(imageUrl).toString();
  }

  Future<void> _addBanner() async {
    if (_isBusy) return;

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (image == null) return;

      setState(() => _isBusy = true);

      final bytes = await image.readAsBytes();
      final filename = image.name.isNotEmpty
          ? image.name
          : image.path.split('/').last;

      final uploadResponse = await AdminService.uploadBannerImage(
        bytes: bytes,
        filename: filename,
        contentType: _getContentType(filename),
      );

      final imageUrl = uploadResponse['image_url']?.toString();

      if (imageUrl == null || imageUrl.isEmpty) {
        throw Exception('Image upload did not return an image URL.');
      }

      await AdminService.createBanner(
        title: 'Banner ${DateTime.now().millisecondsSinceEpoch}',
        imageUrl: imageUrl,
        isActive: true,
        displayOrder: _banners.length,
      );

      if (!mounted) return;

      _showMessage('Banner added successfully.');
      await _loadBanners();
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _replaceBanner(AdminBannerModel banner) async {
    if (_isBusy) return;

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (image == null) return;

      setState(() => _isBusy = true);

      final bytes = await image.readAsBytes();
      final filename = image.name.isNotEmpty
          ? image.name
          : image.path.split('/').last;

      final uploadResponse = await AdminService.uploadBannerImage(
        bytes: bytes,
        filename: filename,
        contentType: _getContentType(filename),
      );

      final imageUrl = uploadResponse['image_url']?.toString();

      if (imageUrl == null || imageUrl.isEmpty) {
        throw Exception('Image upload did not return an image URL.');
      }

      await AdminService.updateBanner(
        bannerId: banner.id,
        imageUrl: imageUrl,
      );

      if (!mounted) return;

      _showMessage('Banner image replaced successfully.');
      await _loadBanners();
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _toggleBanner(AdminBannerModel banner) async {
    if (_isBusy) return;

    setState(() => _isBusy = true);

    try {
      await AdminService.updateBannerStatus(
        banner.id,
        !banner.isActive,
      );

      if (!mounted) return;

      _showMessage(
        banner.isActive
            ? 'Banner deactivated.'
            : 'Banner activated.',
      );

      await _loadBanners();
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _deleteBanner(AdminBannerModel banner) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Banner'),
          content: const Text(
            'Are you sure you want to delete this banner?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted || _isBusy) return;

    setState(() => _isBusy = true);

    try {
      await AdminService.deleteBanner(banner.id);

      if (!mounted) return;

      _showMessage('Banner deleted successfully.');
      await _loadBanners();
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _changeOrder(int index, int direction) async {
    if (_isBusy) return;

    final newIndex = index + direction;

    if (newIndex < 0 || newIndex >= _banners.length) return;

    final reordered = List<AdminBannerModel>.from(_banners);

    final selected = reordered.removeAt(index);
    reordered.insert(newIndex, selected);

    setState(() {
      _isBusy = true;
      _banners = reordered;
    });

    try {
      for (int i = 0; i < reordered.length; i++) {
        await AdminService.updateBanner(
          bannerId: reordered[i].id,
          displayOrder: i,
        );
      }

      if (!mounted) return;

      _showMessage('Banner order updated.');
      await _loadBanners();
    } catch (error) {
      if (!mounted) return;

      _showMessage(error.toString());
      await _loadBanners();
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildBannerCard(AdminBannerModel banner, int index) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 18),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE6D8F2)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                _getImageUrl(banner.imageUrl),
                width: double.infinity,
                fit: BoxFit.fitWidth,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    width: double.infinity,
                    color: const Color(0xFFF0E5FF),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.broken_image_outlined,
                      size: 42,
                      color: Color(0xFF81758F),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: banner.isActive
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    banner.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      color: banner.isActive
                          ? Colors.green.shade800
                          : Colors.red.shade700,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Move up',
                  onPressed: _isBusy || index == 0
                      ? null
                      : () => _changeOrder(index, -1),
                  icon: const Icon(Icons.arrow_upward),
                ),
                IconButton(
                  tooltip: 'Move down',
                  onPressed: _isBusy || index == _banners.length - 1
                      ? null
                      : () => _changeOrder(index, 1),
                  icon: const Icon(Icons.arrow_downward),
                ),
              ],
            ),
            const Divider(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _isBusy
                      ? null
                      : () => _replaceBanner(banner),
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Replace image'),
                ),
                OutlinedButton.icon(
                  onPressed: _isBusy
                      ? null
                      : () => _toggleBanner(banner),
                  icon: Icon(
                    banner.isActive
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  label: Text(
                    banner.isActive ? 'Deactivate' : 'Activate',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _isBusy
                      ? null
                      : () => _deleteBanner(banner),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Banner Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF7C3DB5),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading || _isBusy ? null : _loadBanners,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Home Screen Banners',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF54218B),
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Upload and manage the images displayed on the customer home screen.',
                            style: TextStyle(
                              color: Color(0xFF81758F),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _isBusy ? null : _addBanner,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('Add Banner'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7C3DB5),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (_isBusy) const LinearProgressIndicator(
                  color: Color(0xFF7C3DB5),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _isLoading
                      ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF7C3DB5),
                    ),
                  )
                      : _banners.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.photo_library_outlined,
                          size: 65,
                          color: Color(0xFFDCC5F2),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No banners uploaded yet.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF81758F),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _isBusy ? null : _addBanner,
                          icon: const Icon(Icons.add),
                          label: const Text('Upload First Banner'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                            const Color(0xFF7C3DB5),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                      : ListView.builder(
                    itemCount: _banners.length,
                    itemBuilder: (context, index) {
                      return _buildBannerCard(
                        _banners[index],
                        index,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}