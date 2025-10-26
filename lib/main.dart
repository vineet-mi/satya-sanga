import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

class LanguageNotifier extends ChangeNotifier {
  Locale _currentLocale = const Locale('en');

  Locale get currentLocale => _currentLocale;

  void toggleLanguage() {
    _currentLocale = (_currentLocale.languageCode == 'en')
        ? const Locale('hi')
        : const Locale('en');
    notifyListeners();
  }
}

// Main Application
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => LanguageNotifier(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final languageNotifier = Provider.of<LanguageNotifier>(context);

    return MaterialApp(
      title: 'Bhakti App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      locale: languageNotifier.currentLocale,
      supportedLocales: const [
        Locale('en', ''), // English
        Locale('hi', ''), // Hindi
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const HomeScreen(),
    const VideoPage(),
    const AudioPage(),
    const ProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageNotifier = Provider.of<LanguageNotifier>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange.shade800,
        title: Row(
          children: [
            Image.asset(
              'assets/logo.png',
              height: 30,
            ),
            const SizedBox(width: 10),
            Text(
              languageNotifier.currentLocale.languageCode == 'en'
                  ? 'Bhakti App'
                  : 'भक्ति ऐप',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.translate),
            onPressed: () {
              languageNotifier.toggleLanguage();
            },
          ),
        ],
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label:
                languageNotifier.currentLocale.languageCode == 'en' ? 'Home' : 'होम',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_library),
            label: languageNotifier.currentLocale.languageCode == 'en'
                ? 'Videos'
                : 'वीडियो',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.music_note),
           label: languageNotifier.currentLocale.languageCode == 'en'
                ? 'Videos'
                : 'डियो',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.orange.shade800,
        unselectedItemColor: Colors.black54, // Make unselected items visible
        onTap: _onItemTapped,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String quote = 'Loading...';

  @override
  void initState() {
    super.initState();
    loadQuote();
  }

  Future<void> loadQuote() async {
    final String response =
        await rootBundle.loadString('assets/daily_quotes.json');
    final data = json.decode(response);

    final List<dynamic> quotes = data['quotes'];
    final randomQuote = quotes[Random().nextInt(quotes.length)];

    setState(() {
      quote = randomQuote['quote'];
    });
  }

  @override
  Widget build(BuildContext context) {
     final languageNotifier = Provider.of<LanguageNotifier>(context);
    return Column(
      children: [
        const SizedBox(height: 40),
        Center(
          child: Container(
            width: 400,
            constraints: const BoxConstraints(
              minHeight: 220,
            ),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      languageNotifier.currentLocale.languageCode == 'en'
                  ? 'Aaj Ka Shubh Vichar'
                  : "आज का शुभ विचार",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: Colors.black26,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      quote,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        const Divider(
          height: 2,
          thickness: 1,
          indent: 40,
          endIndent: 40,
          color: Colors.black26,
        ),
        const SizedBox(height: 20),
        SectionCard(title: 'Guruvandana', icon: Icons.book_online),
        SectionCard(title: 'Hanuman Chalisa', icon: Icons.military_tech),
        SectionCard(title: 'Bhajans', icon: Icons.music_note),
      ],
    );
  }
}

class SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;

  const SectionCard({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SectionDetailPage(title: title),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 3,
        child: ListTile(
          leading: Icon(
            icon,
            size: 40,
            color: Colors.orange.shade800,
          ),
          title: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          trailing: const Icon(Icons.arrow_forward_ios),
        ),
      ),
    );
  }
}

Future<Map<String, dynamic>?> loadSectionContent(String title) async {
  final String response = await rootBundle.loadString('assets/sections.json');
  final List<dynamic> data = json.decode(response);

  // Find the section by title
  return data.firstWhere(
    (section) => section['title'] == title,
    orElse: () => null,
  );
}

class SectionDetailPage extends StatefulWidget {
  final String title;

  const SectionDetailPage({super.key, required this.title});

  @override
  State<SectionDetailPage> createState() => _SectionDetailPageState();
}

class _SectionDetailPageState extends State<SectionDetailPage> {
  dynamic section;
  String content = 'Loading...';

  @override
  void initState() {
    super.initState();
    loadContent();
  }

  Future<void> loadContent() async {
    final result = await loadSectionContent(widget.title);
    if (result != null) {
      setState(() {
        section = result;
        content = result['content'] ?? 'No content available';
      });
    } else {
      setState(() {
        content = 'Section not found';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.orange.shade800,
      ),
      body: section == null
          ? Center(child: Text(content))
          : (section.containsKey('subsections')
              ? ListView.builder(
                  itemCount: section['subsections'].length,
                  itemBuilder: (context, index) {
                    var subsection = section['subsections'][index];
                    return ListTile(
                      title: Text(subsection['title']),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SectionDetailPage(
                              title: subsection['title'],
                            ),
                          ),
                        );
                      },
                    );
                  },
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Column(
                      children: [
                        Text(
                          content,
                          style: const TextStyle(fontSize: 18, height: 1.8),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )),
    );
  }
}

class VideoPage extends StatelessWidget {
  const VideoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Videos Page',
        style: TextStyle(fontSize: 24),
      ),
    );
  }
}

class AudioPage extends StatelessWidget {
  const AudioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Audio Page',
        style: TextStyle(fontSize: 24),
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Profile Page',
        style: TextStyle(fontSize: 24),
      ),
    );
  }
}
