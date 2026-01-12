import 'package:flutter/material.dart';
import '../repositories/booking_repository.dart';
import '../models/booking_slot.dart';

class BookingSchedulePage extends StatefulWidget {
  final int serviceId;
  final BookingRepository booking;
  const BookingSchedulePage(
      {super.key, required this.serviceId, required this.booking});

  @override
  State<BookingSchedulePage> createState() => _BookingSchedulePageState();
}

class _BookingSchedulePageState extends State<BookingSchedulePage> {
  DateTime _date = DateTime.now();
  late Future<List<BookingSlot>> _future;
  String? _selectedTime;
  bool _bookingLoading = false;

  @override
  void initState() {
    super.initState();
    _future = widget.booking.slots(widget.serviceId, _date);
  }

  void _reload() {
    setState(() {
      _future = widget.booking.slots(widget.serviceId, _date);
      _selectedTime = null;
    });
  }

  Future<void> _submit() async {
    if (_selectedTime == null) return;
    setState(() {
      _bookingLoading = true;
    });

    try {
      // parts[0] is hour, parts[1] is minute (usually 00)
      // The format is HH.mm usually in UI but HH:mm or HH.mm needs checking.
      // In dummy data it was '08.00', so splitting by '.' might be safer or replace . with :

      final timeStr = _selectedTime!.replaceAll('.', ':');
      final timeParts = timeStr.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);

      final dt = DateTime(_date.year, _date.month, _date.day, hour, minute);

      await widget.booking.create(serviceId: widget.serviceId, dateTime: dt);

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/success', (route) => false);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _bookingLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Jadwal Booking',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFB85C18)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Custom Calendar Header
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _monthName(_date.month).toUpperCase(),
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.black),
                        ),
                        Text(
                          _date.year.toString(),
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.red),
                        ),
                      ],
                    ),
                  ),

                  // Custom Calendar Grid
                  _buildCustomCalendar(),

                  const SizedBox(height: 24),

                  // Timeline and Slots
                  FutureBuilder<List<BookingSlot>>(
                    future: _future,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final slots = snapshot.data ?? [];
                      final displaySlots = slots;

                      final morningSlots = displaySlots.where((s) {
                        final hour = int.parse(s.time.split('.')[0]);
                        return hour < 12;
                      }).toList();

                      final afternoonSlots = displaySlots.where((s) {
                        final hour = int.parse(s.time.split('.')[0]);
                        return hour >= 12;
                      }).toList();

                      return Stack(
                        children: [
                          // The Blue Line
                          Positioned(
                            left: 23, // Adjust to align with dots
                            top: 24,
                            bottom: 0,
                            child: Container(
                              width: 2,
                              color: Colors.blue,
                            ),
                          ),
                          // Content
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionHeader('Morning'),
                                const SizedBox(height: 12),
                                Padding(
                                  padding: const EdgeInsets.only(left: 24),
                                  child: _buildTimeGrid(morningSlots),
                                ),
                                const SizedBox(height: 32),
                                _buildSectionHeader('Afternoon'),
                                const SizedBox(height: 12),
                                Padding(
                                  padding: const EdgeInsets.only(left: 24),
                                  child: _buildTimeGrid(afternoonSlots),
                                ),
                                const SizedBox(height: 24),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed:
                    _selectedTime == null || _bookingLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB85C18),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: _bookingLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Booking',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        const Icon(Icons.circle, size: 16, color: Color(0xFFB85C18)),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomCalendar() {
    final days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final firstDay = DateTime(_date.year, _date.month, 1);
    final lastDay = DateTime(_date.year, _date.month + 1, 0);
    final startOffset = firstDay.weekday % 7;
    final totalDays = lastDay.day;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: days
                .map((d) => Expanded(
                      child: Center(
                        child: Text(d,
                            style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: d == 'Sun' || d == 'Sat'
                                    ? Colors.red
                                    : Colors.black87)),
                      ),
                    ))
                .toList(),
          ),
          const Divider(),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: startOffset + totalDays,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              if (index < startOffset) return const SizedBox();
              final day = index - startOffset + 1;
              final isSelected = day == _date.day;
              final isWeekend = (index % 7 == 0) || (index % 7 == 6);

              return InkWell(
                onTap: () {
                  setState(() {
                    _date = DateTime(_date.year, _date.month, day);
                  });
                  _reload();
                },
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? const Color(0xFFB85C18)
                        : Colors.transparent,
                  ),
                  child: Text(
                    '$day',
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : (isWeekend ? Colors.red : Colors.grey[700]),
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeGrid(List<BookingSlot> slots) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 1.8,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: slots.length,
      itemBuilder: (context, index) {
        final s = slots[index];
        final isSelected = _selectedTime == s.time;
        return InkWell(
          onTap: s.available
              ? () {
                  setState(() {
                    _selectedTime = s.time;
                  });
                }
              : null,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFB85C18)
                  : const Color(0xFFB85C18).withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              s.time,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 13),
            ),
          ),
        );
      },
    );
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month - 1];
  }
}
