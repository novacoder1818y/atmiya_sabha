import 'package:atmiya_sabha/models/event_model.dart';
import 'package:atmiya_sabha/services/firestore_service.dart';
import 'package:atmiya_sabha/student_app/features/events/event_list_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:intl/intl.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final FirestoreService _firestoreService = FirestoreService();
  final PageController _pageController = PageController();

  Widget _buildEventList(Stream<List<Event>> stream, String emptyMessage, EventStatus status) {
    return StreamBuilder<List<Event>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error.toString()}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
              child: Text(emptyMessage, style: TextStyle(fontSize: 18, color: Colors.grey.shade600)));
        }
        final events = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: events.length,
          itemBuilder: (context, index) {
            final event = events[index];
            return EventListCard(event: event, status: status);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> titles = ['Upcoming', 'Running Now', 'Recent Events', 'Profile'];

    // --- MODIFIED: Added SafeArea with top: false ---
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        appBar: AppBar(
          title: Text(titles[_currentIndex], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.deepPurple,
          elevation: 4,
        ),
        body: PageView(
          controller: _pageController,
          onPageChanged: (index) => setState(() => _currentIndex = index),
          children: [
            _buildEventList(_firestoreService.getUpcomingEvents(), 'No new events available.', EventStatus.upcoming),
            _buildEventList(_firestoreService.getRunningEvents(), 'No events are running now.', EventStatus.running),
            _buildEventList(_firestoreService.getAttendedEvents(), 'You haven\'t attended any events.', EventStatus.recent),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).canvasColor,
            boxShadow: [BoxShadow(blurRadius: 20, color: Colors.black.withOpacity(.1))],
          ),
          child: GNav(
            selectedIndex: _currentIndex,
            onTabChange: (index) {
              setState(() => _currentIndex = index);
              _pageController.jumpToPage(index);
            },
            gap: 8,
            activeColor: Colors.white,
            iconSize: 24,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            duration: const Duration(milliseconds: 400),
            tabBackgroundColor: Colors.deepPurple.shade400,
            color: Colors.black54,
            tabs: const [
              GButton(icon: Icons.event, text: 'Upcoming'),
              GButton(icon: Icons.directions_run, text: 'Running'),
              GButton(icon: Icons.history, text: 'Recent Events'),
              GButton(icon: Icons.person, text: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}

class EventListCard extends StatelessWidget {
  final Event event;
  final EventStatus status;

  const EventListCard({super.key, required this.event, required this.status});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => EventDetailsScreen(event: event, status: status),
        )),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(event.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade700),
                  const SizedBox(width: 8),
                  Text(
                    '${DateFormat.yMMMd().format(event.date)}  •  ${event.startTime} - ${event.endTime}',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

