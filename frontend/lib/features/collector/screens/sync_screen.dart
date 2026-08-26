import 'package:flutter/material.dart';

class SyncScreen extends StatelessWidget {
  const SyncScreen({super.key});

  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color backgroundColor = Color(0xffF7F9F7);
  static const Color textDark = Color(0xff17211C);
  static const Color textGrey = Color(0xff667085);
  static const Color borderColor = Color(0xffE3E8E5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      body: SafeArea(
        child: Column(
          children: [
            // =========================================================
            // GREEN HEADER
            // =========================================================

            Container(
              height: 56,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: primaryGreen,
              ),
              child: const Text(
                'Sync Data',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),

            // =========================================================
            // BODY
            // =========================================================

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  18,
                  32,
                  18,
                  24,
                ),
                child: Column(
                  children: [
                    // =================================================
                    // TITLE
                    // =================================================

                    const SizedBox(height: 12),

                    const Text(
                      'Sync Your Data',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: textDark,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 25,
                      ),
                      child: Text(
                        'Sync your locally saved collection records when an internet connection is available.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.5,
                          color: textGrey,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // =================================================
                    // STATUS CARDS
                    // =================================================

                    Row(
                      children: [
                        Expanded(
                          child: _buildStatusCard(
                            title: 'Pending Records',
                            value: '3',
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: _buildStatusCard(
                            title: 'Synced Today',
                            value: '12',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // =================================================
                    // LAST SYNC
                    // =================================================

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: borderColor,
                        ),
                      ),
                      child: const Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Last Sync',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: textGrey,
                                  ),
                                ),

                                SizedBox(height: 4),

                                Text(
                                  'Today, 10:30 AM',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Text(
                            'Synced',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // =================================================
                    // SYNC BUTTON - NO ICON
                    // =================================================

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Sync feature will be connected to the backend later.',
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Sync Now',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // =================================================
                    // INFORMATION
                    // =================================================

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xffEEF7F1),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Text(
                        'Collection records saved while offline will remain '
                        'on the device until they are successfully synced.',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 9,
                          height: 1.4,
                          color: textGrey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // STATUS CARD
  // =========================================================

  Widget _buildStatusCard({
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 17,
        horizontal: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: primaryGreen,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 9,
              color: textGrey,
            ),
          ),
        ],
      ),
    );
  }
}