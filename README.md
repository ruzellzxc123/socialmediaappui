# 🌌 PulseGrid - Neural Social Network

A futuristic social media platform with Steam-inspired design and AI-powered features.

## ✨ Features

### 🎨 Unique UI Design
- **Glassmorphism UI** - Frosted glass effects throughout
- **Neon Gradients** - Purple to cyan color scheme
- **Floating Cards** - Asymmetric layouts with depth
- **Custom Animations** - Smooth transitions and micro-interactions

### 📱 Core Functionality
- **Text Posts** - Create and share thoughts
- **Image Posts** - Visual content with rounded containers
- **Video Posts** - Auto-play with custom controls
- **Mood Filtering** - Filter by emotional states
- **AI Caption Generator** - Powered by Gemini 2.0 Flash

### 🚀 Special Features
- **Floating Reaction Orbs** - Animated like effects
- **Social Energy Meter** - Profile engagement metrics
- **Ambient Audio Mode** - Background neural sounds
- **Theme Switcher** - Neon dark/soft light modes

## 🏗️ Architecture

```
lib/
├── models/           # Data models
├── services/         # API and business logic
├── providers/         # State management
├── screens/           # UI screens
├── widgets/           # Reusable components
└── main.dart          # App entry point
```

## 🎯 Technical Stack

- **Flutter** - Modern cross-platform framework
- **Provider** - State management
- **Glassmorphism UI** - Custom glass effects
- **Video Player** - Media playback
- **Google Fonts** - Orbitron typography
- **Gemini 2.0 Flash** - AI capabilities
- **HTTP** - REST API integration

## 🚀 Getting Started

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Configure Gemini API
Edit `lib/services/gemini_service.dart`:
```dart
static const String apiKey = 'YOUR_GEMINI_API_KEY_HERE';
```

### 3. Add Audio Assets (Optional)
Place audio files in `assets/audio/`:
- `ambient.mp3` - Background sound
- `click.mp3` - UI sounds
- `like.mp3` - Reaction sounds

### 4. Run the App
```bash
flutter run
```

## 🎮 Navigation Flow

1. **Splash Screen** - Animated logo and branding
2. **Login Screen** - User authentication (UI only)
3. **Home Feed** - Main content feed with mood filters
4. **Create Post** - AI-powered content creation
5. **Profile** - Social energy and stats
6. **Settings** - Theme and audio preferences

## 🌟 Unique Features

### Mood-Based Feed
- **🔥 Motivated** - High-energy content
- **😌 Calm** - Relaxed posts
- **💡 Creative** - Innovative ideas

### AI Integration
- **Smart Captions** - Context-aware suggestions
- **Mood Analysis** - Automatic emotion detection
- **Intelligent Replies** - AI-generated responses

### Visual Effects
- **Floating Orbs** - Animated like reactions
- **Glass Morphism** - Modern frosted glass UI
- **Neon Gradients** - Futuristic color schemes
- **Smooth Transitions** - Page and element animations

## 🔧 Customization

### Colors
- **Primary**: Cyan Accent (`#00FFFF`)
- **Secondary**: Purple Accent (`#FF00FF`)
- **Background**: Dark Space (`#0F0F1B`)

### Typography
- **Primary**: Orbitron (futuristic)
- **Secondary**: System fonts
- **Styles**: Bold headers, light body text

## 📱 Platform Support

- **Android** - Material Design adaptation
- **iOS** - Cupertino-style transitions
- **Web** - Chrome optimization
- **Desktop** - Responsive layouts (future)

## 🤖 AI Features

### Gemini 2.0 Flash Integration
- **Caption Generation**: Creative text suggestions
- **Mood Detection**: Emotional analysis
- **Smart Replies**: Contextual responses

### Fallback Logic
- Graceful degradation when API unavailable
- Local caption suggestions
- Offline functionality

## 🎨 Design System

### Components
- **GlassContainer** - Frosted glass effect
- **FloatingOrb** - Animated reactions
- **NeonButton** - Glowing controls
- **MoodChip** - Emotional filters

### Animations
- **Slide Transitions** - Page navigation
- **Fade Effects** - Content loading
- **Scale Animations** - Button interactions
- **Rotation Effects** - Loading states

## 🔮 Future Enhancements

- [ ] Real-time messaging
- [ ] Video calls integration
- [ ] Advanced AI features
- [ ] Multi-language support
- [ ] Accessibility improvements

## 📄 License

This project is open source and available under the MIT License.

---

**PulseGrid** - Where neural networks meet social creativity 🚀
