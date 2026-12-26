import 'package:flutter/material.dart';

import 'kul_mascot.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Yükleniyor',
      child: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KulMascot(mood: KulMood.scan, size: 96),
              SizedBox(height: 16),
              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  minHeight: 6,
                  borderRadius: BorderRadius.all(Radius.circular(3)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
