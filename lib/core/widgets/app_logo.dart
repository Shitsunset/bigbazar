import 'package:flutter/material.dart';

/// Виджет логотипа BigBazar
/// Используется в хедере, Splash Screen и других местах
class AppLogo extends StatelessWidget {
  final double size;
  final Color? color; // Цвет для перекраски логотипа (если null, используется оригинальный цвет)
  final bool showText; // Для совместимости, но текст уже есть на изображении
  final bool textBelow; // Для совместимости
  
  const AppLogo({
    super.key,
    this.size = 48,
    this.color,
    this.showText = false,
    this.textBelow = false,
  });
  
  @override
  Widget build(BuildContext context) {
    // Используем черную версию для темных цветов, цветную для остальных
    final bool useDarkVersion = color == Colors.black || color == const Color(0xFF000000);
    final logoPath = useDarkVersion 
      ? 'assets/images/logo_black.png'
      : 'assets/images/logo_color.png';
    
    final logoImage = Image.asset(
      logoPath,
      height: size,
      fit: BoxFit.contain,
    );
    
    // Если указан цвет и это не оригинальный цвет логотипа, применяем фильтр
    if (color != null && color != const Color(0xFF6B1EFF)) {
      return ColorFiltered(
        colorFilter: ColorFilter.mode(
          color!,
          BlendMode.srcIn,
        ),
        child: logoImage,
      );
    }
    
    return logoImage;
  }
}









