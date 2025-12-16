import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import '../../../models/user_model.dart';
import '../../../services/explore_service.dart';
import '../../../theme/colors.dart';
import 'profile/profile_screen.dart';
import 'chat/chat_room_screen.dart';

class ExploreScreen extends StatefulWidget {
  final UserModel currentUser; // Received from HomeScreen
  const ExploreScreen({super.key, required this.currentUser});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final CardSwiperController _controller = CardSwiperController();
  final ExploreService _service = ExploreService();

  List<UserModel> _users = [];
  bool _isLoading = true;

  // --- Filter State ---
  RangeValues _ageRange = const RangeValues(18, 40);

  String _selectedReligion = 'All';
  final List<String> _religions = [
    'All',
    'Islam',
    'Christianity',
    'Hinduism',
    'Other',
  ];

  String _selectedSect = 'All';
  final List<String> _sects = ['All', 'Sunni', 'Shia', 'Salafi', 'Just Muslim'];

  // NEW: Marital Status Filter
  String _selectedMaritalStatus = 'All';
  final List<String> _maritalStatuses = [
    'All',
    'Single',
    'Divorced',
    'Widowed',
  ];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);

    // 1. Prepare Sect Filter
    String? sectToPass =
        (_selectedReligion == 'Islam' || _selectedReligion == 'All')
        ? (_selectedSect == 'All' ? null : _selectedSect)
        : null;

    // 2. Prepare Marital Status Filter (NEW)
    String? maritalToPass = (_selectedMaritalStatus == 'All')
        ? null
        : _selectedMaritalStatus;

    // 3. Call Service with ALL filters
    final users = await _service.getDiscoveryFeed(
      currentUser: widget.currentUser,
      minAge: _ageRange.start.round(),
      maxAge: _ageRange.end.round(),
      preferredSect: sectToPass,
      preferredMaritalStatus: maritalToPass, // <--- Passing to DB
    );

    // 4. Local Religion Filter (Still needed as DB query doesn't filter 'Religion' field specifically)
    final filteredUsers = users.where((user) {
      if (_selectedReligion == 'All') return true;
      return user.religion == _selectedReligion;
    }).toList();

    if (mounted) {
      setState(() {
        _users = filteredUsers;
        _isLoading = false;
      });
    }
  }

  void _onSwipe(int index, CardSwiperDirection direction) async {
    final targetUser = _users[index];
    final type = direction == CardSwiperDirection.right ? 'like' : 'pass';

    String? matchId = await _service.handleSwipe(
      currentUser: widget.currentUser,
      targetUser: targetUser,
      type: type,
    );

    if (matchId != null && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => MatchOverlay(
          me: widget.currentUser,
          them: targetUser,
          matchId: matchId,
        ),
      );
    }
  }

  // --- Filter Bottom Sheet ---
  void _openFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              25,
              25,
              25,
              MediaQuery.of(context).viewInsets.bottom + 40,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Filter Matches",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.kPrimaryPink,
                  ),
                ),
                const SizedBox(height: 30),

                // 1. Age Range
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Age Range",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "${_ageRange.start.round()} - ${_ageRange.end.round()}",
                      style: const TextStyle(
                        fontSize: 18,
                        color: AppColors.kPrimaryPink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                RangeSlider(
                  values: _ageRange,
                  min: 18,
                  max: 60,
                  activeColor: AppColors.kPrimaryPink,
                  inactiveColor: AppColors.kLightPlaceholder,
                  onChanged: (values) =>
                      setModalState(() => _ageRange = values),
                ),
                const SizedBox(height: 20),

                // 2. Religion Filter
                const Text(
                  "Religion",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _religions.map((religion) {
                    bool isSelected = _selectedReligion == religion;
                    return ChoiceChip(
                      label: Text(religion),
                      selected: isSelected,
                      selectedColor: AppColors.kPrimaryPink,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                      ),
                      backgroundColor: Colors.grey[200],
                      onSelected: (bool selected) {
                        if (selected) {
                          setModalState(() {
                            _selectedReligion = religion;
                            if (religion != 'Islam' && religion != 'All') {
                              _selectedSect = 'All';
                            }
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // 3. Sect Filter (Conditional)
                if (_selectedReligion == 'Islam' ||
                    _selectedReligion == 'All') ...[
                  const Text(
                    "Sect",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _sects.map((sect) {
                      bool isSelected = _selectedSect == sect;
                      return ChoiceChip(
                        label: Text(sect),
                        selected: isSelected,
                        selectedColor: AppColors.kPrimaryPink,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                        backgroundColor: Colors.grey[200],
                        onSelected: (bool selected) {
                          if (selected) {
                            setModalState(() => _selectedSect = sect);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                ],

                // 4. Marital Status Filter (NEW)
                const Text(
                  "Marital Status",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _maritalStatuses.map((status) {
                    bool isSelected = _selectedMaritalStatus == status;
                    return ChoiceChip(
                      label: Text(status),
                      selected: isSelected,
                      selectedColor: AppColors.kPrimaryPink,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                      ),
                      backgroundColor: Colors.grey[200],
                      onSelected: (bool selected) {
                        if (selected) {
                          setModalState(() => _selectedMaritalStatus = status);
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 40),

                // Apply Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.kPrimaryPink,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      _loadUsers();
                    },
                    child: const Text(
                      "Apply Filters",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.kSplashBackground,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.kPrimaryPink),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF0F3), Color(0xFFFFD1DC)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: _buildGlassAppBar(),
        body: Column(
          children: [
            Expanded(
              child: _users.isEmpty
                  ? _buildEmptyState()
                  : CardSwiper(
                      controller: _controller,
                      cardsCount: _users.length,
                      numberOfCardsDisplayed: _users.length > 1 ? 2 : 1,
                      backCardOffset: const Offset(0, 40),
                      padding: const EdgeInsets.all(20),
                      allowedSwipeDirection: const AllowedSwipeDirection.only(
                        right: true,
                        left: true,
                      ),
                      onSwipe: (prev, curr, dir) {
                        _onSwipe(prev, dir);
                        return true;
                      },
                      cardBuilder: (context, index, horiz, vert) =>
                          ProfileCard(user: _users[index]),
                    ),
            ),
            const SizedBox(height: 10),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildGlassAppBar() {
    return AppBar(
      backgroundColor: Colors.white.withOpacity(0.2),
      elevation: 0,
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(color: Colors.transparent),
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.kPrimaryPink.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: AppColors.kPrimaryPink,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [AppColors.kPrimaryPink, Color(0xFFFF8A9B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds),
            child: const Text(
              "Hamsafar",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 26,
                letterSpacing: -0.5,
                fontFamily: 'Roboto',
              ),
            ),
          ),
        ],
      ),
      centerTitle: false,
      titleSpacing: 25,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 20.0, left: 5),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey[200],
              backgroundImage: widget.currentUser.profilePicUrl != null
                  ? NetworkImage(widget.currentUser.profilePicUrl!)
                  : null,
              child: widget.currentUser.profilePicUrl == null
                  ? const Icon(Icons.person, color: Colors.grey, size: 20)
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
      child: SizedBox(
        height: 70,
        width: double.infinity,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              bottom: 5,
              child: _buildActionButton(
                Icons.tune,
                Colors.grey[700]!,
                _openFilters,
                size: 40,
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildActionButton(
                    Icons.close,
                    Colors.grey,
                    () => _controller.swipe(CardSwiperDirection.left),
                  ),
                  const SizedBox(width: 25),
                  _buildActionButton(
                    Icons.favorite,
                    AppColors.kPrimaryPink,
                    () => _controller.swipe(CardSwiperDirection.right),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    IconData icon,
    Color color,
    VoidCallback onTap, {
    double size = 70.0,
  }) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 20,
            spreadRadius: 5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          splashColor: color.withOpacity(0.2),
          child: Icon(icon, color: color, size: size * 0.45),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.style, size: 80, color: AppColors.kLightPlaceholder),
          const SizedBox(height: 20),
          Text(
            "No profiles match your filter!",
            style: TextStyle(color: Colors.grey[600], fontSize: 18),
          ),
          TextButton(
            onPressed: _openFilters,
            child: const Text(
              "Change Filters",
              style: TextStyle(color: AppColors.kPrimaryPink),
            ),
          ),
        ],
      ),
    );
  }
}

// --- HELPER CLASSES ---

class ProfileCard extends StatefulWidget {
  final UserModel user;
  const ProfileCard({super.key, required this.user});

  @override
  State<ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends State<ProfileCard> {
  bool _isPeeking = false;

  @override
  Widget build(BuildContext context) {
    bool shouldBlur =
        widget.user.gender == 'Female' && widget.user.isPhotosBlurred;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProfileScreen(userId: widget.user.uid),
          ),
        );
      },
      onLongPressStart: (_) => setState(() => _isPeeking = true),
      onLongPressEnd: (_) => setState(() => _isPeeking = false),

      child: AnimatedScale(
        scale: _isPeeking ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: shouldBlur ? 15 : 0,
                    sigmaY: shouldBlur ? 15 : 0,
                  ),
                  child: Image.network(
                    widget.user.profilePicUrl ??
                        'https://via.placeholder.com/400',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
                AnimatedOpacity(
                  opacity: _isPeeking ? 0.8 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(color: Colors.black),
                ),
                AnimatedOpacity(
                  opacity: _isPeeking ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.9),
                        ],
                        stops: const [0.5, 1.0],
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "${widget.user.name}, ",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Roboto',
                                ),
                              ),
                              TextSpan(
                                text: "${widget.user.age}",
                                style: const TextStyle(
                                  color: AppColors.kPrimaryPink,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "${widget.user.religion}",
                          style: const TextStyle(
                            color: AppColors.kLightPlaceholder,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutExpo,
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            height: _isPeeking ? null : 0.0,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 15),
                                Container(
                                  width: 40,
                                  height: 2,
                                  color: AppColors.kPrimaryPink,
                                ),
                                const SizedBox(height: 15),
                                const Text(
                                  "About Me",
                                  style: TextStyle(
                                    color: AppColors.kAccentPink,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.user.bio ?? "No bio available.",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Wrap(
                                  spacing: 20,
                                  runSpacing: 10,
                                  children: [
                                    if (widget.user.height != null)
                                      _buildDetailRow(
                                        Icons.height,
                                        "Height: ${widget.user.height}",
                                      ),
                                    _buildDetailRow(
                                      Icons.mosque,
                                      "Sect: ${widget.user.sect}",
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.kAccentPink, size: 16),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.kLightPlaceholder,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class MatchOverlay extends StatefulWidget {
  final UserModel me;
  final UserModel them;
  final String matchId;

  const MatchOverlay({
    super.key,
    required this.me,
    required this.them,
    required this.matchId,
  });

  @override
  State<MatchOverlay> createState() => _MatchOverlayState();
}

class _MatchOverlayState extends State<MatchOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      child: Center(
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.favorite_rounded,
                  color: AppColors.kPrimaryPink,
                  size: 50,
                ),
                const SizedBox(height: 15),
                const Text(
                  "It's a Match!",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.kPrimaryPink,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "You and ${widget.them.name} like each other.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  height: 100,
                  width: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        left: 10,
                        child: _buildAvatar(widget.me.profilePicUrl),
                      ),
                      Positioned(
                        right: 10,
                        child: _buildAvatar(widget.them.profilePicUrl),
                      ),
                      const Positioned(
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.bolt,
                            color: AppColors.kAccentPink,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.kPrimaryPink,
                      elevation: 5,
                      shadowColor: AppColors.kPrimaryPink.withOpacity(0.4),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatRoomScreen(
                            matchId: widget.matchId,
                            currentUserId: widget.me.uid,
                            otherUserId: widget.them.uid,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      "Say Hello 👋",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Keep Swiping",
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(String? url) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2),
        ],
      ),
      child: CircleAvatar(
        radius: 40,
        backgroundColor: Colors.grey[200],
        backgroundImage: NetworkImage(url ?? 'https://via.placeholder.com/150'),
      ),
    );
  }
}
