import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:sema_link/core/constants/app_images.dart';
import 'package:sema_link/models/Onboarding.dart';
import 'package:sema_link/pages/widgets/onboarding/onboarding_slide.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Onboarding> _slides = [
    Onboarding(
        title: "Salama Kila Wakati",
        body: "SemaLink keeps your chats private and secure. Your messages stay where they belong with you.",
        image: onBoarding1,
    ),
    Onboarding(
        title: "Sema kwa Uhuru",
        body: "Chat freely, share instantly, and connect with people muhimu in your life with confidence.",
        image: onBoarding2,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
          child: Column(
            children: [
              Text(
                  "SemaLink",
                style: theme.textTheme.titleLarge!.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                  "Messaging",
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: theme.colorScheme.onSurface.withAlpha(100),
                ),
              ),

              Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) => setState(() => _currentPage = index),
                    itemCount: _slides.length,
                      itemBuilder: (context, index) => OnboardingSlide(slide: _slides[index]),
                  )
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                    (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: _currentPage == index ? 24 : 8,
                      decoration: BoxDecoration(
                        color: _currentPage == index ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    )
                ),
              ),
              
              Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                          onPressed: (){},
                          child: const Text(
                            "Get Started",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                      ),
                    ),

                    const SizedBox(height: 16,),

                    RichText(
                      textAlign: TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(color: Colors.black, fontSize: 16),
                          children: [
                            const TextSpan(text: "By tapping Get Started you accept our "),
                            TextSpan(
                              text: "Terms of Service",
                              style: const TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  // Handle tap here
                                  print("Terms tapped");
                                },
                            ),
                            const TextSpan(text: " and "),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: const TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  // Handle tap here
                                  print("Privacy tapped");
                                },
                            )
                          ]
                        )
                    )
                  ],
                ),
              )
            ],
          )
      ),
    );
  }
}
