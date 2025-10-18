import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:simpleprojectone/utilities/services/navigation.dart';

class AICoursePage extends StatelessWidget {
  final String courseId;
  AICoursePage({super.key, required this.courseId});

  final Map<String, Map<String, dynamic>> _courses = {
    'ai-fundamentals': {
      'title': 'AI Fundamentals',
      'icon': Iconsax.cpu,
      'color': Colors.blueAccent,
      'content': '''
## 🧠 Core AI Concepts

### What is Artificial Intelligence?
AI refers to machines designed to perform tasks that typically require human intelligence.

### Key Components:
- **Machine Learning**: Systems that learn from data
- **Neural Networks**: Brain-inspired algorithms
- **Natural Language Processing**: Understanding human language

### Real-World Examples:
- Smart assistants (Siri, Alexa)
- Recommendation systems
- Fraud detection

### Historical Context:
The field of AI research was born at a workshop at Dartmouth College in 1956, where the term "Artificial Intelligence" was coined. Early AI research in the 1950s explored topics like problem solving and symbolic methods.

### Types of AI:
1. **Narrow AI**: Designed to perform a narrow task (e.g., facial recognition, internet searches)
2. **General AI**: Would outperform humans at nearly every cognitive task
3. **Superintelligent AI**: Would surpass human intelligence and ability

### Machine Learning Approaches:
- **Supervised Learning**: Training with labeled data
- **Unsupervised Learning**: Finding patterns in unlabeled data
- **Reinforcement Learning**: Learning through rewards and punishments

### Current Challenges:
- Data quality and availability
- Computational resources
- Interpretability and explainability
- Ethical considerations
''',
    },
    'prompt-engineering': {
      'title': 'Prompt Engineering',
      'icon': Iconsax.message_text,
      'color': Colors.green,
      'content': '''
## ✍️ Mastering AI Communication

### Principles of Effective Prompts:
1. **Clarity**: Be specific with your requests
2. **Context**: Provide relevant background
3. **Constraints**: Define boundaries

### Advanced Techniques:
- Few-shot prompting
- Chain-of-thought prompting
- Role assignment

### Practical Applications:
- Content generation
- Data extraction
- Creative writing

### Prompt Structure:
A well-crafted prompt typically includes:
1. **Instruction**: The task you want the AI to perform
2. **Context**: Background information to guide the response
3. **Input Data**: The information you want processed
4. **Output Indicator**: The format you want the response in

### Common Pitfalls:
- Vague or ambiguous language
- Assuming AI has context it doesn't possess
- Not providing enough examples for complex tasks

### Iterative Refinement:
Prompt engineering is often an iterative process where you:
1. Create an initial prompt
2. Test it with the AI
3. Analyze the results
4. Refine the prompt based on what worked and what didn't

### Specialized Techniques:
- **Zero-shot prompting**: Asking without examples
- **One-shot prompting**: Providing one example
- **Few-shot prompting**: Providing several examples
- **Chain-of-thought**: Asking the AI to explain its reasoning

### Domain-Specific Prompting:
Different domains require specialized approaches:
- **Creative writing**: Focus on tone, style, and narrative elements
- **Technical tasks**: Emphasize precision, format, and logical structure
- **Data analysis**: Specify output format and required calculations
''',
    },
    'ai-art': {
      'title': 'AI Art Generation',
      'icon': Iconsax.image,
      'color': Colors.purpleAccent,
      'content': '''
## 🎨 Creative AI Tools

### Popular Platforms:
- **DALL·E**: Text-to-image generation
- **Midjourney**: Artistic creations
- **Stable Diffusion**: Open-source solution

### Techniques:
- Style transfer
- Image-to-image generation
- Prompt engineering for art

### Ethical Considerations:
- Copyright issues
- Artist compensation
- Authenticity concerns

### Historical Development:
AI art generation has evolved rapidly since the early 2010s. Key milestones include:
- 2014: Introduction of Generative Adversarial Networks (GANs)
- 2021: Release of DALL-E by OpenAI
- 2022: Stable Diffusion makes high-quality AI art accessible

### Technical Approaches:
1. **GANs (Generative Adversarial Networks)**: Two neural networks competing against each other
2. **Diffusion Models**: Gradually adding and removing noise to generate images
3. **Transformers**: Using attention mechanisms to understand text prompts

### Creative Techniques:
- **Style blending**: Combining multiple artistic styles
- **Prompt crafting**: Using specific descriptive language
- **Iterative refinement**: Gradually improving results through multiple generations
- **Seed control**: Using specific random seeds to reproduce results

### Commercial Applications:
- Concept art for games and films
- Marketing and advertising materials
- Product design and prototyping
- Personalized artwork and avatars

### Ethical Debates:
- **Originality**: Can AI-generated art be considered original?
- **Attribution**: How should AI-assisted artwork be credited?
- **Economic impact**: Effects on human artists' livelihoods
- **Copyright status**: Legal status of AI-generated works

### Best Practices:
- Disclose AI involvement in artwork
- Respect copyright and intellectual property
- Continue to support human artists
- Experiment with hybrid human-AI workflows
''',
    },
    'ai-programming': {
      'title': 'AI Programming',
      'icon': Iconsax.code,
      'color': Colors.orange,
      'content': '''
## 💻 AI-Assisted Coding

### Popular Tools:
- **GitHub Copilot**
- **Amazon CodeWhisperer**
- **ChatGPT for Coding**

### Benefits:
- Faster development
- Reduced errors
- Learning assistance

### Best Practices:
- Code review AI suggestions
- Understand generated code
- Combine with human expertise

### Programming Languages for AI:
- **Python**: Dominant language with extensive libraries
- **R**: Strong in statistical analysis and visualization
- **Julia**: Emerging language with high performance
- **JavaScript/TypeScript**: For web-based AI applications

### Key Libraries and Frameworks:
- **TensorFlow**: Google's open-source machine learning framework
- **PyTorch**: Facebook's research-focused framework
- **Scikit-learn**: Machine learning library for traditional algorithms
- **Keras**: High-level neural networks API

### Development Workflow:
1. **Problem formulation**: Defining what you want to solve
2. **Data preparation**: Cleaning and organizing data
3. **Model selection**: Choosing appropriate algorithms
4. **Training**: Teaching the model with your data
5. **Evaluation**: Testing model performance
6. **Deployment**: Implementing the solution

### AI-Assisted Development Techniques:
- **Code completion**: AI suggesting next lines of code
- **Bug detection**: Identifying potential errors
- **Documentation generation**: Creating comments and docs
- **Test generation**: Writing unit tests automatically

### Ethical Programming Considerations:
- Bias in training data leading to biased algorithms
- Privacy concerns with user data
- Security vulnerabilities in AI systems
- Environmental impact of training large models

### Future Trends:
- More sophisticated AI pair programmers
- Domain-specific AI coding assistants
- Improved code explanation and documentation
- Automated refactoring and optimization
''',
    },
    'data-science': {
      'title': 'Data Science',
      'icon': Iconsax.chart,
      'color': Colors.teal,
      'content': '''
## 📊 AI for Data Analysis

### Key Applications:
- Predictive analytics
- Pattern recognition
- Anomaly detection

### Common Algorithms:
- Linear regression
- Decision trees
- Neural networks

### Tools:
- Python (Pandas, NumPy)
- TensorFlow
- PyTorch

### Data Science Process:
1. **Problem definition**: Understanding the business problem
2. **Data collection**: Gathering relevant data
3. **Data cleaning**: Handling missing values and outliers
4. **Exploratory analysis**: Understanding patterns and relationships
5. **Model building**: Creating predictive models
6. **Validation**: Testing model accuracy
7. **Deployment**: Implementing the solution
8. **Monitoring**: Tracking performance over time

### Machine Learning Techniques:
- **Supervised learning**: Predict outcomes from labeled data
- **Unsupervised learning**: Find patterns in unlabeled data
- **Semi-supervised learning**: Combine labeled and unlabeled data
- **Reinforcement learning**: Learn through trial and error

### Data Visualization:
- **Matplotlib**: Basic plotting library
- **Seaborn**: Statistical data visualization
- **Plotly**: Interactive visualizations
- **Tableau**: Business intelligence platform

### Big Data Technologies:
- **Hadoop**: Distributed processing framework
- **Spark**: In-memory data processing
- **Kafka**: Real-time data streaming
- **NoSQL databases**: Handling unstructured data

### Ethical Considerations:
- Privacy protection
- Algorithmic fairness
- Transparency in automated decisions
- Responsible data sharing

### Career Paths:
- Data analyst
- Machine learning engineer
- Data engineer
- Business intelligence analyst
- AI researcher
''',
    },
    'ai-applications': {
      'title': 'AI Applications',
      'icon': Iconsax.global,
      'color': Colors.pink,
      'content': '''
## 🌍 Real-World AI Uses

### Industry Applications:
- **Healthcare**: Diagnosis assistance
- **Finance**: Fraud detection
- **Retail**: Personalized recommendations
- **Manufacturing**: Quality control

### Case Studies:
- Self-driving cars
- Smart assistants
- Content moderation

### Healthcare Innovations:
- **Medical imaging analysis**: Detecting tumors in radiology scans
- **Drug discovery**: Accelerating pharmaceutical research
- **Personalized medicine**: Tailoring treatments to individuals
- **Health monitoring**: Wearable devices tracking vital signs

### Financial Services:
- **Algorithmic trading**: Automated stock trading systems
- **Credit scoring**: Assessing borrower risk
- **Customer service**: Chatbots handling inquiries
- **Regulatory compliance**: Monitoring for suspicious activities

### Retail and E-commerce:
- **Recommendation engines**: Suggesting products based on behavior
- **Inventory management**: Predicting demand and optimizing stock
- **Visual search**: Finding products using images
- **Dynamic pricing**: Adjusting prices based on market conditions

### Manufacturing and Logistics:
- **Predictive maintenance**: Anticipating equipment failures
- **Supply chain optimization**: Streamlining logistics
- **Quality control**: Automated inspection of products
- **Robotics**: Autonomous machines in warehouses

### Transportation:
- **Autonomous vehicles**: Self-driving cars and trucks
- **Traffic management**: Optimizing traffic flow in cities
- **Route planning**: Finding most efficient paths
- **Ride-sharing**: Matching drivers and passengers

### Education:
- **Personalized learning**: Adapting content to student needs
- **Automated grading**: Evaluating assignments and tests
- **Content creation**: Generating educational materials
- **Student support**: Chatbots answering questions

### Environmental Applications:
- **Climate modeling**: Predicting climate change impacts
- **Wildlife conservation**: Monitoring endangered species
- **Precision agriculture**: Optimizing farming practices
- **Energy management**: Smart grid optimization
''',
    },
    'ai-ethics': {
      'title': 'AI Ethics',
      'icon': Iconsax.shield_tick,
      'color': Colors.yellow,
      'content': '''
## ⚖️ Responsible AI

### Key Concerns:
- Bias in algorithms
- Privacy issues
- Job displacement
- Autonomous weapons

### Frameworks:
- Fairness guidelines
- Transparency standards
- Accountability measures

### Best Practices:
- Diverse training data
- Human oversight
- Continuous monitoring

### Types of Bias in AI:
- **Data bias**: Training data doesn't represent reality
- **Algorithmic bias**: The algorithm itself creates unfair outcomes
- **Measurement bias**: Problems with how success is measured
- **Representation bias**: Certain groups are underrepresented

### Privacy Challenges:
- **Data collection**: How much data is really needed?
- **Consent**: Are users fully informed about data usage?
- **Security**: Protecting sensitive information from breaches
- **Anonymization**: Truly removing identifying information

### Accountability Frameworks:
- **Explainability**: Can decisions be understood by humans?
- **Auditability**: Can systems be examined for compliance?
- **Redress**: Is there a process to challenge incorrect decisions?
- **Liability**: Who is responsible when AI systems fail?

### Regulatory Landscape:
- **GDPR**: European data protection regulation
- **Algorithmic Accountability Act**: Proposed US legislation
- **AI Act**: EU's comprehensive AI regulation
- **Sector-specific guidelines**: Regulations for healthcare, finance, etc.

### Ethical Design Principles:
1. **Human-centricity**: AI should benefit humanity
2. **Fairness**: Systems should be just and unbiased
3. **Transparency**: Operations should be understandable
4. **Accountability**: Clear responsibility for outcomes
5. **Privacy**: Respect for personal information
6. **Security**: Protection against malicious use

### Implementation Strategies:
- Ethics review boards
- Impact assessments
- Diverse development teams
- Public consultation processes
- Ongoing monitoring and evaluation
''',
    },
    'ai-future': {
      'title': 'Future of AI',
      'icon': Iconsax.trend_up,
      'color': Colors.redAccent,
      'content': '''
## 🔮 Emerging Trends

### Technological Advances:
- AGI development
- Quantum AI
- Neuromorphic computing

### Societal Impact:
- Workplace transformation
- Education evolution
- Healthcare revolution

### Challenges:
- Regulation needs
- Ethical dilemmas
- Security concerns

### Path to Artificial General Intelligence (AGI):
- **Current limitations**: Narrow AI vs. general intelligence
- **Research approaches**: Different paths to AGI
- **Timeline predictions**: Expert forecasts for AGI development
- **Potential impacts**: Societal changes with AGI arrival

### Quantum Computing and AI:
- **Quantum machine learning**: Algorithms leveraging quantum effects
- **Potential speedups**: Exponential improvements for certain problems
- **Current limitations**: Technical challenges in quantum computing
- **Hybrid approaches**: Combining classical and quantum computing

### Neuromorphic Computing:
- **Brain-inspired hardware**: Chips that mimic neural structures
- **Energy efficiency**: Potential for dramatically lower power consumption
- **Event-based processing**: Unlike traditional clock-based computing
- **Applications**: Real-time processing for robotics and edge devices

### AI and Climate Change:
- **Climate modeling**: Improved predictions of climate impacts
- **Energy optimization**: Smart grids and consumption reduction
- **Carbon capture**: Designing better sequestration methods
- **Environmental monitoring**: Tracking deforestation, pollution, etc.

### Economic Implications:
- **Productivity gains**: Potential for economic growth
- **Job displacement**: Careers that may be automated
- **New industries**: Opportunities created by AI
- **Wealth distribution**: How AI benefits will be shared

### Governance Challenges:
- **International cooperation**: Need for global AI governance
- **Military applications**: Regulation of autonomous weapons
- **Existential risks**: Long-term concerns about superintelligent AI
- **Public engagement**: Involving society in AI development decisions

### Preparing for the Future:
- **Education reform**: Teaching AI literacy and relevant skills
- **Policy development**: Creating flexible regulatory frameworks
- **Ethical guidelines**: Establishing norms for responsible development
- **Public discourse**: Encouraging informed discussion about AI's future
''',
    },
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final course = _courses[courseId]!;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background accents
          Positioned(
            top: -50,
            right: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: course['color'].withOpacity(0.1),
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
                color: course['color'].withOpacity(0.1),
              ),
            ),
          ),
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    course['title'],
                    style: TextStyle(color: theme.colorScheme.onPrimary),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          course['color'].withOpacity(0.3),
                          course['color'].withOpacity(0.1),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        course['icon'],
                        size: 60,
                        color: theme.colorScheme.onPrimary.withOpacity(0.3),
                      ),
                    ),
                  ),
                ),
                pinned: true,
                backgroundColor: course['color'],
                leading: IconButton(
                  icon: Icon(Iconsax.arrow_left, color: theme.colorScheme.onPrimary),
                  onPressed: () => NavigationService.goBack(context),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Card(
                    color: theme.cardColor.withOpacity(0.9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: MarkdownBody(
                        data: course['content'],
                        styleSheet: MarkdownStyleSheet(
                          p: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 16,
                            height: 1.6,
                          ),
                          h2: TextStyle(
                            color: course['color'],
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          h3: TextStyle(
                            color: course['color'],
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          listBullet: TextStyle(
                            color: theme.colorScheme.onSurface.withOpacity(0.8),
                            fontSize: 16,
                          ),
                          em: TextStyle(
                            color: course['color'],
                            fontStyle: FontStyle.italic,
                          ),
                          strong: TextStyle(
                            color: course['color'],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                  child: ElevatedButton.icon(
                    icon: Icon(Iconsax.arrow_left, color: theme.colorScheme.onPrimary),
                    label: Text(
                      'Back to Courses',
                      style: TextStyle(color: theme.colorScheme.onPrimary),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: course['color'],
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => NavigationService.goBack(context),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}