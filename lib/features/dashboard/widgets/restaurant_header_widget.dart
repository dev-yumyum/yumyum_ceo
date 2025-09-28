import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../restaurant/providers/restaurant_provider.dart';
import '../../restaurant/models/restaurant.dart';

class RestaurantHeaderWidget extends StatefulWidget {
  const RestaurantHeaderWidget({Key? key}) : super(key: key);

  @override
  State<RestaurantHeaderWidget> createState() => _RestaurantHeaderWidgetState();
}

class _RestaurantHeaderWidgetState extends State<RestaurantHeaderWidget> {
  bool showStoreInfo = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantProvider>(
      builder: (context, restaurantProvider, child) {
        final restaurant = restaurantProvider.restaurant;
        
        if (restaurant == null) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 운영 상태 및 시간
              Row(
                children: [
                  // 상태 표시
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: restaurant.modeColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${restaurant.modeDisplayKorean} • 보통',
                        style: TextStyle(
                          color: restaurant.modeColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        restaurant.operatingHours,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // 운영 모드 변경 버튼
                  ElevatedButton.icon(
                    onPressed: restaurantProvider.isLoading 
                        ? null 
                        : () => _showModeChangeDialog(context, restaurantProvider),
                    icon: restaurantProvider.isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.settings, size: 16),
                    label: const Text('모드 변경'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[50],
                      foregroundColor: Colors.blue[700],
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  ),
                ],
              ),
              
              // 매장 정보 (토글 가능)
              if (showStoreInfo) ...[
                const SizedBox(height: 16),
                
                // 매장명
                Text(
                  restaurant.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // 매장 ID
                Text(
                  '매장 ID ${restaurant.storeId}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
              
              // 토글 버튼
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    showStoreInfo = !showStoreInfo;
                  });
                },
                icon: Icon(
                  showStoreInfo ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                ),
                label: Text(showStoreInfo ? '간단히 보기' : '매장 정보 보기'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showModeChangeDialog(BuildContext context, RestaurantProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          '운영 모드 변경',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: RestaurantMode.values.map((mode) {
            final isSelected = provider.restaurant?.mode == mode;
            
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: isSelected 
                    ? mode.color.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected 
                      ? mode.color
                      : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: ListTile(
                leading: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: mode.color,
                    shape: BoxShape.circle,
                  ),
                ),
                title: Text(
                  mode.korean,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? mode.color : Colors.black87,
                  ),
                ),
                subtitle: Text(mode.english),
                onTap: () {
                  provider.changeMode(mode);
                  Navigator.of(context).pop();
                },
              ),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
        ],
      ),
    );
  }
}
