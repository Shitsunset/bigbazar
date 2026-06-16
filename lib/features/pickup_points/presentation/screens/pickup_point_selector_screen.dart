import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../../orders/presentation/providers/order_providers.dart';
import '../../domain/entities/pickup_point.dart';
import '../providers/pickup_point_providers.dart';

class PickupPointSelectorScreen extends ConsumerStatefulWidget {
  const PickupPointSelectorScreen({super.key});
  
  @override
  ConsumerState<PickupPointSelectorScreen> createState() => _PickupPointSelectorScreenState();
}

class _PickupPointSelectorScreenState extends ConsumerState<PickupPointSelectorScreen> {
  int? _selectedPickupPointId;
  bool _isCreatingOrder = false;
  
  Future<void> _createOrder() async {
    if (_selectedPickupPointId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выберите пункт выдачи'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    final cartState = ref.read(cartProvider);
    if (cartState.cart == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Корзина пуста'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    final cartId = cartState.cart!.id;
    if (cartId == null || cartId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ошибка: неверный ID корзины'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    // Получаем ID текущего пользователя
    final authState = ref.read(authStateProvider);
    final customerId = authState.user?.id;
    
    if (customerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ошибка: пользователь не авторизован'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    setState(() {
      _isCreatingOrder = true;
    });
    
    final result = await ref.read(createOrderFromCartUseCaseProvider).call(
      cartId: cartId,
      pickupPointId: _selectedPickupPointId!,
      customerId: customerId,
    );
    
    if (mounted) {
      setState(() {
        _isCreatingOrder = false;
      });
      
      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message),
              backgroundColor: Colors.red,
            ),
          );
        },
        (order) {
          // Refresh cart and orders
          ref.invalidate(cartProvider);
          ref.invalidate(ordersProvider);
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Заказ успешно создан!'),
              backgroundColor: Colors.green,
            ),
          );
          
          context.go('/home');
        },
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final pickupPointsAsync = ref.watch(pickupPointsProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Выберите пункт выдачи'),
      ),
      body: pickupPointsAsync.when(
        data: (pickupPoints) {
          if (pickupPoints.isEmpty) {
            return const Center(
              child: Text('Нет доступных пунктов выдачи'),
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            itemCount: pickupPoints.length,
            itemBuilder: (context, index) {
              final point = pickupPoints[index];
              return Card(
                margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
                color: Theme.of(context).cardColor,
                child: RadioListTile<int>(
                  value: point.id,
                  groupValue: _selectedPickupPointId,
                  onChanged: (value) {
                    setState(() {
                      _selectedPickupPointId = value;
                    });
                  },
                  title: Text(
                    point.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? null
                          : null,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(point.fullAddress),
                      if (point.phone != null) ...[
                        const SizedBox(height: 4),
                        Text('Тел: ${point.phone}'),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Ошибка загрузки: $error'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => ref.invalidate(pickupPointsProvider),
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: FilledButton(
            onPressed: _isCreatingOrder ? null : _createOrder,
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: _isCreatingOrder
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Оформить заказ'),
            ),
          ),
        ),
      ),
    );
  }
}

