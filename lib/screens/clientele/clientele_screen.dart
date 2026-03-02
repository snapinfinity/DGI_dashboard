import 'package:flutter/material.dart';
import 'package:dgi_dashboard/screens/clientele/widgets/clientele_header_widget.dart';
import 'package:dgi_dashboard/screens/clientele/widgets/clientele_list_widget.dart';

class ClienteleScreen extends StatelessWidget {
  const ClienteleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isDesktop = width > 800;
    final double horizontalPadding = isDesktop ? 50.0 : 24.0;

    return Container(
      color: Colors.transparent,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClienteleHeaderWidget(),
            SizedBox(height: 24),
            ClienteleListWidget(),
          ],
        ),
      ),
    );
  }
}
