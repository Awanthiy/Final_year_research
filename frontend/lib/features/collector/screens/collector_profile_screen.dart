import 'package:flutter/material.dart';

import '../../../core/services/collector_storage_service.dart';
import '../../auth/screens/collector_login_screen.dart';
import 'collector_change_password_screen.dart';

class CollectorProfileScreen extends StatefulWidget {
  const CollectorProfileScreen({super.key});

  @override
  State<CollectorProfileScreen> createState() =>
      _CollectorProfileScreenState();
}

class _CollectorProfileScreenState
    extends State<CollectorProfileScreen> {
  static const Color primaryGreen =
      Color(0xFF0B6B2D);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color textDark =
      Color(0xFF252B28);

  static const Color textGrey =
      Color(0xFF667085);

  static const Color borderColor =
      Color(0xFFE7ECE8);

  static const Color lightGreen =
      Color(0xFFEEF7F0);

  bool _isLoading = true;

  String _fullName = 'Collector';
  String _collectorId = '---';
  String _nicNumber = '---';
  String _phoneNumber = '---';

  String _routeName = 'Not Assigned';
  String _collectionCenter = 'Not Assigned';
  String _district = 'Not Assigned';

  @override
  void initState() {
    super.initState();

    _loadCollectorData();
  }

  // =========================================================
  // LOAD COLLECTOR DATA
  // =========================================================

  Future<void> _loadCollectorData() async {
    try {
      final collector =
          await CollectorStorageService.getCollector();

      if (!mounted) return;

      setState(() {
        _fullName =
            collector?['full_name']?.toString() ??
                'Collector';

        _collectorId =
            collector?['collector_id']?.toString() ??
                '---';

        _nicNumber =
            collector?['nic_number']?.toString() ??
                '---';

        _phoneNumber =
            collector?['phone_number']?.toString() ??
                '---';

        _routeName =
            collector?['route_name']?.toString() ??
                'Not Assigned';

        _collectionCenter =
            collector?['collection_center']
                    ?.toString() ??
                'Not Assigned';

        _district =
            collector?['district']?.toString() ??
                'Not Assigned';

        _isLoading = false;
      });
    } catch (error) {
      debugPrint(
        'Collector profile load error: $error',
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  Future<void> _logout() async {
    final shouldLogout =
        await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(14),
          ),

          title: const Text(
            'Logout',
            style: TextStyle(
              color: textDark,
              fontWeight:
                  FontWeight.w700,
            ),
          ),

          content: const Text(
            'Are you sure you want to logout from your collector account?',
            style: TextStyle(
              color: textGrey,
              fontSize: 13,
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },

              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: primaryGreen,
                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },

              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(
                  0xFFD92D20,
                ),

                foregroundColor:
                    Colors.white,

                elevation: 0,

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    8,
                  ),
                ),
              ),

              child: const Text(
                'Logout',
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) {
      return;
    }

    await CollectorStorageService
        .clearSession();

    if (!mounted) return;

    Navigator.of(context)
        .pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) =>
            const CollectorLoginScreen(),
      ),

      (route) => false,
    );
  }

  // =========================================================
  // UI
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,

      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: RefreshIndicator(
                color: primaryGreen,

                onRefresh:
                    _loadCollectorData,

                child:
                    SingleChildScrollView(
                  physics:
                      const AlwaysScrollableScrollPhysics(
                    parent:
                        BouncingScrollPhysics(),
                  ),

                  padding:
                      const EdgeInsets
                          .fromLTRB(
                    14,
                    16,
                    14,
                    24,
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [
                      _buildProfileHeader(),

                      const SizedBox(
                        height: 22,
                      ),

                      const Text(
                        'Personal Information',

                        style: TextStyle(
                          fontSize: 11,

                          fontWeight:
                              FontWeight
                                  .w700,

                          color:
                              textDark,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      _buildPersonalInformationCard(),

                      const SizedBox(
                        height: 16,
                      ),

                      const Text(
                        'Collection Assignment',

                        style: TextStyle(
                          fontSize: 11,

                          fontWeight:
                              FontWeight
                                  .w700,

                          color:
                              textDark,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      _buildAssignmentCard(),

                      const SizedBox(
                        height: 16,
                      ),

                      _buildChangePasswordButton(
                        context,
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      _buildLogoutButton(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    return Container(
      height: 56,
      width: double.infinity,

      alignment:
          Alignment.center,

      decoration:
          const BoxDecoration(
        color: primaryGreen,
      ),

      child: const Text(
        'Profile',

        style: TextStyle(
          fontSize: 15,

          fontWeight:
              FontWeight.w700,

          color: Colors.white,
        ),
      ),
    );
  }

  // =========================================================
  // PROFILE HEADER CARD
  // =========================================================

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          12,
        ),

        border: Border.all(
          color: borderColor,
        ),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(
              0.02,
            ),

            blurRadius: 6,

            offset:
                const Offset(
              0,
              2,
            ),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,

            decoration:
                const BoxDecoration(
              color:
                  Color(0xFFDDEFE2),

              shape:
                  BoxShape.circle,
            ),

            child: const Icon(
              Icons.person_rounded,

              size: 42,

              color:
                  primaryGreen,
            ),
          ),

          const SizedBox(
            width: 14,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [
                Text(
                  _isLoading
                      ? '...'
                      : _fullName,

                  style:
                      const TextStyle(
                    fontSize: 15,

                    fontWeight:
                        FontWeight
                            .w700,

                    color:
                        textDark,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                const Text(
                  'Collector',

                  style:
                      TextStyle(
                    fontSize: 10.5,

                    color:
                        textGrey,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  _isLoading
                      ? 'Collector ID: ...'
                      : 'Collector ID: $_collectorId',

                  style:
                      const TextStyle(
                    fontSize: 9,

                    fontWeight:
                        FontWeight
                            .w500,

                    color:
                        Color(
                      0xFF98A2B3,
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

  // =========================================================
  // PERSONAL INFORMATION CARD
  // =========================================================

  Widget
      _buildPersonalInformationCard() {
    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          10,
        ),

        border: Border.all(
          color: borderColor,
        ),
      ),

      child: Column(
        children: [
          _ProfileRow(
            label: 'NIC',

            value: _isLoading
                ? '...'
                : _nicNumber,
          ),

          _ProfileRow(
            label:
                'Phone Number',

            value: _isLoading
                ? '...'
                : _phoneNumber,
          ),

          _ProfileRow(
            label: 'District',

            value: _isLoading
                ? '...'
                : _district,

            showDivider:
                false,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // COLLECTION ASSIGNMENT
  // =========================================================

  Widget _buildAssignmentCard() {
    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          10,
        ),

        border: Border.all(
          color: borderColor,
        ),
      ),

      child: Column(
        children: [
          _ProfileRow(
            label:
                'Assigned Route',

            value: _isLoading
                ? '...'
                : _routeName,
          ),

          _ProfileRow(
            label:
                'Collection Center',

            value: _isLoading
                ? '...'
                : _collectionCenter,

            showDivider:
                false,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // CHANGE PASSWORD
  // =========================================================

  Widget
      _buildChangePasswordButton(
    BuildContext context,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 46,

      child: OutlinedButton(
        onPressed: () {
          Navigator.push(
            context,

            MaterialPageRoute(
              builder: (_) =>
                  const CollectorChangePasswordScreen(),
            ),
          );
        },

        style:
            OutlinedButton.styleFrom(
          foregroundColor:
              primaryGreen,

          backgroundColor:
              Colors.white,

          side:
              const BorderSide(
            color: primaryGreen,
            width: 1,
          ),

          elevation: 0,

          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              9,
            ),
          ),
        ),

        child: const Text(
          'Change Password',

          style: TextStyle(
            fontSize: 10.5,

            fontWeight:
                FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 46,

      child: TextButton(
        onPressed: _logout,

        style:
            TextButton.styleFrom(
          foregroundColor:
              const Color(
            0xFFD92D20,
          ),

          backgroundColor:
              const Color(
            0xFFFFF3F2,
          ),

          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              9,
            ),
          ),
        ),

        child: const Text(
          'Logout',

          style: TextStyle(
            fontSize: 10.5,

            fontWeight:
                FontWeight.w700,

            color: Color(
              0xFFD92D20,
            ),
          ),
        ),
      ),
    );
  }
}

// =========================================================
// PROFILE INFORMATION ROW
// =========================================================

class _ProfileRow
    extends StatelessWidget {
  final String label;

  final String value;

  final bool showDivider;

  const _ProfileRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),

      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom:
                    BorderSide(
                  color:
                      Color(
                    0xFFE7ECE8,
                  ),
                ),
              )
            : null,
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Text(
            label,

            style:
                const TextStyle(
              fontSize: 8.5,

              color:
                  Color(
                0xFF667085,
              ),
            ),
          ),

          const SizedBox(
            height: 3,
          ),

          Text(
            value,

            style:
                const TextStyle(
              fontSize: 10.5,

              fontWeight:
                  FontWeight
                      .w700,

              color:
                  Color(
                0xFF252B28,
              ),

              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}