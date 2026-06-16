import 'package:flutter/material.dart';
import 'dart:math' as math;

class PromoBanner extends StatelessWidget {
  const PromoBanner({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7B3FE4), Color(0xFF6B1EFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B1EFF).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Фоновые символы процентов
          ...List.generate(15, (index) {
            final random = math.Random(index * 42);
            return Positioned(
              left: random.nextDouble() * 300,
              top: random.nextDouble() * 160,
              child: Transform.rotate(
                angle: random.nextDouble() * 0.5 - 0.25,
                child: Text(
                  '%',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.08 + random.nextDouble() * 0.07),
                    fontSize: 20 + random.nextDouble() * 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
          
          // Контент
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Верхний баннер "РАСПРОДАЖА"
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B4FE8),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Text(
                    'РАСПРОДАЖА',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                
                // Большие числа "11.11" с 3D эффектом
                Stack(
                  children: [
                    // Тень/3D эффект
                    Transform.translate(
                      offset: const Offset(3, 3),
                      child: Text(
                        '11.11',
                        style: TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          height: 1,
                          letterSpacing: -2,
                          foreground: Paint()
                            ..style = PaintingStyle.stroke
                            ..strokeWidth = 2
                            ..color = Colors.white.withOpacity(0.3),
                        ),
                      ),
                    ),
                    // Контур
                    Text(
                      '11.11',
                      style: TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        height: 1,
                        letterSpacing: -2,
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 3
                          ..color = Colors.white,
                      ),
                    ),
                    // Заливка (прозрачная - только контур виден)
                    const Text(
                      '11.11',
                      style: TextStyle(
                        color: Colors.transparent,
                        fontSize: 72,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        height: 1,
                        letterSpacing: -2,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Нижний баннер "до -90%"
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5A1BD4),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'до',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        '-90%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
