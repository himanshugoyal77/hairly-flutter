import 'package:flutter/material.dart';
import 'package:hairly/screens/Facescan_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF221019) : const Color(0xFFf8f6f7),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Hero Image
                    Container(
                      width: double.infinity,
                      height: 384,
                      margin: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: const DecorationImage(
                          image: NetworkImage(
                            "https://lh3.googleusercontent.com/aida-public/AB6AXuCxmdZsCaqxSdNkIzWfJz21fCWlu-BeNT41BfydhjlEB7aLAL1Wu0QIzA55LN9joPRn51uEUK7sPAfRDZSNd-DU0yWMgZsExCvAg90XcduMOI-J476mTD9slIruzok7z90sv3s2D_1-Hy3umIzyb1YC3ewrj6g0QIuahr0tFpSoJg6GG2L4BI5eFdv1z-HIXKcVsdaj9epaTzP3sI4j9Vrxsi1cbc1YkSXcMZRJQ-0nIkbUeJe-BbCAoXB4saqxEkYOhTOtk_tPkwM",
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    // Title
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "Your Next Hairstyle, Reimagined.",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color:
                              isDark ? Colors.white : const Color(0xFF0f172a),
                          height: 1.25,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    // Subtitle
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      child: Text(
                        "Use the power of AI to discover and try on the perfect look for you.",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.normal,
                          color: isDark
                              ? const Color(0xFFcbd5e1)
                              : const Color(0xFF475569),
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    // Features List
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          _FeatureCard(
                            icon: Icons.photo_camera,
                            title: "Instant Try-On",
                            subtitle:
                                "See any hairstyle on you from a single photo.",
                            isDark: isDark,
                          ),
                          const SizedBox(height: 8),
                          _FeatureCard(
                            icon: Icons.auto_awesome,
                            title: "AI Recommendations",
                            subtitle:
                                "Get personalized suggestions that suit your style.",
                            isDark: isDark,
                          ),
                          const SizedBox(height: 8),
                          _FeatureCard(
                            icon: Icons.trending_up,
                            title: "Explore Trends",
                            subtitle:
                                "Discover the latest and most popular hairstyles.",
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Buttons
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF221019).withOpacity(0.8)
                    : const Color(0xFFf8f6f7).withOpacity(0.8),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigate to facescan screen
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const FaceScanScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFee2b8c),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Find My Style",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      foregroundColor: isDark
                          ? const Color(0xFFcbd5e1)
                          : const Color(0xFF475569),
                    ),
                    child: const Text(
                      "Already have an account? Sign In",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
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
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF221019) : const Color(0xFFf8f6f7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFee2b8c).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: const Color(0xFFee2b8c),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : const Color(0xFF0f172a),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    color: isDark
                        ? const Color(0xFF94a3b8)
                        : const Color(0xFF64748b),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
