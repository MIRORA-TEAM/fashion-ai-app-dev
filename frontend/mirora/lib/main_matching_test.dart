import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mirora/features/catalogue/screens/matching_outfits_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MatchingOutfitsScreen(baseProductId: '1'),
      ),
    ),
  );
}
