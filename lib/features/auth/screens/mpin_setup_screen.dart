import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:healthcare_club/core/theme/app_colors.dart';
import 'package:healthcare_club/models/user_model.dart';
import 'package:healthcare_club/providers/app_provider.dart';
import 'package:healthcare_club/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:healthcare_club/features/home/screens/main_shell.dart';

class MpinSetupScreen extends StatefulWidget {
  const MpinSetupScreen({super.key});

  @override
  State<MpinSetupScreen> createState() => _MpinSetupScreenState();
}

class _MpinSetupScreenState extends State<MpinSetupScreen> {
  // Step 0 = profile info, Step 1 = enter MPIN, Step 2 = confirm MPIN
  int _step = 0;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _selectedBloodGroup = 'A+';
  final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  final List<int> _mpin = [];
  final List<int> _confirmMpin = [];
  bool _mpinMismatch = false;

  List<int> get _currentPin => _step == 1 ? _mpin : _confirmMpin;

  void _onKeyTap(int digit) {
    if (_currentPin.length >= 4) return;
    setState(() {
      _currentPin.add(digit);
      _mpinMismatch = false;
    });
    if (_currentPin.length == 4) {
      Future.delayed(const Duration(milliseconds: 200), _onComplete);
    }
  }

  void _onDelete() {
    if (_currentPin.isEmpty) return;
    setState(() => _currentPin.removeLast());
  }

  Future<void> _onComplete() async {
    if (_step == 1) {
      setState(() => _step = 2);
    } else {
      // Confirm
      if (_mpin.join() != _confirmMpin.join()) {
        setState(() {
          _mpinMismatch = true;
          _confirmMpin.clear();
        });
        return;
      }
      // Save
      final storage = StorageService.instance;
      await storage.saveMpin(_mpin.join());
      final user = UserModel(
        name: _nameCtrl.text.trim().isNotEmpty ? _nameCtrl.text.trim() : 'User',
        phone: _phoneCtrl.text.trim(),
        bloodGroup: _selectedBloodGroup,
      );
      if (!mounted) return;
      await context.read<AppProvider>().saveUser(user);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _step == 0 ? _buildProfileStep() : _buildMpinStep(),
      ),
    );
  }

  Widget _buildProfileStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.medical_services_rounded,
                  color: AppColors.primary, size: 40),
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'Welcome to\nHealthcare Club',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Let\'s set up your profile',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 40),
          _label('Your Name'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              hintText: 'Enter your full name',
              prefixIcon: Icon(Icons.person_outline, color: AppColors.textHint),
            ),
          ),
          const SizedBox(height: 16),
          _label('Phone Number'),
          const SizedBox(height: 8),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              hintText: 'Enter phone number',
              prefixIcon: Icon(Icons.phone_outlined, color: AppColors.textHint),
            ),
          ),
          const SizedBox(height: 16),
          _label('Blood Group'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedBloodGroup,
                isExpanded: true,
                items: _bloodGroups
                    .map((bg) => DropdownMenuItem(value: bg, child: Text(bg)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedBloodGroup = v!),
              ),
            ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_nameCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter your name')),
                  );
                  return;
                }
                setState(() => _step = 1);
              },
              child: const Text('Continue'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMpinStep() {
    final isConfirm = _step == 2;
    final pin = _currentPin;

    return Column(
      children: [
        const SizedBox(height: 48),
        const Icon(Icons.lock_outline_rounded,
            color: AppColors.primary, size: 52),
        const SizedBox(height: 24),
        Text(
          isConfirm ? 'Confirm your MPIN' : 'Create your MPIN',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isConfirm
              ? 'Re-enter your 4-digit security PIN'
              : 'Set a 4-digit PIN to secure your health data',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 40),
        // PIN dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (i) {
            final filled = i < pin.length;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: _mpinMismatch ? AppColors.error : AppColors.primary,
                  width: 2,
                ),
              ),
            );
          }),
        ),
        if (_mpinMismatch) ...[
          const SizedBox(height: 12),
          const Text(
            'PINs do not match. Try again.',
            style: TextStyle(color: AppColors.error, fontSize: 13),
          ),
        ],
        const SizedBox(height: 48),
        // Numpad
        _buildNumpad(),
        const Spacer(),
      ],
    );
  }

  Widget _buildNumpad() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Column(
        children: [
          _numRow([1, 2, 3]),
          const SizedBox(height: 16),
          _numRow([4, 5, 6]),
          const SizedBox(height: 16),
          _numRow([7, 8, 9]),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const SizedBox(width: 72),
              _numKey(0),
              _deleteKey(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _numRow(List<int> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: digits.map(_numKey).toList(),
    );
  }

  Widget _numKey(int digit) {
    return InkWell(
      onTap: () => _onKeyTap(digit),
      borderRadius: BorderRadius.circular(36),
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          '$digit',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _deleteKey() {
    return InkWell(
      onTap: _onDelete,
      borderRadius: BorderRadius.circular(36),
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(Icons.backspace_outlined,
            color: AppColors.textSecondary, size: 22),
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}
