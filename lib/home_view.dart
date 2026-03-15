import 'dart:math';
import 'package:flutter/material.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  double distance = 0;
  double fuelPrice = 0;
  double consumption = 0; // L/100km
  bool isRoundTrip = false;

  void _reset() {
    setState(() {
      distance = 0;
      fuelPrice = 0;
      consumption = 0;
      isRoundTrip = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Logic: (Distance / 100 * Consumption) * Price. Double if round trip.
    double effectiveDistance = isRoundTrip ? distance * 2 : distance;
    double totalCost = (effectiveDistance / 100) * consumption * fuelPrice;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.5,
            colors: [Color(0xFF1A1A1A), Color(0xFF000000)],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 60),

              SizedBox(
                width: screenWidth * 0.5,
                height: screenWidth * 0.3,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: 0,
                    end: totalCost > 180 ? 180 : totalCost,
                  ),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutQuart,
                  builder: (context, value, child) {
                    // Normalize value for the gauge (0 to PI)
                    double angle = (value / 200) * pi;
                    return CustomPaint(
                      size: Size(screenWidth * 0.8, screenWidth * 0.4),
                      painter: _GaugeWidget(angle),
                    );
                  },
                ),
              ),

              Text(
                'Estimated Total Cost',
                style: TextStyle(color: Colors.white54, letterSpacing: 1.2),
              ),
              Text(
                '\$${totalCost.toStringAsFixed(2)}',
                style: TextStyle(
                  color: const Color(0xFFD4AF37),
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Color(0xFFD4AF37).withValues(alpha: 0.5),
                      blurRadius: 20,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Stats Cards
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatCard(
                    'Distance',
                    '${distance.toInt()} km',
                    Icons.route,
                  ),
                  _buildStatCard(
                    'Avg',
                    '${consumption.toInt()} L/100',
                    Icons.speed,
                  ),
                  _buildStatCard(
                    'Fuel',
                    '\$${fuelPrice.toStringAsFixed(2)}',
                    Icons.local_gas_station,
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    _buildSlider(
                      'Trip Distance (km)',
                      distance,
                      500,
                      (val) => setState(() => distance = val),
                    ),
                    _buildSlider(
                      'Fuel Consumption (L/100km)',
                      consumption,
                      20,
                      (val) => setState(() => consumption = val),
                    ),
                    _buildSlider(
                      'Fuel Price (per Liter)',
                      fuelPrice,
                      5,
                      (val) => setState(() => fuelPrice = val),
                    ),

                    const SizedBox(height: 10),

                    SwitchListTile(
                      title: Text(
                        "Round Trip",
                        style: TextStyle(color: Colors.white70),
                      ),
                      subtitle: Text(
                        "Doubles the distance calculation",
                        style: TextStyle(color: Colors.white24, fontSize: 12),
                      ),
                      value: isRoundTrip,
                      activeThumbColor: const Color(0xFFD4AF37),
                      onChanged: (val) => setState(() => isRoundTrip = val),
                    ),

                    const SizedBox(height: 30),

                    _buildGradientButton("RESET CALCULATION", _reset),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      width: 100,
      padding: EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Icon(icon, color: Color(0xFFD4AF37), size: 20),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          Text(title, style: TextStyle(color: Colors.white38, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildSlider(
    String label,
    double value,
    double max,
    Function(double) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: Colors.white70, fontSize: 13)),
            Text(
              value.toStringAsFixed(1),
              style: TextStyle(color: Color(0xFFD4AF37)),
            ),
          ],
        ),
        Slider(
          value: value,
          min: 0,
          max: max,
          activeColor: const Color(0xFFD4AF37),
          inactiveColor: Colors.white10,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildGradientButton(String text, VoidCallback onPressed) {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFD4AF37), Color(0xFF8B6B1B)],
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _GaugeWidget extends CustomPainter {
  final double needleAngle;
  _GaugeWidget(this.needleAngle);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 1.5;

    final arcPaint = Paint()
      ..color = Colors.white10
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;

    // Draw Background Track
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi,
      pi,
      false,
      arcPaint,
    );

    // Draw Gold Progress
    final progressPaint = Paint()
      ..color = const Color(0xFFD4AF37)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi,
      needleAngle.clamp(0.0, pi),
      false,
      progressPaint,
    );

    // Draw Needle
    final needlePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      center,
      Offset(
        center.dx + (radius - 30) * cos(pi + needleAngle),
        center.dy + (radius - 30) * sin(pi + needleAngle),
      ),
      needlePaint,
    );

    canvas.drawCircle(center, 8, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_GaugeWidget oldDelegate) =>
      oldDelegate.needleAngle != needleAngle;
}
