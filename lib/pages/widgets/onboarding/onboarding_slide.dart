import 'package:flutter/material.dart';
import 'package:sema_link/models/Onboarding.dart';
import 'package:sizer/sizer.dart';

class OnboardingSlide extends StatelessWidget {
  final Onboarding slide;
  const OnboardingSlide({super.key, required this.slide});

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Image.asset(slide.image, height: 40.h,),
          const SizedBox(height: 48,),
          Text(
            slide.title, textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16,),
          Text(
            slide.body,
            textAlign: TextAlign.center,
          )
        ],
      ),
    );
  }
}
