import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:simpleprojectone/pages/learning/ai_courses_page.dart';
import 'package:simpleprojectone/utilities/services/navigation.dart';

class LearningPage extends StatelessWidget {
  LearningPage({super.key});

  final List<Map<String, dynamic>> _courses = [
    {
      'icon': Iconsax.cpu,
      'title': 'AI Fundamentals',
      'description': 'Core concepts of artificial intelligence and machine learning foundations',
      'color': Colors.blueAccent,
      'courseId': 'ai-fundamentals',
    },
    {
      'icon': Iconsax.message_text,
      'title': 'Prompt Engineering',
      'description': 'Master effective AI communication and instruction techniques',
      'color': Colors.green,
      'courseId': 'prompt-engineering',
    },
    {
      'icon': Iconsax.image,
      'title': 'AI Art Generation',
      'description': 'Create stunning visual art with AI tools and techniques',
      'color': Colors.purpleAccent,
      'courseId': 'ai-art',
    },
    {
      'icon': Iconsax.code,
      'title': 'AI Programming',
      'description': 'Code smarter with AI assistants and development tools',
      'color': Colors.orange,
      'courseId': 'ai-programming',
    },
    {
      'icon': Iconsax.chart,
      'title': 'Data Science',
      'description': 'AI for data analysis, insights, and predictive modeling',
      'color': Colors.teal,
      'courseId': 'data-science',
    },
    {
      'icon': Iconsax.global,
      'title': 'AI Applications',
      'description': 'Real-world AI implementations across industries',
      'color': Colors.pink,
      'courseId': 'ai-applications',
    },
    {
      'icon': Iconsax.shield_tick,
      'title': 'AI Ethics',
      'description': 'Responsible AI development and ethical considerations',
      'color': Colors.yellow,
      'courseId': 'ai-ethics',
    },
    {
      'icon': Iconsax.trend_up,
      'title': 'Future of AI',
      'description': 'Emerging trends, technologies, and future directions',
      'color': Colors.redAccent,
      'courseId': 'ai-future',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 150,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('AI Learning Hub'),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.primary.withOpacity(0.5),
                      theme.colorScheme.secondary.withOpacity(0.5),
                    ],
                  ),
                ),
              ),
            ),
            pinned: true,
            backgroundColor: Colors.transparent,
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
              ),
              delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                    _buildCourseCard(
                      context,
                      icon: _courses[index]['icon'],
                      title: _courses[index]['title'],
                      description: _courses[index]['description'],
                      color: _courses[index]['color'],
                      courseId: _courses[index]['courseId'],
                    ),
                childCount: _courses.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseCard(BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required String courseId,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () =>
            NavigationService.navigateTo(
              context,
              AICoursePage(
                  courseId: courseId),
            ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.3),
                color.withOpacity(0.1),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.2),
                  border: Border.all(color: color, width: 2),
                ),
                child: Icon(icon, size: 24, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),
              Icon(Icons.arrow_right_rounded, color: color, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}