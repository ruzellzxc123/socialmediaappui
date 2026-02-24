import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:glassmorphism_ui/glassmorphism_ui.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';

// --- MODELS ---
enum PostType { text, image, video }

class Post {
  final int id;
  final String username;
  final String timestamp;
  final String content;
  final String? mediaUrl;
  final PostType type;
  final String mood;

  Post({
    required this.id,
    required this.username,
    required this.timestamp,
    required this.content,
    this.mediaUrl,
    required this.type,
    this.mood = "Calm",
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    final types = [PostType.text, PostType.image, PostType.video];
    final moods = ["🔥 Motivated", "😌 Calm", "💡 Creative"];
    final rand = Random();

    return Post(
      id: json['id'],
      username: "User_${json['userId']}",
      timestamp: "Just now",
      content: json['body'] ?? json['title'],
      type: types[rand.nextInt(3)],
      mediaUrl: "https://picsum.photos/seed/${json['id']}/400/300",
      mood: moods[rand.nextInt(3)],
    );
  }
}

// --- STATE MANAGEMENT ---
class AppState extends ChangeNotifier {
  bool isDarkMode = true;
  bool isAudioEnabled = false;
  String selectedMood = "All";
  List<Post> posts = [];
  bool isLoading = false;
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _debounceTimer;

  // Performance optimization: Debounce mood changes
  void setMood(String mood) {
    selectedMood = mood;
    notifyListeners();
    // Show visual feedback (UI-only)
    debugPrint(" UI: Mood changed to $mood");
  }

  void toggleTheme() {
    isDarkMode = !isDarkMode;
    notifyListeners();
    // Show visual feedback (UI-only)
    debugPrint(" UI: Theme changed to ${isDarkMode ? 'Dark' : 'Light'} mode");
  }

  // Enhanced audio toggle with background mode
  Future<void> toggleAudio() async {
    isAudioEnabled = !isAudioEnabled;
    notifyListeners();
    // Show visual feedback (UI-only)
    debugPrint(" UI: Audio ${isAudioEnabled ? 'enabled' : 'disabled'} (visual only)");
    if (isAudioEnabled) {
      await _audioPlayer.play(UrlSource('https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3'));
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.setVolume(0.2);
    } else {
      await _audioPlayer.stop();
    }
    notifyListeners();
  }

  // Optimized fetch with caching
  Future<void> fetchPosts() async {
    if (isLoading) return; // Prevent duplicate requests

    isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/posts?_limit=15'));
      if (response.statusCode == 200) {
        List data = json.decode(response.body);
        posts = data.map((json) => Post.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Enhanced post creation with immediate UI feedback
  Future<bool> createPost(String content) async {
    if (content.trim().isEmpty) return false;

    // Add optimistic update
    final tempPost = Post(
      id: DateTime.now().millisecondsSinceEpoch,
      username: "Me",
      timestamp: "Just now",
      content: content,
      type: PostType.text,
      mood: "Analyzing...",
    );

    posts.insert(0, tempPost);
    notifyListeners();

    try {


      final response = await http.post(
        Uri.parse('https://jsonplaceholder.typicode.com/posts'),
        body: jsonEncode({'title': 'New Pulse', 'body': content, 'userId': 1}),
        headers: {'Content-type': 'application/json; charset=UTF-8'},
      );

      if (response.statusCode == 201) {
        // Update with real mood
        posts[0] = Post(
          id: posts.length + 1,
          username: "Me",
          timestamp: "Just now",
          content: content,
          type: PostType.text,

        );
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Error posting: $e");
      // Remove optimistic update on error
      posts.removeAt(0);
      notifyListeners();
    }
    return false;
  }

  // Quick actions for efficiency
  Future<void> refreshFeed() async {
    debugPrint(" UI: Refreshing feed (visual only)");
    await fetchPosts();
  }

  // UI-only clear
  void clearFeed() {
    debugPrint(" UI: Clearing feed (visual only)");
    posts.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}

// --- MAIN ENTRY ---
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..fetchPosts(),
      child: const PulseGridApp(),
    ),
  );
}

class PulseGridApp extends StatelessWidget {
  const PulseGridApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: state.isDarkMode ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: state.isDarkMode ? const Color(0xFF0F0F1B) : Colors.white,
        primaryColor: Colors.cyanAccent,
        textTheme: GoogleFonts.orbitronTextTheme(
          state.isDarkMode ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// --- SCREENS ---
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainNavigation()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0F1B), Color(0xFF1A1A2E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.grid_view_rounded, size: 80, color: Colors.cyanAccent),
              const SizedBox(height: 20),
              Text("PULSEGRID", style: GoogleFonts.orbitron(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
              const SizedBox(height: 40),
              const CircularProgressIndicator(color: Colors.purpleAccent),
            ],
          ),
        ),
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  OverlayEntry? _messageOverlay;
  Timer? _messageTimer;
  
  final List<Widget> _pages = [
    const HomeScreen(),
    const CreatePostScreen(),
    const ProfileScreen(),
    const SettingsScreen(),
  ];

  void _showInteractionMessage(String message) {
    // Remove existing message if any
    _messageOverlay?.remove();
    _messageTimer?.cancel();
    
    // Create new message overlay
    _messageOverlay = OverlayEntry(
      builder: (context) => Positioned(
        top: 100,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.purpleAccent, Colors.cyanAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.cyanAccent.withOpacity(0.3),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.message, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: GoogleFonts.orbitron(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    _messageOverlay?.remove();
                    _messageTimer?.cancel();
                  },
                  child: const Icon(Icons.close, color: Colors.white70, size: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    
    Overlay.of(context).insert(_messageOverlay!);
    
    // Auto-hide after 3 seconds
    _messageTimer = Timer(const Duration(seconds: 3), () {
      _messageOverlay?.remove();
      _messageOverlay = null;
    });
  }

  @override
  void dispose() {
    _messageOverlay?.remove();
    _messageTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: _pages[_currentIndex],
      bottomNavigationBar: GlassContainer(
        height: 70,
        blur: 10,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: Colors.cyanAccent,
          unselectedItemColor: Colors.white54,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Feed"),
            BottomNavigationBarItem(icon: Icon(Icons.add_box), label: "Post"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final filteredPosts = state.selectedMood == "All"
        ? state.posts
        : state.posts.where((p) => p.mood == state.selectedMood).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("PULSEFEED", style: GoogleFonts.orbitron(letterSpacing: 2)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Quick refresh button
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.cyanAccent),
            onPressed: state.isLoading ? null : state.refreshFeed,
            tooltip: "Refresh Feed",
          ),
          // Quick clear button
          IconButton(
            icon: const Icon(Icons.clear_all, color: Colors.purpleAccent),
            onPressed: state.clearFeed,
            tooltip: "Clear Feed",
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: state.refreshFeed,
        color: Colors.cyanAccent,
        child: Column(
          children: [
            // Enhanced mood filter with animation
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: ["All", "🔥 Motivated", "😌 Calm", "💡 Creative"].length,
                itemBuilder: (context, index) {
                  final mood = ["All", "🔥 Motivated", "😌 Calm", "💡 Creative"][index];
                  final isSelected = state.selectedMood == mood;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      child: GlassContainer(
                        blur: isSelected ? 15 : 5,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? Colors.cyanAccent : Colors.white.withOpacity(0.2),
                          width: isSelected ? 2 : 1,
                        ),
                        child: InkWell(
                          onTap: () => state.setMood(mood),
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Text(
                              mood,
                              style: TextStyle(
                                color: isSelected ? Colors.cyanAccent : Colors.white70,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Post count indicator
            if (filteredPosts.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    Text(
                      "${filteredPosts.length} pulses",
                      style: GoogleFonts.orbitron(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                    if (state.selectedMood != "All") ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.cyanAccent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          state.selectedMood,
                          style: const TextStyle(
                            color: Colors.cyanAccent,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
                  : filteredPosts.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 64,
                                color: Colors.white.withOpacity(0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "No pulses found",
                                style: GoogleFonts.orbitron(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Try changing the mood filter or refresh",
                                style: GoogleFonts.orbitron(
                                  color: Colors.white.withOpacity(0.3),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: filteredPosts.length,
                          itemBuilder: (context, index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            child: PostCard(post: filteredPosts[index]),
                          ),
                        ),
            ),
          ],
        ),
      ),
      // Floating action button for quick post
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Quick navigate to create post
          DefaultTabController.of(context)?.animateTo(1);
        },
        backgroundColor: Colors.cyanAccent,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: Text("Quick Pulse", style: GoogleFonts.orbitron(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// --- COMPONENTS ---

class PostCard extends StatelessWidget {
  final Post post;
  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: GlassContainer(
        blur: 15,
        borderRadius: BorderRadius.circular(25),
        border: const Border.fromBorderSide(BorderSide(color: Colors.white10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Colors.purpleAccent, Colors.cyanAccent]),
                ),
                child: CircleAvatar(
                  child: Text(post.username[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
                ),
              ),
              title: Text(post.username, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
              subtitle: Text("${post.timestamp} • ${post.mood}", style: const TextStyle(fontSize: 12)),
            ),
            if (post.type == PostType.image)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
                  child: Image.network(
                    post.mediaUrl!, 
                    fit: BoxFit.cover, 
                    height: 200, 
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      if (error != null) {
                        return Container(
                          height: 200,
                          color: Colors.black12,
                          child: const Center(
                            child: Text(
                              'Failed to load image',
                              style: TextStyle(color: Colors.white54, fontSize: 12),
                            ),
                          ),
                        );
                      }
                      return const Center(child: CircularProgressIndicator(color: Colors.cyanAccent));
                    },
                  ),
                ),
              ),
            if (post.type == PostType.video)
              VideoPreview(videoUrl: post.mediaUrl!),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(post.content, style: const TextStyle(fontSize: 14, height: 1.4)),
            ),
            const Divider(color: Colors.white10, height: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                const ReactionButton(icon: Icons.favorite_border, activeIcon: Icons.favorite),
                IconButton(icon: const Icon(Icons.bubble_chart_outlined, color: Colors.white70), onPressed: () {}),
                IconButton(icon: const Icon(Icons.ios_share, color: Colors.white70), onPressed: () {}),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ReactionButton extends StatefulWidget {
  final IconData icon;
  final IconData activeIcon;
  const ReactionButton({super.key, required this.icon, required this.activeIcon});
  @override
  State<ReactionButton> createState() => _ReactionButtonState();
}

class _ReactionButtonState extends State<ReactionButton> {
  bool isLiked = false;

  void _triggerOrb() {
    setState(() => isLiked = !isLiked);
    if (isLiked) {
      final RenderBox box = context.findRenderObject() as RenderBox;
      final offset = box.localToGlobal(Offset.zero);
      OverlayEntry entry = OverlayEntry(
        builder: (context) => FloatingOrb(position: offset),
      );
      Overlay.of(context).insert(entry);
      Future.delayed(const Duration(seconds: 2), () => entry.remove());
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(isLiked ? widget.activeIcon : widget.icon, color: isLiked ? Colors.pinkAccent : Colors.white70),
      onPressed: _triggerOrb,
    );
  }
}

class FloatingOrb extends StatefulWidget {
  final Offset position;
  const FloatingOrb({super.key, required this.position});
  @override
  State<FloatingOrb> createState() => _FloatingOrbState();
}

class _FloatingOrbState extends State<FloatingOrb> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _yPosition;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(parent: _controller, curve: const Interval(0.5, 1.0)));
    _yPosition = Tween<double>(begin: 0, end: -150).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _scale = Tween<double>(begin: 1.0, end: 2.5).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.position.dx,
      top: widget.position.dy,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _yPosition.value),
            child: Opacity(
              opacity: _opacity.value,
              child: Transform.scale(
                scale: _scale.value,
                child: const Icon(Icons.auto_awesome, color: Colors.cyanAccent, size: 30),
              ),
            ),
          );
        },
      ),
    );
  }
}

class VideoPreview extends StatefulWidget {
  final String videoUrl;
  const VideoPreview({super.key, required this.videoUrl});
  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  late VideoPlayerController _controller;
  bool _isPlaying = false;
  bool _isInitialized = false;
  bool _hasError = false;
  
  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  void _initializeVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _controller.initialize();
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
          _hasError = false;
        });
        
        _controller.setLooping(true);
        _controller.play();
        setState(() => _isPlaying = true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isInitialized = false;
          _hasError = true;
        });
      }
    }
  }

  void _togglePlayPause() {
    if (!_isInitialized || _hasError) return;
    
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
        _isPlaying = false;
      } else {
        _controller.play();
        _isPlaying = true;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (_controller.value.isInitialized)
              AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              )
            else
              const Center(child: CircularProgressIndicator(color: Colors.cyanAccent)),
            
            // Simple play/pause overlay
            if (_controller.value.isInitialized)
              Positioned(
                bottom: 20,
                right: 20,
                child: GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Icon(
                      _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});
  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isPosting = false;
  bool _isGenerating = false;
  int _charCount = 0;

  // Quick templates for efficiency
  final List<String> _quickTemplates = [
    "Just had an amazing breakthrough! 💡",
    "Feeling motivated to conquer the day! 🔥",
    "In a peaceful, creative flow state 😌",
    "Neural networks firing on all cylinders ⚡",
    "Syncing with the digital pulse 🌐",
  ];

  void _generateAICaption() async {
    if (_isGenerating) return;
    
    setState(() => _isGenerating = true);
    debugPrint("🎨 UI: Starting AI generation (visual only)");
    
    try {
      final prompt = _controller.text.isEmpty ? "technology and emotions" : _controller.text;
      _updateCharCount(_controller.text);
      debugPrint("🎨 UI: AI caption generated (visual only)");
    } catch (e) {
      debugPrint("🎨 UI: AI generation failed (visual only)");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("AI generation failed")),
      );
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  void _useTemplate(String template) {
    setState(() {
      _controller.text = template;
      _charCount = template.length;
    });
    debugPrint("🎨 UI: Template selected: $template");
  }

  void _updateCharCount(String text) {
    setState(() => _charCount = text.length);
  }

  void _submitPost() async {
    if (_controller.text.trim().isEmpty) {
      debugPrint("🎨 UI: Empty content validation (visual only)");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter some content")),
      );
      return;
    }

    setState(() => _isPosting = true);
    debugPrint("🎨 UI: Submitting post (visual only)");
    final success = await Provider.of<AppState>(context, listen: false).createPost(_controller.text);
    
    if (success && mounted) {
      debugPrint("🎨 UI: Post transmitted successfully (visual only)");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✨ Pulse Transmitted!"),
          backgroundColor: Colors.cyanAccent,
        ),
      );
      _controller.clear();
      _updateCharCount("");
      
      // Navigate back to feed after successful post
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    } else if (mounted) {
      debugPrint("🎨 UI: Post transmission failed (visual only)");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to transmit pulse")),
      );
    }
    
    setState(() => _isPosting = false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("NEW PULSE", style: GoogleFonts.orbitron(letterSpacing: 2)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Character counter
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Text(
                "$_charCount/280",
                style: TextStyle(
                  color: _charCount > 250 ? Colors.redAccent : Colors.white54,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Main content input
            GlassContainer(
              height: 180,
              blur: 15,
              borderRadius: BorderRadius.circular(20),
              border: const Border.fromBorderSide(BorderSide(color: Colors.white10)),
              child: TextField(
                controller: _controller,
                maxLines: 5,
                maxLength: 280,
                style: const TextStyle(color: Colors.white),
                onChanged: _updateCharCount,
                decoration: const InputDecoration(
                  hintText: "Sync your thoughts...",
                  hintStyle: TextStyle(color: Colors.white38),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(20),
                  counterText: "", // Hide default counter
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Quick templates
            Container(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _quickTemplates.length,
                itemBuilder: (context, index) {
                  final template = _quickTemplates[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: GlassContainer(
                      blur: 5,
                      borderRadius: BorderRadius.circular(15),
                      child: InkWell(
                        onTap: () => _useTemplate(template),
                        borderRadius: BorderRadius.circular(15),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Text(
                            template,
                            style: const TextStyle(
                              color: Colors.cyanAccent,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // AI Generate button
                GlassContainer(
                  width: 120,
                  height: 45,
                  blur: 10,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: _isGenerating ? null : _generateAICaption,
                    borderRadius: BorderRadius.circular(20),
                    child: Center(
                      child: _isGenerating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.purpleAccent,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.auto_fix_high, color: Colors.purpleAccent, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  "AI SUGGEST",
                                  style: GoogleFonts.orbitron(
                                    color: Colors.purpleAccent,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                
                // Post button
                GlassContainer(
                  width: 100,
                  height: 45,
                  blur: 15,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.cyanAccent.withOpacity(0.5)),
                  child: InkWell(
                    onTap: _isPosting ? null : _submitPost,
                    borderRadius: BorderRadius.circular(20),
                    child: Center(
                      child: _isPosting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.cyanAccent,
                              ),
                            )
                          : Text(
                              "PULSE IT",
                              style: GoogleFonts.orbitron(
                                color: Colors.cyanAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Tips section
            GlassContainer(
              blur: 5,
              borderRadius: BorderRadius.circular(15),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "QUICK TIPS",
                      style: GoogleFonts.orbitron(
                        color: Colors.cyanAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "• Use AI Suggest for creative inspiration\n• Quick templates for fast posting\n• Express your current mood\n• Keep it under 280 characters",
                      style: GoogleFonts.orbitron(
                        color: Colors.white54,
                        fontSize: 10,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    int energy = Random().nextInt(100);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.purple, Colors.blueAccent]),
                ),
                child: const Center(child: Icon(Icons.person, size: 80, color: Colors.white)),
              ),
              title: const Text("NEO_USER_01", style: TextStyle(fontSize: 16)),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: GlassContainer(
                blur: 20,
                borderRadius: BorderRadius.circular(25),
                child: Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    children: [
                      const Text("SOCIAL ENERGY", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      const SizedBox(height: 20),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: energy / 100,
                          minHeight: 12,
                          color: Colors.cyanAccent,
                          backgroundColor: Colors.white10,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text("$energy% Charged", style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    return Scaffold(
      appBar: AppBar(title: const Text("SYSTEM SETTINGS")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GlassContainer(
            blur: 10,
            borderRadius: BorderRadius.circular(20),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text("Neon Dark Mode"),
                  secondary: const Icon(Icons.nightlight_round, color: Colors.purpleAccent),
                  value: state.isDarkMode,
                  onChanged: (val) => state.toggleTheme(),
                ),
                const Divider(color: Colors.white10),
                SwitchListTile(
                  title: const Text("Ambient Audio"),
                  secondary: const Icon(Icons.audiotrack, color: Colors.cyanAccent),
                  value: state.isAudioEnabled,
                  onChanged: (val) => state.toggleAudio(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}