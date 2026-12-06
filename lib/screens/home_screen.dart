import 'package:flutter/material.dart';

import '../models/category_model.dart';
import '../models/report_model.dart';
import '../repositories/category_repository.dart';
import '../repositories/report_repository.dart';

import 'item_details_screen.dart';
import 'login_screen.dart';
import 'my_reports_screen.dart';
import 'report_lost_screen.dart';
import 'report_found_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final String userEmail;

  const HomeScreen({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _selectedCategory = 'All';
  String _searchQuery = '';

  final CategoryRepository _categoryRepository = CategoryRepository();
  final ReportRepository _reportRepository = ReportRepository();

  List<CategoryModel> _categories = [];
  List<ReportModel> _reports = [];

  bool _isLoadingCategories = true;
  bool _isLoadingReports = true;

  String? _categoryError;
  String? _reportsError;

  @override
  void initState() {
    super.initState();

    _loadCategories();
    _loadReports();
  }

  // تحميل التصنيفات من قاعدة البيانات.
  Future<void> _loadCategories() async {
    try {
      final categories =
      await _categoryRepository.getActiveCategories();

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
        _categoryError = null;

        if (_selectedCategory != 'All' &&
            !_categories.any(
                  (category) => category.name == _selectedCategory,
            )) {
          _selectedCategory = 'All';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingCategories = false;
        _categoryError =
        'Could not load categories. Please try again.';
      });
    }
  }

  // تحميل التقارير من MySQL.
  Future<void> _loadReports() async {
    try {
      final reports =
      await _reportRepository.getAllReportsFromDatabase();

      if (!mounted) return;

      setState(() {
        _reports = reports;
        _isLoadingReports = false;
        _reportsError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingReports = false;
        _reportsError =
        'Could not load reports. Please try again.';
      });
    }
  }

  // تأكيد تسجيل الخروج.
  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Log Out'),
          content: const Text(
            'Are you sure you want to log out of your account?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomePage(),
      MyReportsScreen(
        userName: widget.userName,
        userEmail: widget.userEmail,
      ),
      _buildProfilePage(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE1E9FF),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'My Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // الصفحة الرئيسية.
  Widget _buildHomePage() {
    final query = _searchQuery.trim().toLowerCase();

    final reports = _reports.where((report) {
      final matchesCategory =
          _selectedCategory == 'All' ||
              report.category == _selectedCategory;

      final matchesSearch =
          query.isEmpty ||
              report.title.toLowerCase().contains(query) ||
              report.location.toLowerCase().contains(query) ||
              report.category.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hello,',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.userName,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172B4D),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE1E9FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.search,
                color: Color(0xFF3156A3),
                size: 28,
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        const Text(
          'Lost something?',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172B4D),
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Find your belongings or help someone find theirs.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),

        const SizedBox(height: 20),

        TextField(
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Search items or locations...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                label: 'Report Lost',
                icon: Icons.search_off,
                color: const Color(0xFF3156A3),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ReportLostScreen(
                          userEmail: widget.userEmail,
                        ),
                    ),
                  );

                  if (mounted) {
                    _loadReports();
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                label: 'Report Found',
                icon: Icons.inventory_2_outlined,
                color: const Color(0xFF16856B),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReportFoundScreen(
                        userEmail: widget.userEmail,
                      ),
                    ),
                  );

                  if (mounted) {
                    _loadReports();
                  }
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 26),

        const Text(
          'Browse Categories',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172B4D),
          ),
        ),

        const SizedBox(height: 12),

        _buildCategoriesSection(),

        const SizedBox(height: 24),

        Row(
          children: [
            const Expanded(
              child: Text(
                'Recent Reports',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172B4D),
                ),
              ),
            ),
            Text(
              '${reports.length} items',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (_isLoadingReports)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 36),
            child: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF3156A3),
              ),
            ),
          )
        else if (_reportsError != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 45,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 10),
                Text(
                  _reportsError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _isLoadingReports = true;
                      _reportsError = null;
                    });

                    _loadReports();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          )
        else if (reports.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off,
                    size: 54,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No reports found.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          else
            ...reports.reversed.map(
                  (report) => _buildReportCard(report),
            ),
      ],
    );
  }

  // عرض التصنيفات المحمّلة من قاعدة البيانات.
  Widget _buildCategoriesSection() {
    if (_isLoadingCategories) {
      return const SizedBox(
        height: 42,
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF3156A3),
            ),
          ),
        ),
      );
    }

    if (_categoryError != null) {
      return SizedBox(
        height: 42,
        child: Center(
          child: TextButton.icon(
            onPressed: () {
              setState(() {
                _isLoadingCategories = true;
                _categoryError = null;
              });

              _loadCategories();
            },
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Retry loading categories'),
          ),
        ),
      );
    }

    final categoryNames = [
      'All',
      ..._categories.map((category) => category.name),
    ];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categoryNames.length,
        separatorBuilder: (context, index) =>
        const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categoryNames[index];

          final categoryModel =
          index == 0 ? null : _categories[index - 1];

          final categoryLabel = categoryModel == null
              ? 'All'
              : categoryModel.emoji.isEmpty
              ? categoryModel.name
              : '${categoryModel.emoji} ${categoryModel.name}';

          final selected = category == _selectedCategory;

          return ChoiceChip(
            label: Text(categoryLabel),
            selected: selected,
            onSelected: (_) {
              setState(() {
                _selectedCategory = category;
              });
            },
            selectedColor: const Color(0xFF3156A3),
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: selected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w500,
            ),
            side: BorderSide.none,
          );
        },
      ),
    );
  }

  // زر الإبلاغ عن مفقود أو موجود.
  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 54,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  // بطاقة التقرير القادمة من قاعدة البيانات.
  Widget _buildReportCard(ReportModel report) {
    final isLost = report.type.toUpperCase() == 'LOST';

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFEAEDF2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ItemDetailsScreen(
                reportId: report.id,
                currentUserEmail: widget.userEmail,
              ),
            ),
          ).then((_) {
            if (mounted) {
              _loadReports();
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 66,
                height: 66,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F3F8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  report.emoji.isEmpty ? '📦' : report.emoji,
                  style: const TextStyle(fontSize: 32),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            report.title.isEmpty
                                ? 'Untitled item'
                                : report.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF172B4D),
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: Colors.grey,
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Text(
                      report.category.isEmpty
                          ? 'Other'
                          : report.category,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 15,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            report.location.isEmpty
                                ? 'Unknown location'
                                : report.location,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        _buildTag(
                          isLost ? 'LOST' : 'FOUND',
                          isLost
                              ? const Color(0xFFFFE8E5)
                              : const Color(0xFFDDF6E9),
                          isLost
                              ? const Color(0xFFB93828)
                              : const Color(0xFF137A4B),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: Text(
                            report.reportStatus,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // تصميم شارة LOST أو FOUND.
  Widget _buildTag(
      String label,
      Color background,
      Color foreground,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // صفحة الملف الشخصي.
  Widget _buildProfilePage() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 30),

        const CircleAvatar(
          radius: 46,
          backgroundColor: Color(0xFFE1E9FF),
          child: Icon(
            Icons.person,
            size: 50,
            color: Color(0xFF3156A3),
          ),
        ),

        const SizedBox(height: 16),

        Text(
          widget.userName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172B4D),
          ),
        ),

        const SizedBox(height: 6),

        Text(
          widget.userEmail,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 14,
          ),
        ),

        const SizedBox(height: 32),

        _buildProfileTile(
          icon: Icons.assignment_outlined,
          title: 'My Reports',
          subtitle: 'Manage the reports you submitted',
          onTap: () {
            setState(() {
              _selectedIndex = 1;
            });
          },
        ),

        const SizedBox(height: 12),

        _buildProfileTile(
          icon: Icons.info_outline,
          title: 'About FindIt',
          subtitle: 'University Lost and Found',
          onTap: () {
            showAboutDialog(
              context: context,
              applicationName: 'FindIt',
              applicationVersion: '1.0.0',
              applicationIcon: const Icon(
                Icons.search,
                size: 35,
                color: Color(0xFF3156A3),
              ),
              children: const [
                Text(
                  'FindIt helps university students and staff '
                      'report lost items and find belongings.',
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 28),

        OutlinedButton.icon(
          onPressed: _confirmLogout,
          icon: const Icon(Icons.logout),
          label: const Text('Log Out'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.redAccent,
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: const BorderSide(color: Colors.redAccent),
          ),
        ),
      ],
    );
  }

  // عناصر صفحة الملف الشخصي.
  Widget _buildProfileTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: const Color(0xFF3156A3),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}