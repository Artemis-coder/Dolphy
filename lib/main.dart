import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';
import 'package:country_picker/country_picker.dart';
import 'presentation/providers/journey_provider.dart';
import 'presentation/widgets/vertical_stepper.dart';
import 'domain/entities/flight_info.dart';
import 'domain/entities/airport_step.dart';
import 'domain/services/ai_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(
    const ProviderScope(
      child: AirportFlowApp(),
    ),
  );
}

class AirportFlowApp extends StatelessWidget {
  const AirportFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dolphy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A237E),
        ),
        scaffoldBackgroundColor: const Color(0xFF1A237E),
        textTheme: GoogleFonts.outfitTextTheme(),
        useMaterial3: true,
      ),
      home: const OnboardingScreen(),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: "Planifiez votre vol",
      description: "Indiquez votre numéro de vol et vos pays pour commencer votre aventure.",
      icon: Icons.flight_takeoff_rounded,
    ),
    OnboardingData(
      title: "Suivez le guide",
      description: "Obtenez un parcours étape par étape personnalisé pour votre aéroport.",
      icon: Icons.map_rounded,
    ),
    OnboardingData(
      title: "Assistant IA 24/7",
      description: "Posez toutes vos questions à Dolphy, votre compagnon de voyage intelligent.",
      icon: Icons.auto_awesome_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A237E),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (int page) => setState(() => _currentPage = page),
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.all(40.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_pages[index].icon, size: 100, color: Colors.white),
                    const SizedBox(height: 40),
                    Text(
                      _pages[index].title,
                      style: GoogleFonts.outfit(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _pages[index].description,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
          Positioned(
            bottom: 50,
            left: 20,
            right: 20,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _pages.length,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_currentPage < _pages.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeIn,
                        );
                      } else {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const MainNavigationShell()),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1A237E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      _currentPage == _pages.length - 1 ? "Commencer" : "Suivant",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingData {
  final String title;
  final String description;
  final IconData icon;

  OnboardingData({required this.title, required this.description, required this.icon});
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const JourneyScreen(),
    const MyFlightsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await Permission.location.request();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          backgroundColor: Colors.transparent,
          indicatorColor: const Color(0xFF1A237E).withOpacity(0.1),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined, color: Colors.grey),
              selectedIcon: const Icon(Icons.home_rounded, color: Color(0xFF1A237E)),
              label: 'Accueil',
            ),
            NavigationDestination(
              icon: const Icon(Icons.airplane_ticket_outlined, color: Colors.grey),
              selectedIcon: const Icon(Icons.airplane_ticket_rounded, color: Color(0xFF1A237E)),
              label: 'Mes vols',
            ),
          ],
        ),
      ),
    );
  }
}

class JourneyScreen extends ConsumerStatefulWidget {
  const JourneyScreen({super.key});

  @override
  ConsumerState<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends ConsumerState<JourneyScreen> {
  final TextEditingController _flightController = TextEditingController(text: "AF006");
  final TextEditingController _aiQueryController = TextEditingController();
  Country? _departureCountry;
  Country? _arrivalCountry;
  final List<AiMessage> _aiMessages = [];
  bool _isAiTyping = false;

  final List<Map<String, String>> _locations = [
    {'code': 'ABJ', 'name': '🇨🇮 Abidjan (Côte d\'Ivoire)'},
    {'code': 'CDG', 'name': '🇫🇷 Paris (France)'},
    {'code': 'LBV', 'name': '🇬🇦 Libreville (Gabon)'},
    {'code': 'DKR', 'name': '🇸🇳 Dakar (Sénégal)'},
    {'code': 'DLA', 'name': '🇨🇲 Douala (Cameroun)'},
    {'code': 'DXB', 'name': '🇦🇪 Dubaï (Émirats)'},
    {'code': 'LHR', 'name': '🇬🇧 Londres (Royaume-Uni)'},
  ];

  @override
  void initState() {
    super.initState();
    _aiMessages.add(AiMessage(
      text: "Bonjour ! Je suis votre assistant intelligent. Comment puis-je vous aider aujourd'hui ?",
      isUser: false,
      timestamp: DateTime.now(),
    ));
  }

  void _handleAiQuery(String query, JourneyState state) async {
    if (query.isEmpty) return;
    
    setState(() {
      _aiMessages.add(AiMessage(text: query, isUser: true, timestamp: DateTime.now()));
      _isAiTyping = true;
    });
    _aiQueryController.clear();

    final response = await AiService.getResponse(
      query, 
      destination: state.flight?.arrivalCity,
      flightNumber: state.flight?.flightNumber,
    );

    setState(() {
      _aiMessages.add(AiMessage(text: response, isUser: false, timestamp: DateTime.now()));
      _isAiTyping = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final journeyState = ref.watch(journeyProvider);
    final journeyNotifier = ref.read(journeyProvider.notifier);

    if (journeyState.isFinished) {
      return SuccessScreen(flight: journeyState.flight!, onReset: () => journeyNotifier.resetJourney());
    }

    final bool isInputMode = journeyState.flight == null;

    return Scaffold(
      backgroundColor: isInputMode ? const Color(0xFF1A237E) : const Color(0xFFF8F9FE),
      body: journeyState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : isInputMode
              ? _buildFlightInput(journeyNotifier)
              : SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      _buildFlightHeader(journeyState, journeyNotifier),
                      Expanded(
                        child: VerticalStepperWidget(
                          steps: journeyState.steps,
                          onStepCompleted: (id) => journeyNotifier.completeStep(id),
                        ),
                      ),
                    ],
                  ),
                ),
      floatingActionButton: journeyState.flight != null 
          ? FloatingActionButton.extended(
              onPressed: () => _showAiAssistant(context, journeyState),
              backgroundColor: const Color(0xFF1A237E),
              icon: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
              label: Text("Conseil IA", style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700)),
            )
          : null,
    );
  }

  void _showAiAssistant(BuildContext context, JourneyState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, controller) => Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1A237E), Color(0xFF0D1137)],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: Colors.blueAccent, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        "IA Guide Voyage",
                        style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      if (_isAiTyping)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blueAccent),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.builder(
                    controller: controller,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: _aiMessages.length,
                    itemBuilder: (context, index) {
                      final msg = _aiMessages[index];
                      return _buildAiChatMessage(msg);
                    },
                  ),
                ),
                // Questions suggérées
                if (_aiMessages.length <= 1)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          "Suggestions :",
                          style: GoogleFonts.outfit(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        _buildSuggestionTile("Où se trouve le salon VIP ?", state, setModalState),
                        _buildSuggestionTile("Y a-t-il du WiFi gratuit ici ?", state, setModalState),
                        _buildSuggestionTile("Quel est le poids autorisé pour mes bagages ?", state, setModalState),
                        _buildSuggestionTile("Que puis-je manger de typique à l'aéroport ?", state, setModalState),
                      ],
                    ),
                  ),
                Container(
                  padding: EdgeInsets.only(
                    left: 20, 
                    right: 20, 
                    bottom: MediaQuery.of(context).viewInsets.bottom + 20, 
                    top: 10
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    border: const Border(top: BorderSide(color: Colors.white10)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _aiQueryController,
                          style: GoogleFonts.outfit(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Posez votre question...",
                            hintStyle: const TextStyle(color: Colors.white30),
                            border: InputBorder.none,
                          ),
                          onSubmitted: (val) {
                            _handleAiQuery(val, state);
                            setModalState(() {});
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send_rounded, color: Colors.blueAccent),
                        onPressed: () {
                          _handleAiQuery(_aiQueryController.text, state);
                          setModalState(() {});
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionTile(String text, JourneyState state, StateSetter setModalState) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: InkWell(
        onTap: () {
          _handleAiQuery(text, state);
          setModalState(() {});
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              const Icon(Icons.help_outline_rounded, color: Colors.blueAccent, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: GoogleFonts.outfit(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: Colors.white.withOpacity(0.3), size: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAiChatMessage(AiMessage msg) {
    final isUser = msg.isUser;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) 
            const Padding(
              padding: EdgeInsets.only(right: 8.0),
              child: Icon(Icons.auto_awesome_rounded, color: Colors.blueAccent, size: 16),
            ),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isUser ? const Color(0xFF3F51B5) : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isUser ? 20 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 20),
                ),
              ),
              child: Text(
                msg.text,
                style: GoogleFonts.outfit(
                  color: Colors.white, 
                  fontSize: 14, 
                  height: 1.4,
                  fontWeight: isUser ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlightInput(JourneyController notifier) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF1A237E),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/logo.png', height: 40),
              const SizedBox(height: 10),
              Text(
                "Dolphy",
                style: GoogleFonts.outfit(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Sélectionnez vos pays et votre vol pour générer votre parcours.",
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.8),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 40),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildCountrySelector(
                      label: "Pays de départ",
                      selectedCountry: _departureCountry,
                      onSelect: (country) => setState(() => _departureCountry = country),
                    ),
                    const SizedBox(height: 20),
                    _buildCountrySelector(
                      label: "Pays d'arrivée",
                      selectedCountry: _arrivalCountry,
                      onSelect: (country) => setState(() => _arrivalCountry = country),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _flightController,
                      style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        labelText: "Numéro de vol",
                        hintText: "Ex: AF006",
                        labelStyle: const TextStyle(color: Colors.grey),
                        floatingLabelStyle: const TextStyle(color: Color(0xFF1A237E)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.grey[200]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.grey[200]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Color(0xFF1A237E), width: 2),
                        ),
                        prefixIcon: const Icon(Icons.airplane_ticket_outlined, color: Color(0xFF1A237E)),
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () {
                        if (_departureCountry == null || _arrivalCountry == null || _flightController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Veuillez remplir tous les champs")),
                          );
                          return;
                        }

                        // Validation simple (Simulation)
                        final flightNum = _flightController.text.toUpperCase();
                        bool isMismatch = false;
                        
                        if (flightNum.startsWith('AF') && _departureCountry!.countryCode != 'FR' && _departureCountry!.countryCode != 'CI') {
                          isMismatch = true;
                        } else if (flightNum.startsWith('HF') && _departureCountry!.countryCode != 'CI') {
                          isMismatch = true;
                        }

                        if (isMismatch) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.orange[800],
                              content: const Text("Attention : Ce numéro de vol ne semble pas correspondre à la destination sélectionnée."),
                              action: SnackBarAction(label: "Continuer", textColor: Colors.white, onPressed: () {
                                _startJourney(notifier);
                              }),
                            ),
                          );
                        } else {
                          _startJourney(notifier);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 64),
                        backgroundColor: const Color(0xFF1A237E),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        "Générer mon parcours",
                        style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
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

  void _startJourney(JourneyController notifier) {
    notifier.initJourney(
      _flightController.text,
      departureCode: _departureCountry!.countryCode,
      arrivalCode: _arrivalCountry!.countryCode,
      departureName: _departureCountry!.name,
      arrivalName: _arrivalCountry!.name,
    );
  }

  Widget _buildCountrySelector({
    required String label,
    required Country? selectedCountry,
    required Function(Country) onSelect,
  }) {
    return InkWell(
      onTap: () {
        showCountryPicker(
          context: context,
          showPhoneCode: false,
          onSelect: onSelect,
          countryListTheme: CountryListThemeData(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            inputDecoration: InputDecoration(
              hintText: 'Rechercher un pays...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.grey[200]!),
              ),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(Icons.public, color: const Color(0xFF1A237E).withOpacity(0.5)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    selectedCountry == null
                        ? "Sélectionner un pays"
                        : "${selectedCountry.flagEmoji} ${selectedCountry.name}",
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: selectedCountry == null ? Colors.grey : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildFlightHeader(JourneyState state, JourneyController notifier) {
    final flight = state.flight!;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                    onPressed: () => notifier.resetJourney(),
                  ),
                  Text(
                    "DÉTAILS DU VOL",
                    style: GoogleFonts.outfit(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
                    onPressed: () => notifier.initJourney(flight.flightNumber),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          flight.departureAirport,
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          flight.departureCity,
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      const Icon(Icons.flight_takeoff_rounded, color: Colors.white54, size: 24),
                      Container(
                        width: 80,
                        height: 1,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        color: Colors.white24,
                      ),
                      Text(
                        flight.flightNumber,
                        style: GoogleFonts.outfit(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          flight.arrivalAirport,
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          flight.arrivalCity,
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildHeaderInfoItem("PORTE", flight.departureGate ?? "--", Icons.door_front_door_outlined),
                    _buildHeaderInfoItem("TERMINAL", flight.terminal ?? "--", Icons.terminal_outlined),
                    _buildHeaderInfoItem(
                      "STATUT", 
                      flight.status == FlightStatus.delayed ? "RETARDÉ" : "À L'HEURE",
                      Icons.info_outline_rounded,
                      color: flight.status == FlightStatus.delayed ? Colors.orangeAccent : Colors.greenAccent,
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

  Widget _buildHeaderInfoItem(String label, String value, IconData icon, {Color color = Colors.white}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: Colors.white54),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.outfit(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.outfit(color: color, fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class SuccessScreen extends StatelessWidget {
  final FlightInfo flight;
  final VoidCallback onReset;

  const SuccessScreen({super.key, required this.flight, required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A237E),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            const Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 80),
            const SizedBox(height: 24),
            Text(
              "Bon vol !",
              style: GoogleFonts.outfit(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Toutes les étapes sont complétées.",
              style: GoogleFonts.outfit(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 48),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildCityCircle(flight.departureCity, flight.departureAirport),
                        Expanded(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                height: 2,
                                margin: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Colors.greenAccent.withOpacity(0.1), Colors.greenAccent],
                                  ),
                                ),
                              ),
                              const Icon(Icons.flight_rounded, color: Colors.greenAccent, size: 32),
                            ],
                          ),
                        ),
                        _buildCityCircle(flight.arrivalCity, flight.arrivalAirport),
                      ],
                    ),
                    const SizedBox(height: 40),
                    const Divider(color: Colors.white10),
                    const SizedBox(height: 24),
                    Expanded(
                      child: ListView(
                        children: [
                          _buildTipTile(
                            "Votre position", 
                            "Le GPS suit votre itinéraire en temps réel.",
                            Icons.location_on_outlined,
                          ),
                          _buildTipTile(
                            "Conseil d'assise", 
                            "Gardez le dos bien droit et utilisez le coussin lombaire si disponible.",
                            Icons.event_seat_outlined,
                          ),
                          _buildTipTile(
                            "Hydratation", 
                            "Buvez de l'eau régulièrement pendant le vol.",
                            Icons.local_drink_outlined,
                          ),
                          _buildTipTile(
                            "Détente", 
                            "Pensez à faire quelques étirements légers toutes les 2 heures.",
                            Icons.accessibility_new_rounded,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: ElevatedButton(
                onPressed: onReset,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 60),
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1A237E),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  "Terminer",
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCityCircle(String city, String code) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24),
          ),
          child: Center(
            child: Text(
              code,
              style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(city, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildTipTile(String title, String desc, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.greenAccent, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: GoogleFonts.outfit(color: Colors.white54, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MyFlightsScreen extends ConsumerWidget {
  const MyFlightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text('Mes Vols', style: GoogleFonts.outfit(fontWeight: FontWeight.w800)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: historyAsync.when(
        data: (history) => history.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: history.length,
                itemBuilder: (context, index) {
                  final item = history[index];
                  final flight = FlightInfo.fromJson(item['flight']);
                  return _buildFlightCard(context, ref, flight, item);
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => const Center(child: Text("Erreur lors du chargement de l'historique")),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10)),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A237E).withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.history_rounded, size: 48, color: const Color(0xFF1A237E).withOpacity(0.5)),
                ),
                const SizedBox(height: 24),
                Text(
                  "Aucun vol enregistré",
                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Text(
                  "Commencez par ajouter votre premier vol sur l'écran d'accueil pour le voir apparaître ici.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(color: Colors.grey[600], height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlightCard(BuildContext context, WidgetRef ref, FlightInfo flight, Map<String, dynamic> item) {
    final steps = (item['steps'] as List).map((s) => AirportStep.fromJson(s)).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showFlightDetails(context, ref, flight, steps),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      flight.flightNumber,
                      style: GoogleFonts.outfit(fontWeight: FontWeight.w800, color: const Color(0xFF1A237E)),
                    ),
                    Text(
                      DateFormat('dd/MM/yyyy').format(flight.scheduledDeparture),
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(flight.departureAirport, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800)),
                        Text(flight.departureCity, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      ],
                    ),
                    const Icon(Icons.flight_takeoff_rounded, color: Colors.grey),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(flight.arrivalAirport, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800)),
                        Text(flight.arrivalCity, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showFlightDetails(BuildContext context, WidgetRef ref, FlightInfo flight, List<AirportStep> steps) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF8F9FE),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: EdgeInsets.zero,
                  children: [
                    _buildPopupHeader(flight),
                    VerticalStepperWidget(
                      steps: steps,
                      onStepCompleted: (id) {},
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

  Widget _buildPopupHeader(FlightInfo flight) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(flight.departureAirport, style: GoogleFonts.outfit(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                  Text(flight.departureCity, style: const TextStyle(color: Colors.white70)),
                ],
              ),
              const Icon(Icons.airplane_ticket_rounded, color: Colors.white54, size: 32),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(flight.arrivalAirport, style: GoogleFonts.outfit(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                  Text(flight.arrivalCity, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPopupInfoItem("VOL", flight.flightNumber),
              _buildPopupInfoItem("PORTE", flight.departureGate ?? "--"),
              _buildPopupInfoItem("TERMINAL", flight.terminal ?? "--"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPopupInfoItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
