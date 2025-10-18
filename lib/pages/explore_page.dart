import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simpleprojectone/utilities/services/navigation.dart';
import 'package:simpleprojectone/pages/lessons/lessons_page.dart';
import 'package:simpleprojectone/pages/profile.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});
  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _currentIndex = 1;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final User? _user = FirebaseAuth.instance.currentUser;

  // Articles data with actual content for read time calculation
  final List<Map<String, dynamic>> _articles = [
    {
      'id': '1',
      'title': 'Introduction to Machine Learning',
      'description': 'Learn the basics of machine learning and how it powers AI applications today.',
      'content': '''
Machine learning is a subset of artificial intelligence that enables computers to learn and make decisions without being explicitly programmed. It focuses on the development of algorithms that can access data and use it to learn for themselves. The process of learning begins with observations or data, such as examples, direct experience, or instruction, in order to look for patterns in data and make better decisions in the future based on the examples that we provide.

The primary aim is to allow computers to learn automatically without human intervention or assistance and adjust actions accordingly. Machine learning algorithms are often categorized as supervised or unsupervised. Supervised machine learning algorithms can apply what has been learned in the past to new data using labeled examples to predict future events. Starting from the analysis of a known training dataset, the learning algorithm produces an inferred function to make predictions about the output values.

Unsupervised machine learning algorithms are used when the information used to train is neither classified nor labeled. Unsupervised learning studies how systems can infer a function to describe a hidden structure from unlabeled data. The system doesn't figure out the right output, but it explores the data and can draw inferences from datasets to describe hidden structures from unlabeled data.
''',
      'imageUrl': 'https://images.unsplash.com/photo-1555949963-aa79dcee981c?w=500&h=300&fit=crop',
      'url': 'https://www.ibm.com/topics/machine-learning',
      'category': 'Beginner',
    },
    {
      'id': '2',
      'title': 'Neural Networks Explained',
      'description': 'A deep dive into how neural networks function and their applications.',
      'content': '''
Neural networks are a series of algorithms that endeavor to recognize underlying relationships in a set of data through a process that mimics the way the human brain operates. In this sense, neural networks refer to systems of neurons, either organic or artificial in nature. Neural networks can adapt to changing input; so the network generates the best possible result without needing to redesign the output criteria.

The concept of neural networks, which has its roots in artificial intelligence, is swiftly gaining popularity in the development of trading systems. Neural networks, in the world of finance, assist in the development of such processes as time-series forecasting, algorithmic trading, securities classification, credit risk modeling, and constructing proprietary indicators and price derivatives.

A neural network has layers of interconnected nodes. Each node is a perceptron and is similar to a multiple linear regression. The perceptron feeds the signal produced by a multiple linear regression into an activation function that may be nonlinear. In a multi-layered perceptron (MLP), perceptrons are arranged in interconnected layers. The input layer collects input patterns. The output layer has classifications or output signals to which input patterns may map.
''',
      'imageUrl': 'https://images.unsplash.com/photo-1620712943543-bcc4688e7485?w=500&h=300&fit=crop',
      'url': 'https://www.ibm.com/topics/neural-networks',
      'category': 'Intermediate',
    },
    {
      'id': '3',
      'title': 'The Future of AI in Healthcare',
      'description': 'How artificial intelligence is revolutionizing medical diagnostics and treatment.',
      'content': '''
Artificial intelligence in healthcare is an overarching term used to describe the use of machine-learning algorithms and software, or artificial intelligence (AI), to mimic human cognition in the analysis, presentation, and comprehension of complex medical and health care data. Specifically, AI is the ability of computer algorithms to approximate conclusions based solely on input data.

The primary aim of health-related AI applications is to analyze relationships between prevention or treatment techniques and patient outcomes. AI programs have been developed and applied to practices such as diagnosis processes, treatment protocol development, drug development, personalized medicine, and patient monitoring and care. AI can also be used to detect and monitor infectious diseases like COVID-19, tuberculosis, and malaria.

Major companies are actively working on the development of AI systems for healthcare. For instance, Google's DeepMind platform is being used by the UK National Health Service to detect certain health risks through data collected via a mobile app. Similarly, IBM's Watson uses a combination of machine learning and natural language processing to digest vast amounts of data and help physicians identify evidence-based treatment options for their patients.
''',
      'imageUrl': 'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=500&h=300&fit=crop',
      'url': 'https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6616181/',
      'category': 'Advanced',
    },
    {
      'id': '4',
      'title': 'Ethical Considerations in AI',
      'description': 'Exploring the moral implications and responsibilities in AI development.',
      'content': '''
The ethical considerations surrounding artificial intelligence are vast and complex. As AI systems become more integrated into our daily lives, questions about privacy, bias, accountability, and transparency become increasingly important. One of the primary concerns is algorithmic bias, where AI systems may perpetuate or even amplify existing societal biases present in their training data.

Another significant ethical issue is privacy. AI systems often require large amounts of data to function effectively, raising concerns about data collection, storage, and usage. The potential for surveillance and loss of personal privacy is a genuine concern that requires careful regulation and oversight.

Accountability is another crucial aspect. When AI systems make decisions that have significant consequences, it's essential to determine who is responsible for those decisions. This becomes particularly important in areas like autonomous vehicles, healthcare diagnostics, and financial systems where AI decisions can directly impact human lives and well-being.
''',
      'imageUrl': 'https://images.unsplash.com/photo-1563986768609-322da13575f3?w=500&h=300&fit=crop',
      'url': 'https://www.brookings.edu/research/why-america-needs-an-ai-ethics-committee/',
      'category': 'Philosophy',
    },
    {
      'id': '5',
      'title': 'Getting Started with TensorFlow',
      'description': 'A beginner-friendly guide to Google\'s powerful machine learning library.',
      'content': '''
TensorFlow is an open-source software library for machine learning and artificial intelligence. It can be used across a range of tasks but has a particular focus on training and inference of deep neural networks. TensorFlow was developed by the Google Brain team for internal Google use in research and production.

The library provides a flexible ecosystem of tools, libraries, and community resources that lets researchers push the state-of-the-art in ML and developers easily build and deploy ML-powered applications. TensorFlow offers multiple levels of abstraction so you can choose the right one for your needs. Build and train models by using the high-level Keras API, which makes getting started with TensorFlow and machine learning easy.

TensorFlow supports various types of neural networks including convolutional networks (CNN) and recurrent networks (RNN), as well as more complex models and ensembles. It also supports distributed computing, which allows for training models on large datasets across multiple GPUs or computers. This makes it particularly useful for large-scale machine learning tasks.
''',
      'imageUrl': 'https://images.unsplash.com/photo-1527474305487-b87b222841cc?w=500&h=300&fit=crop',
      'url': 'https://www.tensorflow.org/learn',
      'category': 'Beginner',
    },
    {
      'id': '6',
      'title': 'Natural Language Processing Basics',
      'description': 'How computers understand and process human language.',
      'content': '''
Natural Language Processing (NLP) is a branch of artificial intelligence that helps computers understand, interpret, and manipulate human language. NLP draws from many disciplines, including computer science and computational linguistics, in its pursuit to fill the gap between human communication and computer understanding.

The field of NLP includes several key areas: speech recognition, natural language understanding, and natural language generation. Speech recognition converts spoken language into text, while natural language understanding enables computers to understand commands without traditional programming syntax. Natural language generation creates human-like text from structured data.

Modern NLP techniques are based on machine learning, especially deep learning methods. These approaches have achieved remarkable results across various NLP tasks such as machine translation, sentiment analysis, question answering, and text summarization. The development of transformer architectures, like BERT and GPT, has particularly revolutionized the field, enabling more contextual understanding of language.
''',
      'imageUrl': 'https://images.unsplash.com/photo-1486312338219-ce68d2c6f44d?w=500&h=300&fit=crop',
      'url': 'https://www.analyticsvidhya.com/blog/2017/01/ultimate-guide-to-understand-implement-natural-language-processing-codes-in-python/',
      'category': 'Intermediate',
    },
    {
      'id': '7',
      'title': 'Computer Vision Fundamentals',
      'description': 'Understanding how machines interpret and analyze visual information.',
      'content': '''
Computer vision is a field of artificial intelligence that trains computers to interpret and understand the visual world. Using digital images from cameras and videos and deep learning models, machines can accurately identify and classify objects and then react to what they "see."

The field of computer vision includes several key tasks: image classification, object detection, image segmentation, and object tracking. Image classification involves categorizing entire images into predefined classes. Object detection goes further by identifying and locating objects within images. Image segmentation partitions an image into multiple segments to simplify analysis, while object tracking follows objects across video frames.

Modern computer vision relies heavily on convolutional neural networks (CNNs), which are particularly well-suited for processing pixel data. These networks can automatically learn hierarchical features from images, starting from simple edges and textures to more complex patterns and object parts. The development of architectures like ResNet, YOLO, and EfficientNet has dramatically improved the accuracy and efficiency of computer vision systems.
''',
      'imageUrl': 'https://images.unsplash.com/photo-1555255707-c07966088b7b?w=500&h=300&fit=crop',
      'url': 'https://www.ibm.com/topics/computer-vision',
      'category': 'Intermediate',
    },
    {
      'id': '8',
      'title': 'AI in Business Automation',
      'description': 'How AI is transforming business processes and increasing efficiency.',
      'content': '''
Artificial intelligence is revolutionizing business automation by enabling systems to perform tasks that typically require human intelligence. From customer service chatbots to predictive analytics and robotic process automation, AI is transforming how businesses operate across various industries.

One of the most significant applications of AI in business is in customer service. AI-powered chatbots and virtual assistants can handle routine customer inquiries 24/7, freeing human agents to focus on more complex issues. These systems use natural language processing to understand customer queries and provide relevant responses, continuously learning from interactions to improve their performance.

In manufacturing and supply chain management, AI algorithms optimize production schedules, predict maintenance needs, and manage inventory levels. Predictive maintenance uses machine learning to analyze equipment data and identify patterns that indicate potential failures, allowing businesses to perform maintenance before breakdowns occur. This approach reduces downtime and maintenance costs while improving overall operational efficiency.
''',
      'imageUrl': 'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=500&h=300&fit=crop',
      'url': 'https://hbr.org/2022/05/how-ai-is-changing-business',
      'category': 'Advanced',
    },
  ];

  // Calculate read time based on word count
  String _calculateReadTime(String content) {
    // Average reading speed (words per minute)
    const averageReadingSpeed = 200;

    // Count words in the content
    final words = content.split(RegExp(r'\s+'));
    final wordCount = words.length;

    // Calculate minutes (round up to nearest minute)
    final minutes = (wordCount / averageReadingSpeed).ceil();

    // Return formatted string
    return '$minutes min read';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);

    switch (index) {
      case 0: NavigationService.navigateToRoute(context, '/home'); break;
      case 1: break;
      case 2: NavigationService.navigateToReplacement(context, const LessonsPage()); break;
      case 3: NavigationService.navigateToReplacement(context, const ProfilePage()); break;
    }
  }

  Widget _buildBottomNavBar() {
    final theme = Theme.of(context);
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: _onTabTapped,
      backgroundColor: theme.colorScheme.surface,
      selectedItemColor: theme.colorScheme.primary,
      unselectedItemColor: theme.unselectedWidgetColor,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
        BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Lessons'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ],
    );
  }

  // Track reading session in Firestore
  Future<void> _startReadingSession(String articleId, String articleTitle, int estimatedReadTime) async {
    if (_user == null) return;

    final readingSessionRef = _firestore
        .collection('users')
        .doc(_user.uid)
        .collection('reading_sessions')
        .doc();

    await readingSessionRef.set({
      'articleId': articleId,
      'articleTitle': articleTitle,
      'estimatedReadTime': estimatedReadTime,
      'startTime': FieldValue.serverTimestamp(),
      'endTime': null,
      'durationInSeconds': 0,
      'completed': false,
    });

    // Store session ID for tracking
    _currentSessionId = readingSessionRef.id;
  }

  Future<void> _endReadingSession() async {
    if (_user == null || _currentSessionId.isEmpty) return;

    final sessionRef = _firestore
        .collection('users')
        .doc(_user.uid)
        .collection('reading_sessions')
        .doc(_currentSessionId);

    final sessionDoc = await sessionRef.get();
    if (sessionDoc.exists) {
      final startTime = sessionDoc['startTime'] as Timestamp;
      final endTime = Timestamp.now();
      final duration = endTime.seconds - startTime.seconds;

      await sessionRef.update({
        'endTime': endTime,
        'durationInSeconds': duration,
        'completed': true,
      });

      // Update user's total reading time
      await _updateTotalReadingTime(duration);

      // Log activity
      await _logReadingActivity(sessionDoc['articleTitle'], duration);
    }

    _currentSessionId = '';
  }

  Future<void> _updateTotalReadingTime(int additionalSeconds) async {
    if (_user == null) return;

    final userProgressRef = _firestore.collection('user_progress').doc(_user.uid);

    await userProgressRef.set({
      'totalReadingTime': FieldValue.increment(additionalSeconds),
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _logReadingActivity(String articleTitle, int duration) async {
    if (_user == null) return;

    await _firestore
        .collection('users')
        .doc(_user.uid)
        .collection('activities')
        .add({
      'action': 'Article Read',
      'details': 'Read "$articleTitle" for ${duration ~/ 60} minutes',
      'timestamp': FieldValue.serverTimestamp(),
      'type': 'reading',
    });
  }

  String _currentSessionId = '';

  Future<void> _launchURL(String url, String articleId, String articleTitle, String content) async {
    // Calculate estimated read time in minutes
    final words = content.split(RegExp(r'\s+'));
    final wordCount = words.length;
    final estimatedMinutes = (wordCount / 200).ceil();

    // Start tracking reading time
    await _startReadingSession(articleId, articleTitle, estimatedMinutes);

    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);

      // End reading session when returning from browser
      await _endReadingSession();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not launch $url')));

      // If launch fails, end the session
      await _endReadingSession();
    }
  }

  List<Map<String, dynamic>> _getFilteredArticles() {
    if (_searchQuery.isEmpty) return _articles;
    return _articles.where((article) {
      return article['title'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          article['description'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          article['category'].toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredArticles = _getFilteredArticles();

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      bottomNavigationBar: _buildBottomNavBar(),
      body: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -50,
            right: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.secondary.withOpacity(0.1),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _buildSearchBar(theme),
                const SizedBox(height: 20),
                _buildCategoriesRow(theme),
                const SizedBox(height: 20),
                _buildArticlesList(filteredArticles, theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        style: TextStyle(color: theme.textTheme.bodyLarge!.color),
        decoration: InputDecoration(
          hintText: 'Search AI articles...',
          hintStyle: TextStyle(color: theme.hintColor),
          prefixIcon: Icon(Icons.search, color: theme.hintColor),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.clear, color: theme.hintColor),
            onPressed: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        ),
      ),
    );
  }

  Widget _buildCategoriesRow(ThemeData theme) {
    final categories = ['All', 'Beginner', 'Intermediate', 'Advanced', 'Philosophy'];
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Text(categories[index]),
              selected: _searchQuery.toLowerCase() == categories[index].toLowerCase(),
              onSelected: (selected) {
                setState(() {
                  _searchQuery = selected ? categories[index] : '';
                  _searchController.text = _searchQuery;
                });
              },
              selectedColor: theme.colorScheme.primary,
              labelStyle: TextStyle(
                color: _searchQuery.toLowerCase() == categories[index].toLowerCase()
                    ? Colors.white
                    : theme.textTheme.bodySmall!.color,
              ),
              backgroundColor: theme.colorScheme.surface,
            ),
          );
        },
      ),
    );
  }

  Widget _buildArticlesList(List<Map<String, dynamic>> articles, ThemeData theme) {
    if (articles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 50, color: theme.disabledColor),
            const SizedBox(height: 20),
            Text(
              'No articles found',
              style: TextStyle(color: theme.disabledColor, fontSize: 18),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: articles.length,
      itemBuilder: (context, index) => _buildArticleCard(articles[index], theme),
    );
  }

  Widget _buildArticleCard(Map<String, dynamic> article, ThemeData theme) {
    final readTime = _calculateReadTime(article['content']);

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: theme.colorScheme.surface,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _launchURL(article['url'], article['id'], article['title'], article['content']),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              child: Image.network(
                article['imageUrl'],
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 180,
                    color: theme.disabledColor.withOpacity(0.3),
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 180,
                  color: theme.disabledColor.withOpacity(0.3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.broken_image, color: theme.disabledColor, size: 50),
                      const SizedBox(height: 8),
                      Text(
                        'Failed to load image',
                        style: TextStyle(color: theme.disabledColor),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(article['category']).withOpacity(0.8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          article['category'],
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        readTime, // Now using calculated read time
                        style: TextStyle(color: theme.hintColor, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    article['title'],
                    style: TextStyle(
                        color: theme.textTheme.bodyLarge!.color,
                        fontSize: 18,
                        fontWeight: FontWeight.bold
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    article['description'],
                    style: TextStyle(
                        color: theme.textTheme.bodySmall!.color,
                        fontSize: 14
                    ),
                  ),
                  const SizedBox(height: 15),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _launchURL(article['url'], article['id'], article['title'], article['content']),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text('Read Article', style: TextStyle(color: Colors.blueAccent)),
                          SizedBox(width: 5),
                          Icon(Icons.arrow_forward, size: 16, color: Colors.blueAccent),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Beginner':
        return Colors.green;
      case 'Intermediate':
        return Colors.orange;
      case 'Advanced':
        return Colors.red;
      case 'Philosophy':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }
}