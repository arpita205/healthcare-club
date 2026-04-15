import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:healthcare_club/core/theme/app_colors.dart';
import 'package:healthcare_club/providers/app_provider.dart';
import 'package:healthcare_club/models/emergency_contact_model.dart';
import 'package:healthcare_club/features/emergency/screens/emergency_contacts_screen.dart';
import 'package:healthcare_club/features/vitals/screens/vitals_screen.dart';
import 'package:healthcare_club/features/nearby/screens/nearby_screen.dart';
import 'package:healthcare_club/features/notifications/screens/notifications_screen.dart';
import 'package:healthcare_club/features/reminders/screens/reminders_screen.dart';
import 'package:healthcare_club/features/family/screens/family_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => provider.loadAll(),
          child: CustomScrollView(
            slivers: [
              // AppBar
              SliverAppBar(
                floating: true,
                backgroundColor: AppColors.background,
                elevation: 0,
                automaticallyImplyLeading: false,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Text(
                      'Stay Healthy, Stay Safe',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const NotificationsScreen()),
                    ),
                    icon: Stack(
                      children: [
                        const Icon(Icons.notifications_outlined,
                            color: AppColors.textPrimary, size: 26),
                        if (provider.notifications.isNotEmpty)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.emergency,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Emergency Contact Banner
                    _EmergencyBanner(provider: provider),
                    const SizedBox(height: 20),

                    // Quick Actions
                    _QuickActions(),
                    const SizedBox(height: 20),

                    // Nearby Healthcare
                    _SectionHeader(
                      title: 'Nearby Healthcare',
                      onViewAll: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NearbyScreen()),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _NearbyPreview(),
                    const SizedBox(height: 20),

                    // Health Vitals
                    _SectionHeader(
                      title: 'Health Vitals',
                      onViewAll: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const VitalsScreen()),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _VitalsPreview(provider: provider),
                    const SizedBox(height: 20),

                    // Medication Reminders
                    _SectionHeader(
                      title: 'Reminders',
                      onViewAll: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RemindersScreen()),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _RemindersPreview(provider: provider),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showQuickAddMenu(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showQuickAddMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _QuickAddSheet(),
    );
  }
}

// ── Emergency Banner ────────────────────────────────────────────────────────

class _EmergencyBanner extends StatelessWidget {
  final AppProvider provider;
  const _EmergencyBanner({required this.provider});

  @override
  Widget build(BuildContext context) {
    final contact = provider.primaryEmergencyContact;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const EmergencyContactsScreen()),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.emergency, Color(0xFFC53030)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.emergency_rounded,
                  color: Colors.white, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'EMERGENCY CONTACT',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    contact != null ? contact.name : 'No Emergency Co...',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    contact != null
                        ? contact.phone
                        : 'Please add an emergenc...',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (contact != null) ...[
              _contactIconBtn(
                Icons.chat_rounded,
                () => _openWhatsApp(contact.phone),
              ),
              const SizedBox(width: 8),
              _contactIconBtn(
                Icons.call_rounded,
                () => _callNumber(contact.phone),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _contactIconBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Future<void> _openWhatsApp(String phone) async {
    final phone2 = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse('https://wa.me/$phone2');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _callNumber(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

// ── Quick Actions ───────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      _QA('Emergency', Icons.emergency_rounded, AppColors.emergency,
          const EmergencyContactsScreen()),
      _QA('Vitals', Icons.favorite_rounded, AppColors.vitalsBloodPressure,
          const VitalsScreen()),
      _QA('Reminders', Icons.alarm_rounded, AppColors.primary,
          const RemindersScreen()),
      _QA('Family', Icons.people_rounded, AppColors.info,
          const FamilyScreen()),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: items
          .map((qa) => _QuickActionItem(
                label: qa.label,
                icon: qa.icon,
                color: qa.color,
                screen: qa.screen,
              ))
          .toList(),
    );
  }
}

class _QA {
  final String label;
  final IconData icon;
  final Color color;
  final Widget screen;
  const _QA(this.label, this.icon, this.color, this.screen);
}

class _QuickActionItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Widget screen;
  const _QuickActionItem(
      {required this.label,
      required this.icon,
      required this.color,
      required this.screen});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section Header ──────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onViewAll;

  const _SectionHeader({required this.title, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: onViewAll,
          child: Row(
            children: const [
              Text(
                'View All',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 4),
              Icon(Icons.arrow_forward_rounded,
                  size: 16, color: AppColors.primary),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Nearby Preview ──────────────────────────────────────────────────────────

class _NearbyPreview extends StatelessWidget {
  const _NearbyPreview();

  @override
  Widget build(BuildContext context) {
    final places = [
      _NearbyItem(
        'Sarvodaya Hospital, Sec 8 Fa...',
        'Sector-8, YMCA Rd, near Escorts\nMujesar Metro Station, Sector 8, Farida...',
        4.6,
        true,
        'hospital',
      ),
      _NearbyItem(
        'Dr Agarwal\'s Eye Hospital',
        'First and Second Floor, SCO -16 P, H...',
        0,
        false,
        'hospital',
      ),
    ];

    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: places.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => _NearbyCard(item: places[i]),
      ),
    );
  }
}

class _NearbyItem {
  final String name;
  final String address;
  final double rating;
  final bool isOpen;
  final String type;
  _NearbyItem(this.name, this.address, this.rating, this.isOpen, this.type);
}

class _NearbyCard extends StatelessWidget {
  final _NearbyItem item;
  const _NearbyCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.name,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            item.address,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Row(
            children: [
              if (item.rating > 0) ...[
                const Icon(Icons.star_rounded,
                    color: AppColors.star, size: 14),
                const SizedBox(width: 2),
                Text(
                  '${item.rating}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ] else
                const SizedBox.shrink(),
              const Spacer(),
              if (item.isOpen)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: const [
                      Text(
                        'Open',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.circle,
                          color: AppColors.primary, size: 7),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Vitals Preview ──────────────────────────────────────────────────────────

class _VitalsPreview extends StatelessWidget {
  final AppProvider provider;
  const _VitalsPreview({required this.provider});

  @override
  Widget build(BuildContext context) {
    final hasBP = provider.latestVital('Blood Pressure') != null;
    final hasBS = provider.latestVital('Blood Sugar') != null;

    if (!hasBP && !hasBS) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          children: [
            Icon(Icons.monitor_heart_outlined,
                color: AppColors.textHint, size: 36),
            const SizedBox(height: 8),
            const Text(
              'No vitals recorded yet',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const VitalsScreen())),
              child: const Text(
                'Add your first reading →',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final vitals = [
      ('Blood Pressure', 'Blood Pressure', AppColors.vitalsBloodPressure,
          Icons.favorite_rounded, 'mmHg'),
      ('Blood Sugar', 'Blood Sugar', AppColors.vitalsBloodSugar,
          Icons.water_drop_rounded, 'mg/dL'),
      ('Temperature', 'Temperature', AppColors.vitalsTemperature,
          Icons.thermostat_rounded, '°F'),
      ('Weight', 'Weight', AppColors.vitalsWeight,
          Icons.monitor_weight_rounded, 'kg'),
    ];

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: vitals.map((v) {
        final latest = provider.latestVital(v.$1);
        return _VitalCard(
          title: v.$2,
          color: v.$3,
          icon: v.$4,
          value: latest?.value ?? '--',
          unit: v.$5,
        );
      }).toList(),
    );
  }
}

class _VitalCard extends StatelessWidget {
  final String title;
  final Color color;
  final IconData icon;
  final String value;
  final String unit;

  const _VitalCard({
    required this.title,
    required this.color,
    required this.icon,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (value != '--')
                  TextSpan(
                    text: ' $unit',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reminders Preview ────────────────────────────────────────────────────────

class _RemindersPreview extends StatelessWidget {
  final AppProvider provider;
  const _RemindersPreview({required this.provider});

  @override
  Widget build(BuildContext context) {
    final active = provider.reminders.where((r) => r.isActive).take(3).toList();
    if (active.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            const Icon(Icons.alarm_off_rounded,
                color: AppColors.textHint, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'No active reminders',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RemindersScreen())),
                    child: const Text(
                      'Set medication reminders →',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.primary,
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
    return Column(
      children: active
          .map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.medication_rounded,
                            color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.medicationName,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${r.dosage} • ${r.frequency}',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.alarm_on_rounded,
                          color: AppColors.primary, size: 20),
                    ],
                  ),
                ),
              ))
          .toList(),
    );
  }
}

// ── Quick Add Sheet ──────────────────────────────────────────────────────────

class _QuickAddSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      ('Add Emergency Contact', Icons.emergency_rounded, AppColors.emergency,
          const EmergencyContactsScreen()),
      ('Log Health Vital', Icons.favorite_rounded, AppColors.vitalsBloodPressure,
          const VitalsScreen()),
      ('Add Reminder', Icons.alarm_add_rounded, AppColors.primary,
          const RemindersScreen()),
      ('Add Family Member', Icons.person_add_rounded, AppColors.info,
          const FamilyScreen()),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Quick Add',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...items.map((item) => ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: item.$3.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.$2, color: item.$3, size: 22),
                ),
                title: Text(
                  item.$1,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: AppColors.textHint),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => item.$4));
                },
              )),
        ],
      ),
    );
  }
}
