import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../../core/theme/app_theme.dart';

class PromoBanners extends StatelessWidget {
  const PromoBanners({super.key});
  
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bannerWidth = screenWidth * 0.35;
    final spacing = 8.0;
    
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Stack(
        children: [
          // Центральный баннер (по центру)
          Center(
            child: SizedBox(
              width: bannerWidth,
              child: _buildCenterBanner(context),
            ),
          ),
          
          // Левый баннер (сдвинут влево, частично виден)
          Positioned(
            left: 16 - bannerWidth * 0.3, // Частично за экраном слева
            top: 0,
            bottom: 0,
            child: SizedBox(
              width: bannerWidth,
              child: _buildPromoBanner(
                context,
                imagePath: 'assets/images/promo_left.png',
              ),
            ),
          ),
          
          // Правый баннер (сдвинут вправо, частично виден)
          Positioned(
            right: 16 - bannerWidth * 0.3, // Частично за экраном справа
            top: 0,
            bottom: 0,
            child: SizedBox(
              width: bannerWidth,
              child: _buildPromoBanner(
                context,
                imagePath: 'assets/images/promo_right.png',
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPromoBanner(BuildContext context, {required String imagePath}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Image.asset(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: const Center(
              child: Icon(Icons.image_not_supported, color: Colors.grey),
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildCenterBanner(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7B3FE4), Color(0xFF6B1EFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.medium),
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
          ...List.generate(10, (index) {
            final random = math.Random(index * 42);
            return Positioned(
              left: random.nextDouble() * 120,
              top: random.nextDouble() * 160,
              child: Transform.rotate(
                angle: random.nextDouble() * 0.5 - 0.25,
                child: Text(
                  '%',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.08 + random.nextDouble() * 0.07),
                    fontSize: 12 + random.nextDouble() * 12,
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
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B4FE8),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text(
                    'РАСПРОДАЖА',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                
                // Большие числа "11.11" с 3D эффектом
                Stack(
                  children: [
                    // Тень/3D эффект
                    Transform.translate(
                      offset: const Offset(1.5, 1.5),
                      child: Text(
                        '11.11',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          height: 1,
                          letterSpacing: -1,
                          foreground: Paint()
                            ..style = PaintingStyle.stroke
                            ..strokeWidth = 1.2
                            ..color = Colors.white.withOpacity(0.3),
                        ),
                      ),
                    ),
                    // Контур
                    Text(
                      '11.11',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        height: 1,
                        letterSpacing: -1,
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 1.8
                          ..color = Colors.white,
                      ),
                    ),
                    // Заливка (прозрачная - только контур виден)
                    const Text(
                      '11.11',
                      style: TextStyle(
                        color: Colors.transparent,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        height: 1,
                        letterSpacing: -1,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 4),
                
                // Нижний баннер "до -90%"
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5A1BD4),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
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
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        '-90%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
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



