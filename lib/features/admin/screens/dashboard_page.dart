import '../../../core/theme/app_surfaces.dart';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../models/weekly_read_stats.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DateTime _week = WeeklyReadStats.weekStart(DateTime.now());
  late Stream<QuerySnapshot<Map<String, dynamic>>> _reads;
  late final _users = FirebaseFirestore.instance
      .collection('users')
      .snapshots();

  @override
  void initState() {
    super.initState();
    _watchWeek();
  }

  void _watchWeek() {
    _reads = FirebaseFirestore.instance
        .collection('reading_history')
        .where('readAt', isGreaterThanOrEqualTo: Timestamp.fromDate(_week))
        .where(
          'readAt',
          isLessThan: Timestamp.fromDate(_week.add(const Duration(days: 7))),
        )
        .snapshots();
  }

  void _changeWeek(DateTime week) {
    setState(() {
      _week = week;
      _watchWeek();
    });
  }

  Future<void> _pickWeek() async {
    final display = _week.add(WeeklyReadStats.offset);
    final today = DateTime.now().toUtc().add(WeeklyReadStats.offset);
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(display.year, display.month, display.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year, today.month, today.day),
      helpText: 'Chọn một ngày trong tuần muốn xem',
    );
    if (selected == null || !mounted) return;
    _changeWeek(
      WeeklyReadStats.weekStart(
        DateTime.utc(selected.year, selected.month, selected.day, 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _users,
      builder: (context, users) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        key: ValueKey(_week),
        stream: _reads,
        builder: (context, reads) {
          final error = users.hasError || reads.hasError;
          final ready = users.hasData && reads.hasData && !error;
          final counts = ready
              ? WeeklyReadStats.dailyCounts(
                  reads.data!.docs.map((doc) {
                    final data = doc.data();
                    final stamp = data['firstReadAt'] ?? data['readAt'];
                    return {
                      ...data,
                      'at': stamp is Timestamp ? stamp.toDate() : null,
                    };
                  }),
                  users.data!.docs.map((doc) => doc.id).toSet(),
                  _week,
                )
              : List<int>.filled(7, 0);
          final total = counts.fold<int>(
            0,
            (subtotal, value) => subtotal + value,
          );
          final display = _week.add(WeeklyReadStats.offset);
          final end = display.add(const Duration(days: 6));
          final format = DateFormat('dd/MM/yyyy');
          final currentWeek = WeeklyReadStats.weekStart(DateTime.now());
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Người dùng',
                        users.hasError
                            ? '--'
                            : users.hasData
                            ? '${users.data!.docs.length}'
                            : '...',
                        Icons.people_alt_rounded,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildLiveStatCard(
                        'Bài viết',
                        'articles',
                        Icons.article_rounded,
                        Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Lượt đọc tuần',
                        error
                            ? '--'
                            : ready
                            ? '$total'
                            : '...',
                        Icons.show_chart_rounded,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                const Text(
                  'Biểu đồ bài báo đã đọc trong tuần',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Tuần trước',
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () =>
                          _changeWeek(_week.subtract(const Duration(days: 7))),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: _pickWeek,
                        icon: const Icon(Icons.calendar_month),
                        label: Text(
                          '${format.format(display)} - ${format.format(end)}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tuần sau',
                      icon: const Icon(Icons.chevron_right),
                      onPressed: _week.isBefore(currentWeek)
                          ? () =>
                                _changeWeek(_week.add(const Duration(days: 7)))
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (error)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Không thể tải thống kê. Vui lòng kiểm tra kết nối và quyền truy cập.',
                    ),
                  )
                else if (!ready)
                  const SizedBox(
                    height: 260,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  _chartContainer(
                    LineChart(
                      LineChartData(
                        minX: 0,
                        maxX: 6,
                        minY: 0,
                        maxY:
                            math.max(1, counts.reduce(math.max)).toDouble() + 1,
                        gridData: FlGridData(
                          show: true,
                          horizontalInterval: math
                              .max(1, (counts.reduce(math.max) / 5).ceil())
                              .toDouble(),
                          drawVerticalLine: false,
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: math
                                  .max(1, (counts.reduce(math.max) / 5).ceil())
                                  .toDouble(),
                              reservedSize: 34,
                              getTitlesWidget: (value, meta) =>
                                  Text(value.toInt().toString()),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                const labels = [
                                  'T2',
                                  'T3',
                                  'T4',
                                  'T5',
                                  'T6',
                                  'T7',
                                  'CN',
                                ];
                                return value >= 0 && value <= 6
                                    ? Text(labels[value.toInt()])
                                    : const SizedBox.shrink();
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            isCurved: false,
                            color: Colors.blue.shade600,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                            spots: List.generate(
                              7,
                              (day) => FlSpot(
                                day.toDouble(),
                                counts[day].toDouble(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (ready && total == 0)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text('Chưa có lượt đọc trong tuần này.'),
                  ),
                const SizedBox(height: 12),
                const Text(
                  'Mỗi người đọc một bài chỉ tính một lần/tuần, vào ngày đọc đầu tiên (giờ Việt Nam).',
                ),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _chartContainer(Widget child) {
    return Container(
      height: 260,
      padding: const EdgeInsets.all(18),
      decoration: _boxDecoration(),
      child: child,
    );
  }

  Widget _buildLiveStatCard(
    String title,
    String collection,
    IconData icon,
    Color color,
  ) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection(collection).snapshots(),
      builder: (context, snapshot) => _buildStatCard(
        title,
        snapshot.hasError
            ? '--'
            : snapshot.hasData
            ? snapshot.data!.docs.length.toString()
            : '...',
        icon,
        color,
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 18),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color.fromARGB(221, 140, 140, 140),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return AppSurfaces.panel(context, radius: 20);
  }
}
