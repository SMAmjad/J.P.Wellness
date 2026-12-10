

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/models/data_models.dart';
import '../../../data/controllers/client_session_controller.dart';
import '../../widgets/bottom_nav_bar.dart';

class ClientSessionHistoryScreen extends StatelessWidget {
  const ClientSessionHistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ClientSessionsController());

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
          ),
          child: Column(
            children: [
              const SizedBox(height: 30),

              // Title
              const Text(
                'Your Sessions',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // Tab Bar
              Obx(() => Container(
                margin: const EdgeInsets.symmetric(horizontal: 30),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => controller.setTab('Upcoming'),
                        child: Column(
                          children: [
                            Text(
                              'Upcoming',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: controller.selectedTab.value == 'Upcoming'
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: controller.selectedTab.value == 'Upcoming'
                                    ? Colors.black
                                    : Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 2,
                              color: controller.selectedTab.value == 'Upcoming'
                                  ? Colors.black
                                  : Colors.transparent,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => controller.setTab('Past'),
                        child: Column(
                          children: [
                            Text(
                              'Past',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: controller.selectedTab.value == 'Past'
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: controller.selectedTab.value == 'Past'
                                    ? Colors.black
                                    : Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 2,
                              color: controller.selectedTab.value == 'Past'
                                  ? Colors.black
                                  : Colors.transparent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )),

              const SizedBox(height: 20),

              // Sessions List
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final filteredSessions = controller.filteredSessions;

                  if (filteredSessions.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 16),
                          Text(
                            controller.selectedTab.value == 'Upcoming'
                                ? 'No sessions yet.'
                                : 'No past sessions.',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            controller.selectedTab.value == 'Upcoming'
                                ? 'Book your first session now →'
                                : '',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.refreshSessions,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      itemCount: filteredSessions.length,
                      itemBuilder: (context, index) {
                        final session = filteredSessions[index];
                        return _SessionCard(
                          session: session,
                          isPast: controller.selectedTab.value == 'Past',
                        );
                      },
                    ),
                  );
                }),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(context: context, selectedIndex: 3),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final SessionModel session;
  final bool isPast;

  const _SessionCard({
    required this.session,
    required this.isPast,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ClientSessionsController>();
    final hasImage = session.clientImage.startsWith('http') &&
        !session.clientImage.contains('placeholder');
    final canRate = isPast && session.isFinished && session.rating == null;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: hasImage ? NetworkImage(session.clientImage) : null,
                  backgroundColor: Colors.grey[200],
                  child: hasImage ? null : Icon(Icons.person, color: Colors.grey[500]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.clientName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${session.sessionType} · ${session.duration} min',
                        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${session.formattedDate} - ${session.formattedTime}',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: session.statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    session.statusBadgeText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: session.statusColor,
                    ),
                  ),
                ),
              ],
            ),
            if (session.rating != null) ...[
              const SizedBox(height: 8),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    Icons.star,
                    size: 16,
                    color: i < session.rating! ? const Color(0xFFD4AF37) : Colors.grey[300],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!isPast)
                  TextButton(
                    onPressed: () => controller.cancelSession(session.id),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.red[700],
                      ),
                    ),
                  ),
                if (canRate)
                  TextButton(
                    onPressed: () => controller.rateSession(session),
                    child: const Text(
                      'Rate',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB8860B),
                      ),
                    ),
                  ),
                if (isPast)
                  TextButton(
                    onPressed: () => controller.rebookSession(session),
                    child: Text(
                      'Rebook',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange[700],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
