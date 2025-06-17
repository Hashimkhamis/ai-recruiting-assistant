import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF232222),
      body: Center(
        child: Container(
          width: 393,
          height: 852,
          decoration: ShapeDecoration(
            color: const Color(0xFF232222),
            shape: RoundedRectangleBorder(
              side: const BorderSide(width: 1, color: Colors.white),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: Stack(
            children: [
              // Lila Balken
              Positioned(
                left: -1,
                top: 333,
                child: Container(
                  width: 394,
                  height: 122,
                  decoration: const BoxDecoration(
                    color: Color(0xFFB3A0FF),
                  ),
                ),
              ),

              // Uhrzeile
              Positioned(
                left: 0,
                top: 0,
                child: Container(
                  width: 393,
                  height: 32,
                  decoration: const BoxDecoration(),
                  child: const Padding(
                    padding: EdgeInsets.only(left: 35, top: 9),
                    child: Text(
                      '16:04',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontFamily: 'League Spartan',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),

              // Textfeld Email
              Positioned(
                left: 41,
                top: 384,
                child: Container(
                  width: 311,
                  height: 45,
                  decoration: ShapeDecoration(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(width: 1, color: Colors.white),
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),

              // Label
              const Positioned(
                left: 50,
                top: 357,
                child: Text(
                  'Enter your email address',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'League Spartan',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // Button (Hintergrund leicht transparent)
              Positioned(
                left: 114,
                top: 501,
                child: Container(
                  width: 178.56,
                  height: 44,
                  decoration: ShapeDecoration(
                    color: Colors.white.withAlpha(23),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
              ),

              // Button Outline
              Positioned(
                left: 114,
                top: 501,
                child: Container(
                  width: 178.56,
                  height: 44,
                  decoration: ShapeDecoration(
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(width: 0.5, color: Colors.white),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
              ),

              // Button Text
              const Positioned(
                left: 127,
                top: 511,
                child: SizedBox(
                  width: 153,
                  height: 23,
                  child: Text(
                    'Continue',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              // Back-Arrow oder Dekoration (Platzhalter leerer Container)
              const Positioned(
                left: 35,
                top: 71,
                child: SizedBox(
                  width: 6,
                  height: 11,
                ),
              ),

              // Titel "Forgotten Password"
              const Positioned(
                left: 93,
                top: 62,
                child: Text(
                  'Forgotten Password',
                  style: TextStyle(
                    color: Color(0xFFE2F163),
                    fontSize: 20,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              // Headline
              const Positioned(
                left: 90,
                top: 207,
                child: Text(
                  'Forgot Password?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF896CFE),
                    fontSize: 24,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              // Platzhalter-Text für Email (evtl. als Hint gedacht)
              const Positioned(
                left: 57,
                top: 400,
                child: SizedBox(
                  width: 293,
                  child: Text(
                    'example@example.com',
                    style: TextStyle(
                      color: Color(0xFF232222),
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      height: 0.88,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
