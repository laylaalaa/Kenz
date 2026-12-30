import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/l10n/app_localizations.dart';
import 'package:Kenz/features/auth/presentation/screens/cubit/auth_cubit.dart';
import 'package:Kenz/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  final ImagePicker _imagePicker = ImagePicker();
  String? _selectedImagePath;
  int? _selectedAvatarIndex;

  // Country Code
  Map<String, String> _selectedCountry = {
    'name': 'Egypt',
    'code': '+20',
    'flag': '🇪🇬',
  };

  static const List<Map<String, String>> _countries = [
    {'name': 'Egypt', 'code': '+20', 'flag': '🇪🇬'},
    {'name': 'Saudi Arabia', 'code': '+966', 'flag': '🇸🇦'},
    {'name': 'UAE', 'code': '+971', 'flag': '🇦🇪'},
    {'name': 'Kuwait', 'code': '+965', 'flag': '🇰🇼'},
    {'name': 'Qatar', 'code': '+974', 'flag': '🇶🇦'},
    {'name': 'Bahrain', 'code': '+973', 'flag': '🇧🇭'},
    {'name': 'Oman', 'code': '+968', 'flag': '🇴🇲'},
    {'name': 'Jordan', 'code': '+962', 'flag': '🇯🇴'},
    {'name': 'USA', 'code': '+1', 'flag': '🇺🇸'},
    {'name': 'UK', 'code': '+44', 'flag': '🇬🇧'},
    {'name': 'Nigeria', 'code': '+234', 'flag': '🇳🇬'},
  ];

  // Date of Birth & Gender
  DateTime? _selectedBirthDate;
  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    final authCubit = context.read<AuthCubit>();
    final user = authCubit.userData;

    _selectedImagePath = authCubit.profileImagePath ?? user['imagePath'];
    _selectedAvatarIndex = authCubit.avatarIndex ?? user['avatarIndex'] as int?;

    String firstName = '';
    String lastName = '';
    if (user['name'] is Map) {
      firstName = user['name']['firstname'] ?? '';
      lastName = user['name']['lastname'] ?? '';
    } else if (user['name'] != null) {
      final names = user['name'].toString().split(' ');
      firstName = names.isNotEmpty ? names[0] : '';
      lastName = names.length > 1 ? names.sublist(1).join(' ') : '';
    }

    _firstNameController = TextEditingController(text: firstName);
    _lastNameController = TextEditingController(text: lastName);
    _usernameController = TextEditingController(text: user['username'] ?? '');
    _emailController = TextEditingController(text: user['email'] ?? '');
    _phoneController = TextEditingController(text: user['phone'] ?? '');

    if (user['countryCode'] != null) {
      final found = _countries.firstWhere(
        (c) => c['code'] == user['countryCode'],
        orElse: () => _countries[0],
      );
      _selectedCountry = found;
    }

    if (user['birthDate'] != null && user['birthDate'].toString().isNotEmpty) {
      try {
        _selectedBirthDate = DateTime.parse(user['birthDate']);
      } catch (_) {}
    }

    if (user['gender'] != null) {
      _selectedGender = user['gender'];
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (pickedFile != null && mounted) {
        setState(() {
          _selectedImagePath = pickedFile.path;
          _selectedAvatarIndex = null;
        });
        context.read<AuthCubit>().updateProfileImage(
          imagePath: pickedFile.path,
          avatarIndex: null,
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not pick image')));
    }
  }

  void _selectAvatarPreset(int index) {
    setState(() {
      _selectedImagePath = null;
      _selectedAvatarIndex = index;
    });
    context.read<AuthCubit>().updateProfileImage(
      imagePath: null,
      avatarIndex: index,
    );
  }

  void _resetToDefaultAvatar() {
    setState(() {
      _selectedImagePath = null;
      _selectedAvatarIndex = null;
    });
    context.read<AuthCubit>().updateProfileImage(
      imagePath: null,
      avatarIndex: null,
    );
  }

  void _showImagePickerSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return GlassSurface(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          blurIntensity: 20,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Change Profile Photo',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Choose from Gallery'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Take a Photo'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickImage(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'Or choose an avatar',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 60,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: kAvatarPresets.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, index) {
                      final isSelected =
                          _selectedImagePath == null &&
                          (_selectedAvatarIndex ?? 0) == index;
                      return GestureDetector(
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _selectAvatarPreset(index);
                        },
                        child: UserAvatar(
                          size: 56,
                          avatarIndex: index,
                          borderColor: isSelected
                              ? const Color(0xff4E0189)
                              : Colors.grey.shade400,
                          borderWidth: isSelected ? 3 : 1.5,
                        ),
                      );
                    },
                  ),
                ),
                if (_selectedImagePath != null || _selectedAvatarIndex != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: ListTile(
                      leading: const Icon(Icons.refresh, color: Colors.red),
                      title: const Text(
                        'Reset to Default Avatar',
                        style: TextStyle(color: Colors.red),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _resetToDefaultAvatar();
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }

  void _showCountryPickerSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return GlassSurface(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          blurIntensity: 20,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.select_country,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _countries.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final country = _countries[index];
                      final isSelected =
                          _selectedCountry['code'] == country['code'];
                      return ListTile(
                        leading: Text(
                          country['flag']!,
                          style: const TextStyle(fontSize: 24),
                        ),
                        title: Text(
                          country['name']!,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        trailing: Text(
                          country['code']!,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? const Color(0xffC084FC)
                                : Colors.grey.shade500,
                          ),
                        ),
                        onTap: () {
                          setState(() {
                            _selectedCountry = country;
                          });
                          Navigator.pop(sheetContext);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }

  Future<void> _pickBirthDate() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final initialDate = _selectedBirthDate ?? DateTime(2000, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1940),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? const ColorScheme.dark(
                    primary: Color(0xff4E0189),
                    onPrimary: Colors.white,
                    surface: Color(0xff1E1E1E),
                    onSurface: Colors.white,
                  )
                : const ColorScheme.light(
                    primary: Color(0xff4E0189),
                    onPrimary: Colors.white,
                    onSurface: Colors.black,
                  ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedBirthDate = picked;
      });
    }
  }

  void _showGenderPickerSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return GlassSurface(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          blurIntensity: 20,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.select_gender,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: const Icon(Icons.male, color: Colors.blue, size: 28),
                  title: Text(
                    AppLocalizations.of(context)!.male,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  trailing: _selectedGender == 'Male'
                      ? const Icon(Icons.check_circle, color: Color(0xff4E0189))
                      : null,
                  onTap: () {
                    setState(() => _selectedGender = 'Male');
                    Navigator.pop(sheetContext);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.female,
                    color: Colors.pink,
                    size: 28,
                  ),
                  title: Text(
                    AppLocalizations.of(context)!.female,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  trailing: _selectedGender == 'Female'
                      ? const Icon(Icons.check_circle, color: Color(0xff4E0189))
                      : null,
                  onTap: () {
                    setState(() => _selectedGender = 'Female');
                    Navigator.pop(sheetContext);
                  },
                ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }

  void _saveProfile() {
    if (_formKey.currentState?.validate() ?? false) {
      final authCubit = context.read<AuthCubit>();
      authCubit.updateUserProfile(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        countryCode: _selectedCountry['code'] ?? '+20',
        birthDate: _selectedBirthDate?.toIso8601String(),
        gender: _selectedGender,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.profile_updated),
          backgroundColor: const Color(0xff4E0189),
          duration: const Duration(seconds: 2),
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background Gradient Header
          Container(
            height: MediaQuery.of(context).size.height * 0.35,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xff4E0189),
                  Color(0xff7B2CBF),
                  Color(0xff9D4EDD),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Header Back Button
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      GlassSurface(
                        borderRadius: BorderRadius.circular(10),
                        blurIntensity: 12,
                        opacity: 0.25,
                        tintColor: Colors.black,
                        elevated: false,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        AppLocalizations.of(context)!.edit_profile,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // Profile Picture Avatar
                GestureDetector(
                  onTap: _showImagePickerSheet,
                  child: Stack(
                    children: [
                      UserAvatar(
                        size: 110,
                        imagePath: _selectedImagePath,
                        avatarIndex: _selectedAvatarIndex,
                        borderColor: Colors.white,
                        borderWidth: 3,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Color(0xff4E0189),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Form Container
                Expanded(
                  child: GlassSurface(
                    width: double.infinity,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    blurIntensity: 18,
                    opacity: isDark ? 0.68 : 0.85,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    'First Name',
                                    _firstNameController,
                                    '',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildTextField(
                                    'Last Name',
                                    _lastNameController,
                                    '',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              'Username',
                              _usernameController,
                              '',
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              'Email',
                              _emailController,
                              '',
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 16),

                            // Phone Number Field with Country Selector
                            _buildPhoneField(),
                            const SizedBox(height: 16),

                            // Date of Birth Picker Field
                            _buildDatePickerField(),
                            const SizedBox(height: 16),

                            // Gender Selector Field
                            _buildGenderPickerField(),
                            const SizedBox(height: 28),

                            // Save Changes Button
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _saveProfile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xff4E0189),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(26),
                                  ),
                                  elevation: 2,
                                ),
                                child: Text(
                                  AppLocalizations.of(context)!.save_changes,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Change Password Option Button
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Password reset link sent to your email.',
                                      ),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: isDark
                                        ? const Color(0xffC084FC)
                                        : const Color(0xff4E0189),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                                icon: Icon(
                                  Icons.lock_outline,
                                  color: isDark
                                      ? const Color(0xffC084FC)
                                      : const Color(0xff4E0189),
                                  size: 18,
                                ),
                                label: Text(
                                  AppLocalizations.of(context)!.change_password,
                                  style: TextStyle(
                                    color: isDark
                                        ? const Color(0xffC084FC)
                                        : const Color(0xff4E0189),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.grey[300] : Colors.grey[700],
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        GlassSurface(
          borderRadius: BorderRadius.circular(14),
          blurIntensity: 12,
          elevated: false,
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            style: TextStyle(color: isDark ? Colors.white : Colors.black),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: isDark
                      ? const Color(0xffC084FC)
                      : const Color(0xff4E0189),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.phone_number,
          style: TextStyle(
            color: isDark ? Colors.grey[300] : Colors.grey[700],
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        GlassSurface(
          borderRadius: BorderRadius.circular(14),
          blurIntensity: 12,
          elevated: false,
          child: Row(
            children: [
              GestureDetector(
                onTap: _showCountryPickerSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xff1E1E1E)
                        : Colors.grey.shade100,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(14),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedCountry['flag']!,
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _selectedCountry['code']!,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 28,
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
              ),
              Expanded(
                child: TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                  decoration: InputDecoration(
                    hintText: '100 123 4567',
                    hintStyle: TextStyle(
                      color: isDark
                          ? Colors.grey.shade500
                          : Colors.grey.shade400,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDatePickerField() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text = _selectedBirthDate != null
        ? _formatDate(_selectedBirthDate!)
        : AppLocalizations.of(context)!.select_date;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.date_of_birth,
          style: TextStyle(
            color: isDark ? Colors.grey[300] : Colors.grey[700],
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: _pickBirthDate,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                      color: isDark
                          ? const Color(0xffC084FC)
                          : const Color(0xff4E0189),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: 15,
                        color: _selectedBirthDate != null
                            ? (isDark ? Colors.white : Colors.black)
                            : Colors.grey.shade400,
                        fontWeight: _selectedBirthDate != null
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderPickerField() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final genderText = _selectedGender != null
        ? (_selectedGender == 'Male'
              ? AppLocalizations.of(context)!.male
              : AppLocalizations.of(context)!.female)
        : AppLocalizations.of(context)!.select_gender;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.gender,
          style: TextStyle(
            color: isDark ? Colors.grey[300] : Colors.grey[700],
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: _showGenderPickerSheet,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      _selectedGender == 'Female' ? Icons.female : Icons.male,
                      size: 22,
                      color: _selectedGender == 'Female'
                          ? Colors.pink
                          : (isDark
                                ? const Color(0xffC084FC)
                                : const Color(0xff4E0189)),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      genderText,
                      style: TextStyle(
                        fontSize: 15,
                        color: _selectedGender != null
                            ? (isDark ? Colors.white : Colors.black)
                            : Colors.grey.shade400,
                        fontWeight: _selectedGender != null
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
