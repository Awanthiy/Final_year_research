import 'package:flutter/material.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color textDark = Color(0xff1D2939);
  static const Color textGrey = Color(0xff667085);
  static const Color lightGreenBg = Color(0xffEEF8F1);
  static const Color pageBackground = Color(0xffF8FAF9);
  static const Color borderColor = Color(0xffE6EAE7);

  final _formKey = GlobalKey<FormState>();

  bool _isEditing = false;
  bool _isSaving = false;

  late final TextEditingController _fullNameController;
  late final TextEditingController _dateOfBirthController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;

  final String _farmerId = 'FRM00125';
  final String _nicNumber = '199512345678';

  Map<String, String> _savedValues = {};

  @override
  void initState() {
    super.initState();

    _fullNameController = TextEditingController(text: 'Kamal Perera');
    _dateOfBirthController = TextEditingController(text: '1995-05-12');
    _phoneController = TextEditingController(text: '+94 77 123 4567');
    _emailController =
        TextEditingController(text: 'kamal.perera@email.com');
    _addressController = TextEditingController(
      text: 'Hapugastenne, Nuwara Eliya, Sri Lanka',
    );

    _saveCurrentValues();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _dateOfBirthController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _saveCurrentValues() {
    _savedValues = {
      'fullName': _fullNameController.text,
      'dateOfBirth': _dateOfBirthController.text,
      'phone': _phoneController.text,
      'email': _emailController.text,
      'address': _addressController.text,
    };
  }

  void _restoreSavedValues() {
    _fullNameController.text = _savedValues['fullName'] ?? '';
    _dateOfBirthController.text = _savedValues['dateOfBirth'] ?? '';
    _phoneController.text = _savedValues['phone'] ?? '';
    _emailController.text = _savedValues['email'] ?? '';
    _addressController.text = _savedValues['address'] ?? '';
  }

  void _startEditing() {
    setState(() => _isEditing = true);
  }

  void _cancelEditing() {
    _restoreSavedValues();
    setState(() => _isEditing = false);
  }

  Future<void> _saveChanges() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    setState(() => _isSaving = true);

    try {
      // Replace this delay with your backend API request.
      await Future<void>.delayed(const Duration(milliseconds: 700));

      if (!mounted) return;

      _saveCurrentValues();

      setState(() {
        _isSaving = false;
        _isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Personal information updated successfully.'),
          backgroundColor: primaryGreen,
        ),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save changes. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _selectDateOfBirth() async {
    if (!_isEditing) return;

    final currentDate =
        DateTime.tryParse(_dateOfBirthController.text) ??
            DateTime(1995, 5, 12);

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryGreen,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate == null) return;

    _dateOfBirthController.text =
        '${selectedDate.year.toString().padLeft(4, '0')}-'
        '${selectedDate.month.toString().padLeft(2, '0')}-'
        '${selectedDate.day.toString().padLeft(2, '0')}';

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isEditing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isEditing) {
          _showDiscardDialog();
        }
      },
      child: Scaffold(
        backgroundColor: pageBackground,
        appBar: AppBar(
          backgroundColor: primaryGreen,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
            ),
            onPressed: () {
              if (_isEditing) {
                _showDiscardDialog();
              } else {
                Navigator.pop(context);
              }
            },
          ),
          title: const Text(
            'Personal Information',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            if (!_isEditing)
              TextButton.icon(
                onPressed: _startEditing,
                icon: const Icon(
                  Icons.edit_outlined,
                  color: Colors.white,
                  size: 18,
                ),
                label: const Text(
                  'Edit',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildProfileSummaryCard(),
                const SizedBox(height: 16),
                _buildPersonalDetailsCard(),
                if (_isEditing) ...[
                  const SizedBox(height: 18),
                  _buildEditActions(),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xffD7ECDB),
                child: Icon(
                  Icons.person_rounded,
                  size: 52,
                  color: primaryGreen,
                ),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: InkWell(
                  onTap: _isEditing
                      ? () {
                          // Add image picker logic here if needed.
                        }
                      : null,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color:
                          _isEditing ? primaryGreen : Colors.grey.shade400,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 17),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _fullNameController,
                  builder: (_, value, __) {
                    return Text(
                      value.text,
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 9),
                _HeaderDetailRow(
                  icon: Icons.person_outline_rounded,
                  text: 'Farmer ID: $_farmerId',
                ),
                const SizedBox(height: 5),
                _HeaderDetailRow(
                  icon: Icons.badge_outlined,
                  text: 'NIC: $_nicNumber',
                ),
                const SizedBox(height: 5),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _phoneController,
                  builder: (_, value, __) {
                    return _HeaderDetailRow(
                      icon: Icons.phone_outlined,
                      text: value.text,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalDetailsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Personal Details',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (_isEditing)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: lightGreenBg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        color: primaryGreen,
                        size: 15,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Editing',
                        style: TextStyle(
                          color: primaryGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _EditableInfoField(
            icon: Icons.person_outline_rounded,
            label: 'Full Name',
            controller: _fullNameController,
            isEditing: _isEditing,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter the full name.';
              }
              return null;
            },
          ),
          const Divider(height: 24, color: borderColor),
          _EditableInfoField(
            icon: Icons.calendar_today_outlined,
            label: 'Date of Birth',
            controller: _dateOfBirthController,
            isEditing: _isEditing,
            readOnly: true,
            onTap: _selectDateOfBirth,
          ),
          const Divider(height: 24, color: borderColor),
          _ReadOnlyInfoTile(
            icon: Icons.person_pin_outlined,
            label: 'Farmer ID',
            value: _farmerId,
          ),
          const Divider(height: 24, color: borderColor),
          _ReadOnlyInfoTile(
            icon: Icons.badge_outlined,
            label: 'NIC Number',
            value: _nicNumber,
          ),
          const Divider(height: 24, color: borderColor),
          _EditableInfoField(
            icon: Icons.phone_outlined,
            label: 'Phone Number',
            controller: _phoneController,
            isEditing: _isEditing,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a phone number.';
              }
              if (value.replaceAll(RegExp(r'[^0-9]'), '').length < 9) {
                return 'Please enter a valid phone number.';
              }
              return null;
            },
          ),
          const Divider(height: 24, color: borderColor),
          _EditableInfoField(
            icon: Icons.mail_outline_rounded,
            label: 'Email Address',
            controller: _emailController,
            isEditing: _isEditing,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isEmpty) {
                return 'Please enter an email address.';
              }
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                  .hasMatch(email)) {
                return 'Please enter a valid email address.';
              }
              return null;
            },
          ),
          const Divider(height: 24, color: borderColor),
          _EditableInfoField(
            icon: Icons.location_on_outlined,
            label: 'Address',
            controller: _addressController,
            isEditing: _isEditing,
            keyboardType: TextInputType.streetAddress,
            maxLines: 3,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter the address.';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEditActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isSaving ? null : _cancelEditing,
            style: OutlinedButton.styleFrom(
              foregroundColor: textDark,
              side: const BorderSide(color: borderColor),
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: _isSaving ? null : _saveChanges,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              foregroundColor: Colors.white,
              disabledBackgroundColor: primaryGreen.withOpacity(0.55),
              minimumSize: const Size.fromHeight(52),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            icon: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save_outlined, size: 20),
            label: Text(
              _isSaving ? 'Saving...' : 'Save Changes',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: borderColor),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.035),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  Future<void> _showDiscardDialog() async {
    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text('Your unsaved changes will be lost.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Keep Editing'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Discard',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDiscard != true || !mounted) return;

    _cancelEditing();
    Navigator.pop(context);
  }
}

class _HeaderDetailRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeaderDetailRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 1),
        Icon(
          icon,
          size: 15,
          color: _PersonalInfoScreenState.primaryGreen,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _PersonalInfoScreenState.textGrey,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _EditableInfoField extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextEditingController controller;
  final bool isEditing;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool readOnly;
  final VoidCallback? onTap;
  final int maxLines;

  const _EditableInfoField({
    required this.icon,
    required this.label,
    required this.controller,
    required this.isEditing,
    this.keyboardType,
    this.validator,
    this.readOnly = false,
    this.onTap,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldIcon(icon: icon),
        const SizedBox(width: 14),
        Expanded(
          child: isEditing
              ? TextFormField(
                  controller: controller,
                  keyboardType: keyboardType,
                  validator: validator,
                  readOnly: readOnly,
                  onTap: onTap,
                  maxLines: maxLines,
                  minLines: maxLines > 1 ? 2 : 1,
                  style: const TextStyle(
                    color: _PersonalInfoScreenState.textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    labelText: label,
                    labelStyle: const TextStyle(
                      color: _PersonalInfoScreenState.textGrey,
                    ),
                    filled: true,
                    fillColor: _PersonalInfoScreenState.lightGreenBg,
                    suffixIcon: readOnly
                        ? const Icon(
                            Icons.calendar_month_outlined,
                            color: _PersonalInfoScreenState.primaryGreen,
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 13,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: _PersonalInfoScreenState.primaryGreen
                            .withOpacity(0.10),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: _PersonalInfoScreenState.primaryGreen,
                        width: 1.4,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Colors.red,
                        width: 1.4,
                      ),
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: _PersonalInfoScreenState.textGrey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      controller.text,
                      style: const TextStyle(
                        color: _PersonalInfoScreenState.textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _ReadOnlyInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ReadOnlyInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _FieldIcon(icon: icon),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: _PersonalInfoScreenState.textGrey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: _PersonalInfoScreenState.textGrey,
                    size: 13,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: _PersonalInfoScreenState.textDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldIcon extends StatelessWidget {
  final IconData icon;

  const _FieldIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: _PersonalInfoScreenState.lightGreenBg,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(
        icon,
        color: _PersonalInfoScreenState.primaryGreen,
        size: 21,
      ),
    );
  }
}
