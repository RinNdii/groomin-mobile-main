import 'package:flutter/material.dart';

class OnboardingPage extends StatelessWidget {
  final VoidCallback onStart;
  const OnboardingPage({super.key, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: c.secondary,
      body: Stack(
        children: [
          // Background melengkung besar bagian bawah
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: size.height *
                  0.55, // Diperbesar agar menutup area bawah dengan sempurna
              width: double.infinity,
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: BorderRadius.vertical(
                  top: Radius.elliptical(size.width * 1.5,
                      180), // Lengkungan lebih lebar dan landai
                ),
              ),
            ),
          ),

          // Konten utama
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 120),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 450),
                child: Column(
                  children: [
                    // Judul
                    Text(
                      'GroomIn',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: c.primary,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Subjudul
                    Text(
                      'Teman Grooming Anabul Kesayanganmu!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: c.primary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Gambar utama (dibesarkan)
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Image.asset('assets/illustrations/splash.png',
                            fit: BoxFit.contain, height: size.height * 0.45),
                        // Penutup Teks Atas "PET GROOMING"
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: size.height * 0.09,
                          child: Container(
                            color: c.secondary,
                          ),
                        ),
                        // Penutup Teks Bawah "Get Started"
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          height: size.height *
                              0.1, // Sesuaikan tinggi penutup bawah
                          child: Container(
                            color: c
                                .primary, // Menggunakan warna oranye (primary) agar menyatu dengan background bawah
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),

          // Tombol Ayo Mulai
          Positioned(
            bottom:120,
            left: 40,
            right: 40,
            child: ElevatedButton(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: c.secondary.withValues(alpha: 0.75),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(40),
                ),
              ),
              child: Text(
                'Ayo Mulai',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: c.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
