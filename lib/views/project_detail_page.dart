import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import 'package:dotted_border/dotted_border.dart';
import '../viewmodels/project_viewmodel.dart';
import '../models/project_detail_model.dart';
import 'system_test_page.dart';
import 'choose_modality_page.dart';
import 'package:fl_chart/fl_chart.dart';

class ProjectDetailPage extends StatefulWidget {
  const ProjectDetailPage({super.key});

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  String? projectId;
  final PageController _pageController = PageController();
  int _currentPage = 0;
  static const int _systemsPerPage = 4;
  int touchedIndex = -1;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (projectId == null) {
      projectId = ModalRoute.of(context)!.settings.arguments as String;
      // Fetch data immediately when page loads
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Provider.of<ProjectViewModel>(context, listen: false)
            .fetchProjectDetail(projectId!);
      });
    }
  }

  /// Calculate total number of carousel pages (groups of 4)
  int _getTotalPages(int totalSystems) {
    return (totalSystems / _systemsPerPage).ceil();
  }

  /// Get the systems for a specific page index
  List<SystemModel> _getSystemsForPage(List<SystemModel> allSystems, int pageIndex) {
    final start = pageIndex * _systemsPerPage;
    final end = (start + _systemsPerPage).clamp(0, allSystems.length);
    return allSystems.sublist(start, end);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFFFF0ED), Color(0xFFFDFCEB)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Row(
                  children: [
                    Image.asset('assets/logo.png', width: 28, height: 28, errorBuilder: (context, error, stackTrace) => const Icon(Icons.hub, color: Color(0xFFE91E63), size: 28)),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Intelligence Creation',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildNeoButton(
                      text: '← Back',
                      color: Colors.white,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              
              // Main Content
              Expanded(
                child: Consumer<ProjectViewModel>(
                  builder: (context, viewModel, child) {
                    if (viewModel.isDetailLoading) {
                      return const Center(child: CircularProgressIndicator(color: Colors.black));
                    }

                    if (viewModel.errorMessage.isNotEmpty && viewModel.currentProjectDetail == null) {
                      return Center(child: Text(viewModel.errorMessage, style: const TextStyle(color: Colors.red)));
                    }

                    final detail = viewModel.currentProjectDetail;
                    if (detail == null) {
                      return const Center(child: Text('Data project tidak ditemukan.'));
                    }

                    int structuredCount = detail.systems.where((s) => s.modality.toLowerCase() == 'structured').length;
                    int nlpCount = detail.systems.where((s) => s.modality.toLowerCase() == 'nlp').length;
                    int visionCount = detail.systems.where((s) => s.modality.toLowerCase() == 'vision' || s.modality.toLowerCase() == 'cv').length;

                    final filteredSystems = detail.systems.where((sys) {
                      return sys.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                             sys.modality.toLowerCase().contains(_searchQuery.toLowerCase());
                    }).toList();
                    final totalPages = _getTotalPages(filteredSystems.length);

                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title & Add Button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      detail.name,
                                      style: const TextStyle(
                                        fontSize: 32, // Reduced from 42 to fit better
                                        fontWeight: FontWeight.w900,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF333333),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'ID: ${detail.projectId}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              _buildNeoButton(
                                text: '+ Develop New System',
                                color: const Color(0xFFA5D6A7),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ChooseModalityPage(
                                        projectId: detail.projectId,
                                        projectName: detail.name,
                                      ),
                                    ),
                                  ).then((_) {
                                    if (context.mounted) {
                                      Provider.of<ProjectViewModel>(context, listen: false)
                                          .fetchProjectDetail(detail.projectId);
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          
                          // System Overview Card
                          _buildSystemOverviewCard(structuredCount, nlpCount, visionCount),
                          const SizedBox(height: 48),
                          
                          // Search Bar
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.black, width: 2),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black,
                                  offset: Offset(3, 3),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (value) {
                                setState(() {
                                  _searchQuery = value;
                                  _currentPage = 0;
                                });
                              },
                              decoration: const InputDecoration(
                                hintText: 'Search systems...',
                                hintStyle: TextStyle(color: Colors.black38, fontWeight: FontWeight.bold),
                                prefixIcon: Icon(Icons.search, color: Colors.black),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Deployed Systems Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'DEPLOYED SYSTEMS (${filteredSystems.length})',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black54,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              if (filteredSystems.isNotEmpty && totalPages > 1)
                                Text(
                                  '${_currentPage + 1} / $totalPages',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black38,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          if (filteredSystems.isEmpty)
                            _buildEmptyState()
                          else
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  height: 440,
                                  child: PageView.builder(
                                    controller: _pageController,
                                    itemCount: totalPages,
                                    onPageChanged: (int page) {
                                      setState(() {
                                        _currentPage = page;
                                      });
                                    },
                                    itemBuilder: (context, pageIndex) {
                                      final pageSystems = _getSystemsForPage(filteredSystems, pageIndex);
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                        child: _buildSystemGrid(pageSystems),
                                      );
                                    },
                                  ),
                                ),
                                // Navigation Arrows
                                if (_currentPage > 0)
                                  Positioned(
                                    left: 0,
                                    child: _buildCarouselArrow(
                                      icon: Icons.chevron_left,
                                      onPressed: () {
                                        _pageController.previousPage(
                                          duration: const Duration(milliseconds: 300),
                                          curve: Curves.easeInOut,
                                        );
                                      },
                                    ),
                                  ),
                                if (_currentPage < totalPages - 1)
                                  Positioned(
                                    right: 0,
                                    child: _buildCarouselArrow(
                                      icon: Icons.chevron_right,
                                      onPressed: () {
                                        _pageController.nextPage(
                                          duration: const Duration(milliseconds: 300),
                                          curve: Curves.easeInOut,
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          // Page Indicator Dots
                          if (filteredSystems.isNotEmpty && totalPages > 1)
                            Padding(
                              padding: const EdgeInsets.only(top: 16.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(totalPages, (index) {
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                    width: _currentPage == index ? 24 : 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: _currentPage == index
                                          ? Colors.black87
                                          : Colors.black26,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  );
                                }),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build a 2×2 grid of system cards for one carousel page
  Widget _buildSystemGrid(List<SystemModel> systems) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.92,
      ),
      itemCount: systems.length,
      itemBuilder: (context, index) {
        return _buildSystemItemCompact(systems[index]);
      },
    );
  }

  /// Compact system card for 2×2 grid display
  Widget _buildSystemItemCompact(SystemModel sys) {
    Color accentColor = Colors.grey;
    if (sys.modality.toLowerCase() == 'structured') {
      accentColor = const Color(0xFF9070E0);
    } else if (sys.modality.toLowerCase() == 'nlp') {
      accentColor = const Color(0xFF20C997);
    } else if (sys.modality.toLowerCase() == 'vision' || sys.modality.toLowerCase() == 'cv') {
      accentColor = const Color(0xFFFF6B6B);
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SystemTestPage(
              system: sys,
              projectId: projectId!,
            ),
          ),
        ).then((_) {
          if (context.mounted) {
            Provider.of<ProjectViewModel>(context, listen: false)
                .fetchProjectDetail(projectId!);
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0xFF1A1A1A),
              offset: Offset(3, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modality tag
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: accentColor, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    sys.modality.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // System name
            Expanded(
              child: Text(
                sys.name,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Builder(
                builder: (context) {
                  final metricsList = sys.metrics.entries.toList();
                  if (metricsList.isEmpty) {
                    return Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'STATUS',
                                style: TextStyle(color: Colors.black38, fontSize: 7, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Pending',
                                style: TextStyle(color: Colors.black87, fontSize: 11, fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              metricsList[0].key.toUpperCase(),
                              style: const TextStyle(color: Colors.black38, fontSize: 7, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              metricsList[0].value.toString(),
                              style: const TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.w900),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (metricsList.length > 1) ...[
                        const SizedBox(width: 4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                metricsList[1].key.toUpperCase(),
                                style: const TextStyle(color: Colors.black38, fontSize: 7, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                metricsList[1].value.toString(),
                                style: const TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.w900),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  );
                }
              ),
            ),
            const SizedBox(height: 8),
            // View & Test button
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SystemTestPage(
                            system: sys,
                            projectId: projectId!,
                          ),
                        ),
                      ).then((_) {
                        if (context.mounted) {
                          Provider.of<ProjectViewModel>(context, listen: false)
                              .fetchProjectDetail(projectId!);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.black, width: 1.2),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'View & Test',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () async {
                    bool confirm = await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete System', style: TextStyle(fontWeight: FontWeight.bold)),
                        content: const Text('Are you sure you want to delete this system? This action cannot be undone.'),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: Colors.black, width: 2),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ) ?? false;

                    if (confirm && context.mounted) {
                      final vm = Provider.of<ProjectViewModel>(context, listen: false);
                      bool success = await vm.deleteSystem(sys.id);
                      if (success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('System deleted successfully')));
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Gagal menghapus system. Pastikan server terhubung dan coba lagi.'),
                          backgroundColor: Colors.red,
                        ));
                      }
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B6B),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.black, width: 1.2),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarouselArrow({required IconData icon, required VoidCallback onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.black, size: 24),
      ),
    );
  }

  Widget _buildNeoButton({required String text, required Color color, required VoidCallback onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(4, 4),
            ),
          ],
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildSystemOverviewCard(int structured, int nlp, int vision) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black,
            offset: Offset(6, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'System Overview',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Distribution of intelligence modules across data modalities.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 32),
          if (structured == 0 && nlp == 0 && vision == 0)
            const Center(
              child: Text(
                'No data available',
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          else
            Column(
              children: [
                Center(
                  child: SizedBox(
                    width: 200,
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (FlTouchEvent event, pieTouchResponse) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  pieTouchResponse == null ||
                                  pieTouchResponse.touchedSection == null) {
                                touchedIndex = -1;
                                return;
                              }
                              touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        sectionsSpace: 2,
                        centerSpaceRadius: 0,
                        sections: _showingSections(structured, nlp, vision),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    if (structured > 0) _buildLegendItem('Structured', const Color(0xFF9070E0)),
                    if (nlp > 0) _buildLegendItem('Unstructured/NLP', const Color(0xFF20C997)),
                    if (vision > 0) _buildLegendItem('Computer Vision', const Color(0xFFFF6B6B)),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _showingSections(int structured, int nlp, int vision) {
    int total = structured + nlp + vision;
    if (total == 0) return [];
    
    final List<PieChartSectionData> sections = [];
    int index = 0;
    
    if (structured > 0) {
      final isTouched = index == touchedIndex;
      final radius = isTouched ? 110.0 : 100.0;
      final fontSize = isTouched ? 16.0 : 12.0;
      sections.add(PieChartSectionData(
        color: const Color(0xFF9070E0),
        value: structured.toDouble(),
        title: '$structured',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: const [Shadow(color: Colors.black, blurRadius: 2)],
        ),
      ));
      index++;
    }
    
    if (nlp > 0) {
      final isTouched = index == touchedIndex;
      final radius = isTouched ? 110.0 : 100.0;
      final fontSize = isTouched ? 16.0 : 12.0;
      sections.add(PieChartSectionData(
        color: const Color(0xFF20C997),
        value: nlp.toDouble(),
        title: '$nlp',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: const [Shadow(color: Colors.black, blurRadius: 2)],
        ),
      ));
      index++;
    }
    
    if (vision > 0) {
      final isTouched = index == touchedIndex;
      final radius = isTouched ? 110.0 : 100.0;
      final fontSize = isTouched ? 16.0 : 12.0;
      sections.add(PieChartSectionData(
        color: const Color(0xFFFF6B6B),
        value: vision.toDouble(),
        title: '$vision',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: const [Shadow(color: Colors.black, blurRadius: 2)],
        ),
      ));
      index++;
    }
    
    return sections;
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String value, String label, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return DottedBorder(
      color: Colors.black45,
      strokeWidth: 2,
      dashPattern: const [6, 4],
      borderType: BorderType.RRect,
      radius: const Radius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 32),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Text(
              'No systems found in this project.',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Initiate your first machine intelligence pipeline to see results here.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _buildNeoButton(
              text: 'Start Developing',
              color: const Color(0xFFA5D6A7),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemItem(SystemModel sys) {
    Color accentColor = Colors.grey;
    if (sys.modality.toLowerCase() == 'structured') {
      accentColor = const Color(0xFF9070E0);
    } else if (sys.modality.toLowerCase() == 'nlp') {
      accentColor = const Color(0xFF20C997);
    } else if (sys.modality.toLowerCase() == 'vision' || sys.modality.toLowerCase() == 'cv') {
      accentColor = const Color(0xFFFF6B6B);
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF1A1A1A),
            offset: Offset(6, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: accentColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                sys.modality.toUpperCase(),
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            sys.name,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Builder(
              builder: (context) {
                final metricsList = sys.metrics.entries.toList();
                if (metricsList.isEmpty) {
                  return Row(
                    children: [
                      _buildMetricItem('STATUS', 'Pending'),
                    ],
                  );
                }
                return Row(
                  children: [
                    _buildMetricItem(metricsList[0].key.toUpperCase(), metricsList[0].value.toString()),
                    if (metricsList.length > 1) ...[
                      const SizedBox(width: 40),
                      _buildMetricItem(metricsList[1].key.toUpperCase(), metricsList[1].value.toString()),
                    ],
                  ],
                );
              }
            ),
          ),
          const SizedBox(height: 24),
          // View & Test Button
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SystemTestPage(
                    system: sys,
                    projectId: projectId!,
                  ),
                ),
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black,
                    offset: Offset(3, 3),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                'View & Test',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.black38, fontSize: 9, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}

class NeoPieChartPainter extends CustomPainter {
  final int structured;
  final int nlp;
  final int vision;

  NeoPieChartPainter({
    required this.structured,
    required this.nlp,
    required this.vision,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double total = (structured + nlp + vision).toDouble();
    if (total == 0) return;

    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double radius = math.min(cx, cy);
    final Rect rect = Rect.fromCircle(center: Offset(cx, cy), radius: radius);

    double startAngle = -math.pi / 2;

    void drawSlice(double value, Color color) {
      if (value == 0) return;
      final sweepAngle = (value / total) * 2 * math.pi;
      
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      
      canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
      
      final borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
        
      canvas.drawArc(rect, startAngle, sweepAngle, true, borderPaint);

      startAngle += sweepAngle;
    }

    drawSlice(structured.toDouble(), const Color(0xFF9070E0)); // Structured
    drawSlice(nlp.toDouble(), const Color(0xFF20C997)); // NLP
    drawSlice(vision.toDouble(), const Color(0xFFFF6B6B)); // Vision
    
    // Draw outer circle just in case
    final borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(Offset(cx, cy), radius, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
