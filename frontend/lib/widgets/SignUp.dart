import 'package:flutter/material.dart';

class CreateAccountScreen extends StatelessWidget {
  const CreateAccountScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF232222),
      body: Center(
        child: Container(
          width: 393,
          height: 852,
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: const Color(0xFF232222),
            shape: RoundedRectangleBorder(
              side: const BorderSide(width: 1, color: Colors.white),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 1,
                top: 160,
                child: Container(
                  width: 393,
                  height: 476,
                  color: const Color(0xFFB3A0FF),
                ),
              ),
              const Positioned(
                left: 48,
                top: 275,
                child: Text(
                  'Last name',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'League Spartan',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Positioned(
                left: 43,
                top: 300,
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
              const Positioned(
                left: 59,
                top: 313,
                child: SizedBox(
                  width: 293,
                  child: Text(
                    'mustermann',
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
              const Positioned(
                left: 0,
                top: 0,
                child: SizedBox(
                  width: 393,
                  height: 32,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 35,
                        top: 9,
                        child: SizedBox(
                          width: 30,
                          height: 14,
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
                    ],
                  ),
                ),
              ),
              const Positioned(
                left: 59,
                top: 228,
                child: SizedBox(
                  width: 293,
                  child: Text(
                    'max ',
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
              Positioned(
                left: 41,
                top: 474,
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
              const Positioned(
                left: 59,
                top: 486,
                child: SizedBox(
                  width: 269,
                  child: Text(
                    '*************',
                    style: TextStyle(
                      color: Color(0xFF232222),
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      height: 0.88,
                      letterSpacing: 3.68,
                    ),
                  ),
                ),
              ),
              const Positioned(
                left: 65,
                top: 575,
                child: SizedBox(
                  width: 199,
                  child: Text(
                    '*************',
                    style: TextStyle(
                      color: Color(0xFF232222),
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      height: 0.88,
                      letterSpacing: 3.68,
                    ),
                  ),
                ),
              ),
              const Positioned(
                left: 48,
                top: 187,
                child: Text(
                  'First name',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'League Spartan',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Positioned(
                left: 48,
                top: 360,
                child: Text(
                  'Email or Mobile Number',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'League Spartan',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Positioned(
                left: 48,
                top: 448,
                child: Text(
                  'Password',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'League Spartan',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Positioned(
                left: 59,
                top: 403,
                child: SizedBox(
                  width: 293,
                  child: Text(
                    '+123 567 89000',
                    style: TextStyle(
                      color: Color(0xFF391713),
                      fontSize: 20,
                      fontFamily: 'League Spartan',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
              const Positioned(
                left: 43,
                top: 536,
                child: Text(
                  ' Confirm Password',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'League Spartan',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Positioned(
                left: 115,
                top: 62,
                child: Text(
                  'Create Account',
                  style: TextStyle(
                    color: Color(0xFFE2F163),
                    fontSize: 20,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Positioned(
                left: 142,
                top: 106,
                child: Text(
                  "let's start!",
                  style: TextStyle(
                    color: Color(0xFF896CFE),
                    fontSize: 20,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Positioned(
                left: 107,
                top: 720,
                child: Container(
                  width: 178.56,
                  height: 44,
                  decoration: ShapeDecoration(
                    color: Colors.white.withOpacity(0.09),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                      side: const BorderSide(width: 0.5, color: Colors.white),
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      'Sign Up',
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
              ),
              const Positioned(
                left: 65,
                top: 789,
                child: SizedBox(
                  width: 273,
                  height: 28,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Already have an account? ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontFamily: 'League Spartan',
                            fontWeight: FontWeight.w300,
                            height: 0.93,
                          ),
                        ),
                        TextSpan(
                          text: 'Log in',
                          style: TextStyle(
                            color: Color(0xFFE2F163),
                            fontSize: 15,
                            fontFamily: 'League Spartan',
                            fontWeight: FontWeight.w300,
                            height: 0.93,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const Positioned(
                left: 56,
                top: 664,
                child: SizedBox(
                  width: 273,
                  height: 28,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'By continuing, you agree to \n',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontFamily: 'League Spartan',
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        TextSpan(
                          text: 'Terms of Use',
                          style: TextStyle(
                            color: Color(0xFFE2F163),
                            fontSize: 16,
                            fontFamily: 'League Spartan',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: ' and ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontFamily: 'League Spartan',
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        TextSpan(
                          text: 'Privacy Policy.',
                          style: TextStyle(
                            color: Color(0xFFE2F163),
                            fontSize: 16,
                            fontFamily: 'League Spartan',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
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
