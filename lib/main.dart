import 'package:cached_network_image/cached_network_image.dart';
import 'package:english_words/english_words.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent, // 🔴 color
      statusBarIconBrightness: Brightness.light, // Android icons
      statusBarBrightness: Brightness.dark, // iOS icons
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MyAppState(),
      child: MaterialApp(
        title: 'Namer App',
        // 1. Removes the debug banner
        debugShowCheckedModeBanner: false, // Add this line
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        ),
        home: MyHomePage(),
      ),
    );
  }
}

// class MyAppState extends ChangeNotifier {
//   var current = WordPair.random();

//   void getNext() {
//     current = WordPair.random();
//     notifyListeners();
//   }
// }

class MyAppState extends ChangeNotifier {
  var current = WordPair.random();
  String imageUrl = _randomImage();

  static String _randomImage() {
    return "https://picsum.photos/300/300?random=${DateTime.now().millisecondsSinceEpoch}";
  }

  void getNext() {
    current = WordPair.random();
    imageUrl = _randomImage();
    notifyListeners();
  }
}


class MyHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var appState = context.watch<MyAppState>();

    final screenWidth = MediaQuery.of(context).size.width;
    var dim = screenWidth;
    // final imageSize = screenWidth > 600 ? 180.0 : 120.0;
        final imageSize = screenWidth > 600 ? dim-100 : dim-100;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 🔥 Animated Image
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 450),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: ClipRRect(
                        key: ValueKey(appState.imageUrl),
                        borderRadius: BorderRadius.circular(16),
                        child: CachedNetworkImage(
                          imageUrl: appState.imageUrl,
                          width: imageSize,
                          height: imageSize,
                          fit: BoxFit.cover,

                          // 🔄 Loading indicator
                          placeholder: (context, url) => SizedBox(
                            width: imageSize,
                            height: imageSize,
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),

                          // ❌ Error + Retry
                          errorWidget: (context, url, error) => SizedBox(
                            width: imageSize,
                            height: imageSize,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.broken_image, size: 40),
                                const SizedBox(height: 8),
                                const Text('Failed to load'),
                                TextButton(
                                  onPressed: appState.getNext,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Left aligned label
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'A random idea:',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Centered word
                    Text(
                      appState.current.asLowerCase,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),

                    const SizedBox(height: 28),

                    // Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: appState.getNext,
                        child: const Text('Next'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}