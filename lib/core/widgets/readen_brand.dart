import 'package:flutter/material.dart';

class ReadenBrand extends StatelessWidget {
  const ReadenBrand({super.key, this.showTagline = false});

  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'READEN${showTagline ? ', A World of Knowledge' : ''}',
      child: Image.asset(
        'assets/app_brand/app_name_design.png',
        height: showTagline ? 54 : 31,
        fit: BoxFit.contain,
      ),
    );
  }
}
