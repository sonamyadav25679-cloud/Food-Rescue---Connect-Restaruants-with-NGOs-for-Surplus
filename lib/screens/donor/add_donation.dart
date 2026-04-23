import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:overlay_support/overlay_support.dart';
import 'dart:io';
import '../../models/donation.dart';
import '../../models/user.dart';
import '../../providers/donation_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class AddDonationScreen extends StatefulWidget {
  const AddDonationScreen({super.key});

  @override
  State<AddDonationScreen> createState() => _AddDonationScreenState();
}

class _AddDonationScreenState extends State<AddDonationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _addressController = TextEditingController();
  final _pickupTimeController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  // Category-specific fields
  DonationCategory _selectedCategory = DonationCategory.food;
  String? _condition;
  
  // Food type for food donations
  String _selectedFoodType = 'Meals';
  final List<String> _foodTypes = ['Meals', 'Groceries', 'Fruits', 'Vegetables', 'Veg', 'Bakery', 'Other'];
  
  // Condition options for different categories
  final List<String> _clothesConditions = ['New', 'Used - Like New', 'Used - Good', 'Used - Fair'];
  final List<String> _medicineConditions = ['Sealed', 'Opened - Unused', 'Opened - Partially Used'];
  final List<String> _otherConditions = ['New', 'Used - Good', 'Used - Fair', 'Refurbished'];

  // Medicine-specific controllers
  final _dosageController = TextEditingController();
  final _manufacturerController = TextEditingController();
  final _storageRequirementsController = TextEditingController();
  bool _requiresPrescription = false;
  String? _selectedMedicineType;
  final List<String> _medicineTypes = ['Tablet', 'Capsule', 'Syrup', 'Injection', 'Ointment', 'Cream', 'Drops', 'Inhaler', 'Other'];

  // Clothes-specific controllers
  String? _selectedSize;
  String? _selectedGender;
  final _brandController = TextEditingController();
  final _materialController = TextEditingController();
  final _colorController = TextEditingController();
  String? _selectedAgeGroup;
  final List<String> _sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL', 'Free Size'];
  final List<String> _genders = ['Male', 'Female', 'Unisex'];
  final List<String> _ageGroups = ['Kids', 'Adults', 'All Ages', 'Elderly'];

  // Other materials-specific controllers
  final _materialTypeController = TextEditingController();
  final _dimensionsController = TextEditingController();
  final _otherBrandController = TextEditingController();
  final _otherColorController = TextEditingController();
  bool _isFunctional = true;
  final _additionalInfoController = TextEditingController();
  final List<String> _materialTypes = ['Books', 'Electronics', 'Furniture', 'Bedding', 'Kitchenware', 'Sports Equipment', 'Toys', 'Stationery', 'Other'];

  XFile? _selectedImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Set default category based on user role
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setDefaultCategory();
    });
  }

  void _setDefaultCategory() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.currentUser;
    if (user != null) {
      final allowedCategories = DonorPermissions.getCategoriesForRole(user.role);
      if (allowedCategories.isNotEmpty) {
        setState(() {
          _selectedCategory = allowedCategories.first;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _addressController.dispose();
    _pickupTimeController.dispose();
    // Dispose medicine controllers
    _dosageController.dispose();
    _manufacturerController.dispose();
    _storageRequirementsController.dispose();
    // Dispose clothes controllers
    _brandController.dispose();
    _materialController.dispose();
    _colorController.dispose();
    // Dispose other material controllers
    _materialTypeController.dispose();
    _dimensionsController.dispose();
    _otherBrandController.dispose();
    _otherColorController.dispose();
    _additionalInfoController.dispose();
    super.dispose();
  }

  Future<void> _selectPickupTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _pickupTimeController.text = picked.format(context);
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_selectedImage != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Remove Image', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.of(context).pop();
                  setState(() {
                    _selectedImage = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  String _getQuantityUnit() {
    switch (_selectedCategory) {
      case DonationCategory.food:
        return 'servings';
      case DonationCategory.clothes:
        return 'pieces';
      case DonationCategory.otherMaterials:
        return 'items';
    }
  }

  List<String> _getConditionOptions() {
    switch (_selectedCategory) {
      case DonationCategory.food:
        return [];
      case DonationCategory.clothes:
        return _clothesConditions;
      case DonationCategory.otherMaterials:
        return _otherConditions;
    }
  }

  String? _validateExpiryDate() {
    return null;
  }

  Future<void> _submitDonation() async {
    // Validate expiry date for medicines
    final expiryError = _validateExpiryDate();
    if (expiryError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(expiryError)),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final donationProvider = Provider.of<DonationProvider>(context, listen: false);

      if (userProvider.currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not logged in')),
        );
        return;
      }

      // For demo purposes, use a placeholder image or the selected image path
      String imageUrl = 'https://via.placeholder.com/300x200?text=Donation';
      if (_selectedImage != null) {
        imageUrl = 'https://via.placeholder.com/300x200?text=Image+Selected';
      }

      // Create category-specific details
      ClothesDetails? clothesDetails;
      OtherMaterialDetails? otherMaterialDetails;

      if (_selectedCategory == DonationCategory.clothes) {
        clothesDetails = ClothesDetails(
          size: _selectedSize,
          gender: _selectedGender,
          brand: _brandController.text.isNotEmpty ? _brandController.text : null,
          material: _materialController.text.isNotEmpty ? _materialController.text : null,
          color: _colorController.text.isNotEmpty ? _colorController.text : null,
          ageGroup: _selectedAgeGroup,
        );
      } else if (_selectedCategory == DonationCategory.otherMaterials) {
        otherMaterialDetails = OtherMaterialDetails(
          materialType: _materialTypeController.text.isNotEmpty ? _materialTypeController.text : null,
          dimensions: _dimensionsController.text.isNotEmpty ? _dimensionsController.text : null,
          brand: _otherBrandController.text.isNotEmpty ? _otherBrandController.text : null,
          color: _otherColorController.text.isNotEmpty ? _otherColorController.text : null,
          isFunctional: _isFunctional,
          additionalInfo: _additionalInfoController.text.isNotEmpty ? _additionalInfoController.text : null,
        );
      }

      final donation = Donation(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        quantity: int.parse(_quantityController.text.trim()),
        foodType: _selectedFoodType,
        pickupTime: _pickupTimeController.text.trim(),
        address: _addressController.text.trim(),
        imageUrl: imageUrl,
        status: DonationStatus.available,
        donorId: userProvider.currentUser!.uid,
        donorName: userProvider.currentUser!.name,
        category: _selectedCategory,
        condition: _condition,
        clothesDetails: clothesDetails,
        otherMaterialDetails: otherMaterialDetails,
      );

      await donationProvider.addDonation(donation, context);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Donation added successfully!')),
        );

        // Show in-app notification for NGOs (simulated)
        showSimpleNotification(
          Text('New ${_selectedCategory.displayName} Donation Available!', 
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          subtitle: Text('${donation.title} from ${donation.donorName} is now available', 
            style: const TextStyle(color: Colors.white)),
          background: Colors.green.shade600,
          duration: const Duration(seconds: 4),
          leading: Icon(_getCategoryIcon(_selectedCategory), color: Colors.white),
        );

        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding donation: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  IconData _getCategoryIcon(DonationCategory category) {
    switch (category) {
      case DonationCategory.food:
        return Icons.restaurant;
      case DonationCategory.clothes:
        return Icons.checkroom;
      case DonationCategory.otherMaterials:
        return Icons.inventory_2;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.currentUser;
    final allowedCategories = user != null 
        ? DonorPermissions.getCategoriesForRole(user.role)
        : <DonationCategory>[DonationCategory.food];

    return Scaffold(
      appBar: AppBar(
        title: Text('Add ${_selectedCategory.displayName} Donation'),
        backgroundColor: AppColors.primaryPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category Selection (if user has access to multiple categories)
              if (allowedCategories.length > 1) ...[
                const Text(
                  'Donation Category',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<DonationCategory>(
                  value: _selectedCategory,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                  items: allowedCategories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Row(
                        children: [
                          Icon(_getCategoryIcon(category), size: 20),
                          const SizedBox(width: 8),
                          Text(category.displayName),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value!;
                      _condition = null;
                    });
                  },
                ),
                const SizedBox(height: 20),
              ],

              // Title Field
              const Text(
                'Donation Title',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: _getTitleHint(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Food Type Dropdown (only for food category)
              if (_selectedCategory == DonationCategory.food) ...[
                const Text(
                  'Food Type',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedFoodType,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                  items: _foodTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedFoodType = value!;
                    });
                  },
                ),
                const SizedBox(height: 20),
              ],

              // Condition Dropdown (for clothes, medicine, other materials)
              if (_selectedCategory != DonationCategory.food && _getConditionOptions().isNotEmpty) ...[
                const Text(
                  'Condition',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _condition,
                  decoration: InputDecoration(
                    hintText: 'Select condition',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                  items: _getConditionOptions().map((condition) {
                    return DropdownMenuItem(
                      value: condition,
                      child: Text(condition),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _condition = value;
                    });
                  },
                  validator: (value) {
                    if (_selectedCategory != DonationCategory.food && value == null) {
                      return 'Please select condition';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
              ],

              // Category-specific details for Clothes
              if (_selectedCategory == DonationCategory.clothes) ...[
                const Text(
                  'Clothing Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Size
                const Text(
                  'Size',
                  style: TextStyle(fontSize: 14, color: AppColors.onSurfaceSecondary),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedSize,
                  decoration: InputDecoration(
                    hintText: 'Select size',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                  items: _sizes.map((size) {
                    return DropdownMenuItem(value: size, child: Text(size));
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedSize = value);
                  },
                ),
                const SizedBox(height: 12),
                
                // Gender
                const Text(
                  'Gender',
                  style: TextStyle(fontSize: 14, color: AppColors.onSurfaceSecondary),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  decoration: InputDecoration(
                    hintText: 'Select gender',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                  items: _genders.map((gender) {
                    return DropdownMenuItem(value: gender, child: Text(gender));
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedGender = value);
                  },
                ),
                const SizedBox(height: 12),
                
                // Age Group
                const Text(
                  'Age Group',
                  style: TextStyle(fontSize: 14, color: AppColors.onSurfaceSecondary),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedAgeGroup,
                  decoration: InputDecoration(
                    hintText: 'Select age group',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                  items: _ageGroups.map((age) {
                    return DropdownMenuItem(value: age, child: Text(age));
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedAgeGroup = value);
                  },
                ),
                const SizedBox(height: 12),
                
                // Brand
                const Text(
                  'Brand (Optional)',
                  style: TextStyle(fontSize: 14, color: AppColors.onSurfaceSecondary),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _brandController,
                  decoration: InputDecoration(
                    hintText: 'e.g., Nike, Raymond',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Material
                const Text(
                  'Material (Optional)',
                  style: TextStyle(fontSize: 14, color: AppColors.onSurfaceSecondary),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _materialController,
                  decoration: InputDecoration(
                    hintText: 'e.g., Cotton, Polyester, Wool',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Color
                const Text(
                  'Color (Optional)',
                  style: TextStyle(fontSize: 14, color: AppColors.onSurfaceSecondary),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _colorController,
                  decoration: InputDecoration(
                    hintText: 'e.g., Blue, Red, Black',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Category-specific details for Other Materials
              if (_selectedCategory == DonationCategory.otherMaterials) ...[
                const Text(
                  'Material Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Material Type
                const Text(
                  'Material Type',
                  style: TextStyle(fontSize: 14, color: AppColors.onSurfaceSecondary),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _materialTypeController.text.isEmpty ? null : _materialTypeController.text,
                  decoration: InputDecoration(
                    hintText: 'Select material type',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                  items: _materialTypes.map((type) {
                    return DropdownMenuItem(value: type, child: Text(type));
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _materialTypeController.text = value ?? '');
                  },
                ),
                const SizedBox(height: 12),
                
                // Dimensions
                const Text(
                  'Dimensions (Optional)',
                  style: TextStyle(fontSize: 14, color: AppColors.onSurfaceSecondary),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _dimensionsController,
                  decoration: InputDecoration(
                    hintText: 'e.g., 10x20x5 cm',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Brand
                const Text(
                  'Brand (Optional)',
                  style: TextStyle(fontSize: 14, color: AppColors.onSurfaceSecondary),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _otherBrandController,
                  decoration: InputDecoration(
                    hintText: 'e.g., Sony, Samsung, Apple',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Color
                const Text(
                  'Color (Optional)',
                  style: TextStyle(fontSize: 14, color: AppColors.onSurfaceSecondary),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _otherColorController,
                  decoration: InputDecoration(
                    hintText: 'e.g., Silver, Black, White',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Is Functional
                SwitchListTile(
                  title: const Text('Functional'),
                  subtitle: const Text('Is the item in working condition?'),
                  value: _isFunctional,
                  onChanged: (value) {
                    setState(() => _isFunctional = value);
                  },
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 12),
                
                // Additional Info
                const Text(
                  'Additional Information (Optional)',
                  style: TextStyle(fontSize: 14, color: AppColors.onSurfaceSecondary),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _additionalInfoController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Any additional details about the item',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                ),
                const SizedBox(height: 20),
              ], 

              // Image Picker
              const Text(
                'Photo (Optional)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.divider,
                      width: 2,
                      style: _selectedImage != null ? BorderStyle.solid : BorderStyle.none,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.cardBackground,
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [AppColors.primaryPurple.withOpacity(0.2), AppColors.primaryBlue.withOpacity(0.2)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: const Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.image,
                                        size: 40,
                                        color: AppColors.primaryPurple,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Image Selected',
                                        style: TextStyle(
                                          color: AppColors.primaryPurple,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.8),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_circle,
                                    color: AppColors.primaryPurple,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate,
                              size: 40,
                              color: AppColors.primaryPurple.withOpacity(0.5),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap to add photo',
                              style: TextStyle(
                                color: AppColors.onSurfaceSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 20),

              // Quantity Field
              const Text(
                'Quantity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'e.g., 10',
                  suffixText: _getQuantityUnit(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter quantity';
                  }
                  final quantity = int.tryParse(value.trim());
                  if (quantity == null || quantity <= 0) {
                    return 'Please enter a valid quantity';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Pickup Time Field
              const Text(
                'Pickup Time',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _pickupTimeController,
                readOnly: true,
                onTap: _selectPickupTime,
                decoration: InputDecoration(
                  hintText: 'Select pickup time',
                  suffixIcon: const Icon(Icons.access_time),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please select pickup time';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Address Field
              const Text(
                'Pickup Address',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _addressController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Enter pickup address',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter pickup address';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Description Field
              const Text(
                'Description',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: _getDescriptionHint(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 32),

              // Submit Button
              CustomButton(
                text: _isLoading ? 'Adding Donation...' : 'Add Donation',
                onPressed: _isLoading ? null : _submitDonation,
                isLoading: _isLoading,
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  String _getTitleHint() {
    switch (_selectedCategory) {
      case DonationCategory.food:
        return 'e.g., Fresh Vegetable Platter';
      case DonationCategory.clothes:
        return 'e.g., Winter Jackets, Size M';
      case DonationCategory.otherMaterials:
        return 'e.g., School Books, Blankets';
    }
  }

  String _getDescriptionHint() {
    switch (_selectedCategory) {
      case DonationCategory.food:
        return 'Describe the food items, freshness, etc.';
      case DonationCategory.clothes:
        return 'Describe the clothing items, size, material, etc.';
      case DonationCategory.otherMaterials:
        return 'Describe the materials, condition, usage, etc.';
    }
  }
}
