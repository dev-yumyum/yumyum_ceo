import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/store_info_provider.dart';
import 'models/operating_hours.dart';

class OperatingHoursScreen extends StatefulWidget {
  const OperatingHoursScreen({super.key});

  @override
  State<OperatingHoursScreen> createState() => _OperatingHoursScreenState();
}

class _OperatingHoursScreenState extends State<OperatingHoursScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  
  // 정기휴무일 설정용
  int _selectedWeekOfMonth = 1;
  int _selectedDayOfWeek = 0;
  final TextEditingController _regularHolidayDescController = TextEditingController();
  
  // 임시휴무일 설정용
  int _selectedHolidayType = 0; // 0: 오늘, 1: 내일, 2: 날짜선택
  DateTime _selectedStartDate = DateTime.now();
  DateTime _selectedEndDate = DateTime.now();
  final TextEditingController _tempHolidayDescController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _regularHolidayDescController.dispose();
    _tempHolidayDescController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          '영업시간·휴무',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blue[700],
          unselectedLabelColor: Colors.grey[600],
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          indicatorColor: Colors.blue[700],
          tabs: const [
            Tab(text: '영업시간'),
            Tab(text: '정기휴무'),
            Tab(text: '임시휴무'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOperatingHoursTab(),
          _buildRegularHolidayTab(),
          _buildTemporaryHolidayTab(),
        ],
      ),
    );
  }

  Widget _buildOperatingHoursTab() {
    return Consumer<StoreInfoProvider>(
      builder: (context, provider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 24시간 운영 체크박스
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: provider.operatingHours.is24Hours,
                      onChanged: (value) {
                        provider.set24HoursOperation(value ?? false);
                      },
                      activeColor: Colors.blue[700],
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '24시간 운영',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (provider.operatingHours.is24Hours)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '24시간',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 요일별 운영시간 설정
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.access_time, 
                            color: Colors.grey[600], 
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '요일별 운영시간',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...provider.operatingHours.dailyHours.map((dailyHour) {
                      return _buildDailyHourRow(context, provider, dailyHour);
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 저장 버튼
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => _saveOperatingHours(context, provider),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    '저장',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDailyHourRow(
    BuildContext context,
    StoreInfoProvider provider,
    DailyOperatingHours dailyHour,
  ) {
    final isDisabled = provider.operatingHours.is24Hours;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!, width: 1),
        ),
      ),
      child: Row(
        children: [
          // 요일명
          SizedBox(
            width: 60,
            child: Text(
              dailyHour.dayName,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDisabled ? Colors.grey[400] : Colors.black87,
              ),
            ),
          ),

          const SizedBox(width: 16),

          // 휴무 체크박스
          Checkbox(
            value: dailyHour.isClosed,
            onChanged: isDisabled ? null : (value) {
              provider.setDayClosed(dailyHour.dayOfWeek, value ?? false);
            },
            activeColor: Colors.red[600],
          ),
          Text(
            '휴무',
            style: TextStyle(
              fontSize: 12,
              color: dailyHour.isClosed 
                ? Colors.red[600] 
                : (isDisabled ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),

          const SizedBox(width: 16),

          if (!dailyHour.isClosed) ...[
            // 시작 시간 선택
            _buildTimeSelector(
              context,
              provider,
              dailyHour.dayOfWeek,
              dailyHour.openTime,
              isOpenTime: true,
              isDisabled: isDisabled,
            ),

            const SizedBox(width: 8),
            Text(
              '~',
              style: TextStyle(
                color: isDisabled ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(width: 8),

            // 종료 시간 선택
            _buildTimeSelector(
              context,
              provider,
              dailyHour.dayOfWeek,
              dailyHour.closeTime,
              isOpenTime: false,
              isDisabled: isDisabled,
            ),
          ] else ...[
            const Expanded(
              child: Text(
                '휴무일',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeSelector(
    BuildContext context,
    StoreInfoProvider provider,
    int dayOfWeek,
    OperatingTime currentTime, {
    required bool isOpenTime,
    required bool isDisabled,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : () {
        _showTimeSelectionBottomSheet(
          context,
          provider,
          dayOfWeek,
          currentTime,
          isOpenTime,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDisabled ? Colors.grey[100] : Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDisabled ? Colors.grey[300]! : Colors.grey[400]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _getDisplayTime(provider, dayOfWeek, currentTime, isOpenTime),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDisabled ? Colors.grey[400] : Colors.black87,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              size: 16,
              color: isDisabled ? Colors.grey[400] : Colors.grey[600],
            ),
          ],
        ),
      ),
    );
  }

  // 시간 표시 헬퍼 메서드
  String _getDisplayTime(
    StoreInfoProvider provider,
    int dayOfWeek,
    OperatingTime currentTime,
    bool isOpenTime,
  ) {
    if (provider.operatingHours.is24Hours && currentTime.hour == 24) {
      return '24:00';
    }
    
    // 종료시간이고, 시작시간보다 작으면서 0-6시인 경우 익일로 표시
    if (!isOpenTime) {
      final currentDailyHour = provider.operatingHours.dailyHours
          .firstWhere((dh) => dh.dayOfWeek == dayOfWeek);
      final openHour = currentDailyHour.openTime.hour;
      final closeHour = currentTime.hour;
      
      if (closeHour < openHour && closeHour <= 6) {
        return '익일 ${currentTime.formatted}';
      }
    }
    
    return currentTime.formatted;
  }

  void _showTimeSelectionBottomSheet(
    BuildContext context,
    StoreInfoProvider provider,
    int dayOfWeek,
    OperatingTime currentTime,
    bool isOpenTime,
  ) {
    int selectedHour = currentTime.hour;
    int selectedMinute = currentTime.minute;
    
    // 종료시간의 경우, 시작시간과 비교해서 익일 여부 판단
    if (!isOpenTime) {
      final currentDailyHour = provider.operatingHours.dailyHours
          .firstWhere((dh) => dh.dayOfWeek == dayOfWeek);
      final openHour = currentDailyHour.openTime.hour;
      final closeHour = currentTime.hour;
      
      // 종료시간이 시작시간보다 작으면 익일로 간주 (단, 0-6시만)
      if (closeHour < openHour && closeHour <= 6) {
        selectedHour = closeHour + 24; // 24를 더해서 익일 시간으로 변환
      }
    }
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setBottomSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 상단 드래그 핸들
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // 제목
                    Text(
                      '${isOpenTime ? '시작' : '종료'} 시간 설정',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // 시간 선택 UI
                    Row(
                      children: [
                        // 시간 선택
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '시간',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 120,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: ListWheelScrollView.useDelegate(
                                  controller: FixedExtentScrollController(
                                    initialItem: selectedHour,
                                  ),
                                  itemExtent: 40,
                                  perspective: 0.005,
                                  onSelectedItemChanged: (index) {
                                    setBottomSheetState(() {
                                      selectedHour = index;
                                    });
                                  },
                                  childDelegate: ListWheelChildBuilderDelegate(
                                    childCount: isOpenTime 
                                        ? provider.getHourOptions().length 
                                        : provider.getCloseHourOptions().length,
                                    builder: (context, index) {
                                      String displayText;
                                      if (isOpenTime) {
                                        displayText = '${index.toString().padLeft(2, '0')}:00';
                                      } else {
                                        if (index >= 25) {
                                          // 익일 시간 표시 (25 = 익일 01:00, 30 = 익일 06:00)
                                          displayText = '익일 ${(index - 24).toString().padLeft(2, '0')}:00';
                                        } else {
                                          displayText = '${index.toString().padLeft(2, '0')}:00';
                                        }
                                      }
                                      
                                      return Container(
                                        height: 40,
                                        alignment: Alignment.center,
                                        child: Text(
                                          displayText,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: selectedHour == index 
                                                ? FontWeight.w600 
                                                : FontWeight.w400,
                                            color: selectedHour == index 
                                                ? Colors.blue[700] 
                                                : Colors.black87,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(width: 16),
                        
                        // 분 선택
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '분',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 120,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: ListWheelScrollView.useDelegate(
                                  controller: FixedExtentScrollController(
                                    initialItem: selectedMinute,
                                  ),
                                  itemExtent: 40,
                                  perspective: 0.005,
                                  onSelectedItemChanged: (index) {
                                    setBottomSheetState(() {
                                      selectedMinute = index;
                                    });
                                  },
                                  childDelegate: ListWheelChildBuilderDelegate(
                                    childCount: provider.getMinuteOptions().length,
                                    builder: (context, index) {
                                      return Container(
                                        height: 40,
                                        alignment: Alignment.center,
                                        child: Text(
                                          '${index.toString().padLeft(2, '0')}',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: selectedMinute == index 
                                                ? FontWeight.w600 
                                                : FontWeight.w400,
                                            color: selectedMinute == index 
                                                ? Colors.blue[700] 
                                                : Colors.black87,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // 버튼들
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.grey[300]!),
                              ),
                            ),
                            child: const Text(
                              '취소',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              // 종료시간의 경우 25 이상이면 실제 시간으로 변환 (25 = 1, 26 = 2, ...)
                              int actualHour = selectedHour;
                              if (!isOpenTime && selectedHour >= 25) {
                                actualHour = selectedHour - 24;
                              }
                              
                              final newTime = OperatingTime(hour: actualHour, minute: selectedMinute);
                              final currentDailyHour = provider.operatingHours.dailyHours
                                  .firstWhere((dh) => dh.dayOfWeek == dayOfWeek);
                              
                              if (isOpenTime) {
                                provider.updateDailyOperatingHours(
                                  dayOfWeek,
                                  newTime,
                                  currentDailyHour.closeTime,
                                );
                              } else {
                                provider.updateDailyOperatingHours(
                                  dayOfWeek,
                                  currentDailyHour.openTime,
                                  newTime,
                                );
                              }
                              
                              Navigator.of(context).pop();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[700],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              '확인',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRegularHolidayTab() {
    return Consumer<StoreInfoProvider>(
      builder: (context, provider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 정기휴무일 추가 폼
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '정기휴무일 추가',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _selectedWeekOfMonth,
                            decoration: const InputDecoration(
                              labelText: '주차',
                              border: OutlineInputBorder(),
                            ),
                            items: [1, 2, 3, 4].map((week) {
                              final weekOptions = provider.getWeekOptions();
                              return DropdownMenuItem(
                                value: week,
                                child: Text(weekOptions[week - 1]),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedWeekOfMonth = value ?? 1;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _selectedDayOfWeek,
                            decoration: const InputDecoration(
                              labelText: '요일',
                              border: OutlineInputBorder(),
                            ),
                            items: List.generate(7, (index) {
                              final dayOptions = provider.getDayOptions();
                              return DropdownMenuItem(
                                value: index,
                                child: Text(dayOptions[index]),
                              );
                            }),
                            onChanged: (value) {
                              setState(() {
                                _selectedDayOfWeek = value ?? 0;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    TextField(
                      controller: _regularHolidayDescController,
                      decoration: const InputDecoration(
                        labelText: '설명',
                        hintText: '정기휴무일에 대한 설명을 입력하세요',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _addRegularHoliday(provider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('정기휴무일 추가'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 정기휴무일 목록
              if (provider.operatingHours.regularHolidays.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '설정된 정기휴무일',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...provider.operatingHours.regularHolidays.asMap().entries.map((entry) {
                        final index = entry.key;
                        final holiday = entry.value;
                        return _buildRegularHolidayItem(provider, holiday, index);
                      }),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRegularHolidayItem(
    StoreInfoProvider provider,
    RegularHoliday holiday,
    int index,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.event_busy, color: Colors.red[600], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '매월 ${holiday.weekName} ${holiday.dayName}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.red[700],
                  ),
                ),
                if (holiday.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    holiday.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red[600],
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: () => _removeRegularHoliday(provider, index),
            icon: Icon(Icons.delete_outline, color: Colors.red[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildTemporaryHolidayTab() {
    return Consumer<StoreInfoProvider>(
      builder: (context, provider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 임시휴무일 설정 폼
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '임시휴무일 설정',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // 라디오 버튼 옵션들
                    _buildHolidayOption(
                      title: '오늘 휴무',
                      subtitle: '${DateTime.now().year}년 ${DateTime.now().month}월 ${DateTime.now().day}일',
                      value: 0,
                      groupValue: _selectedHolidayType,
                      onChanged: (value) {
                        setState(() {
                          _selectedHolidayType = value!;
                        });
                      },
                    ),
                    
                    const SizedBox(height: 12),
                    
                    _buildHolidayOption(
                      title: '내일 휴무',
                      subtitle: '${DateTime.now().add(const Duration(days: 1)).year}년 ${DateTime.now().add(const Duration(days: 1)).month}월 ${DateTime.now().add(const Duration(days: 1)).day}일',
                      value: 1,
                      groupValue: _selectedHolidayType,
                      onChanged: (value) {
                        setState(() {
                          _selectedHolidayType = value!;
                        });
                      },
                    ),
                    
                    const SizedBox(height: 12),
                    
                    _buildHolidayOption(
                      title: '날짜 선택',
                      subtitle: _selectedHolidayType == 2 
                          ? '${_selectedStartDate.year}년 ${_selectedStartDate.month}월 ${_selectedStartDate.day}일${_selectedStartDate != _selectedEndDate ? ' ~ ${_selectedEndDate.year}년 ${_selectedEndDate.month}월 ${_selectedEndDate.day}일' : ''}'
                          : '시작일과 종료일을 선택하세요',
                      value: 2,
                      groupValue: _selectedHolidayType,
                      onChanged: (value) {
                        setState(() {
                          _selectedHolidayType = value!;
                        });
                        if (value == 2) {
                          _showDateRangeBottomSheet(context);
                        }
                      },
                      isCustom: true,
                      onTap: _selectedHolidayType == 2 
                          ? () => _showDateRangeBottomSheet(context)
                          : null,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // 설명 입력
                    TextField(
                      controller: _tempHolidayDescController,
                      decoration: InputDecoration(
                        labelText: '휴무 사유 (선택)',
                        hintText: '휴무 사유를 입력하세요',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                      maxLines: 2,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // 저장하기 버튼
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => _saveTemporaryHoliday(provider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange[600],
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          '저장하기',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 설정된 임시휴무일 목록
              if (provider.operatingHours.temporaryHolidays.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.event_busy, color: Colors.orange[600], size: 24),
                          const SizedBox(width: 8),
                          const Text(
                            '설정된 임시휴무일',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...provider.operatingHours.temporaryHolidays.asMap().entries.map((entry) {
                        final index = entry.key;
                        final holiday = entry.value;
                        return _buildTemporaryHolidayItem(provider, holiday, index);
                      }),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // 라디오 버튼 옵션 위젯
  Widget _buildHolidayOption({
    required String title,
    required String subtitle,
    required int value,
    required int groupValue,
    required Function(int?) onChanged,
    bool isCustom = false,
    VoidCallback? onTap,
  }) {
    final isSelected = value == groupValue;
    
    return GestureDetector(
      onTap: isCustom && isSelected && onTap != null 
          ? onTap 
          : () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange[50] : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.orange[400]! : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Radio<int>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              activeColor: Colors.orange[600],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.orange[700] : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: isSelected ? Colors.orange[600] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isCustom && isSelected) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.edit_calendar,
                color: Colors.orange[600],
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTemporaryHolidayItem(
    StoreInfoProvider provider,
    TemporaryHoliday holiday,
    int index,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.event_busy, color: Colors.orange[600], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${holiday.date.year}년 ${holiday.date.month}월 ${holiday.date.day}일',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.orange[700],
                  ),
                ),
                if (holiday.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    holiday.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange[600],
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: () => _removeTemporaryHoliday(provider, index),
            icon: Icon(Icons.delete_outline, color: Colors.orange[600]),
          ),
        ],
      ),
    );
  }

  // === 이벤트 핸들러 메서드들 ===

  void _addRegularHoliday(StoreInfoProvider provider) {
    final description = _regularHolidayDescController.text.trim();
    if (description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('설명을 입력하세요')),
      );
      return;
    }
    
    provider.addRegularHoliday(_selectedWeekOfMonth, _selectedDayOfWeek, description);
    _regularHolidayDescController.clear();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('정기휴무일이 추가되었습니다'),
        backgroundColor: Colors.green[600],
      ),
    );
  }

  void _removeRegularHoliday(StoreInfoProvider provider, int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('정기휴무일 삭제'),
          content: const Text('이 정기휴무일을 삭제하시겠습니까?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () {
                provider.removeRegularHoliday(index);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('정기휴무일이 삭제되었습니다'),
                    backgroundColor: Colors.orange[600],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('삭제', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showDateRangeBottomSheet(BuildContext context) {
    DateTime tempStartDate = _selectedStartDate;
    DateTime tempEndDate = _selectedEndDate;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setBottomSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 상단 드래그 핸들
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // 제목
                    const Text(
                      '휴무 기간 선택',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // 시작일 선택
                    _buildDateSelector(
                      label: '시작일',
                      date: tempStartDate,
                      onTap: () async {
                        final selectedDate = await showDatePicker(
                          context: context,
                          initialDate: tempStartDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                          locale: const Locale('ko', 'KR'),
                        );
                        if (selectedDate != null) {
                          setBottomSheetState(() {
                            tempStartDate = selectedDate;
                            // 시작일이 종료일보다 늦으면 종료일을 시작일로 설정
                            if (tempStartDate.isAfter(tempEndDate)) {
                              tempEndDate = tempStartDate;
                            }
                          });
                        }
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // 종료일 선택
                    _buildDateSelector(
                      label: '종료일',
                      date: tempEndDate,
                      onTap: () async {
                        final selectedDate = await showDatePicker(
                          context: context,
                          initialDate: tempEndDate.isBefore(tempStartDate) ? tempStartDate : tempEndDate,
                          firstDate: tempStartDate,
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                          locale: const Locale('ko', 'KR'),
                        );
                        if (selectedDate != null) {
                          setBottomSheetState(() {
                            tempEndDate = selectedDate;
                          });
                        }
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // 버튼들
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.grey[300]!),
                              ),
                            ),
                            child: const Text(
                              '취소',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _selectedStartDate = tempStartDate;
                                _selectedEndDate = tempEndDate;
                              });
                              Navigator.of(context).pop();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange[600],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              '확인',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  
  Widget _buildDateSelector({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey[50],
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: Colors.orange[600], size: 20),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${date.year}년 ${date.month}월 ${date.day}일',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Icon(Icons.keyboard_arrow_right, color: Colors.grey[600]),
          ],
        ),
      ),
    );
  }

  void _saveTemporaryHoliday(StoreInfoProvider provider) {
    final description = _tempHolidayDescController.text.trim();
    
    // 선택된 휴무 타입에 따라 처리
    List<DateTime> holidayDates = [];
    String holidayDescription = '';
    
    switch (_selectedHolidayType) {
      case 0: // 오늘 휴무
        holidayDates.add(DateTime.now());
        holidayDescription = description.isEmpty ? '오늘 임시휴무' : description;
        break;
      case 1: // 내일 휴무
        holidayDates.add(DateTime.now().add(const Duration(days: 1)));
        holidayDescription = description.isEmpty ? '내일 임시휴무' : description;
        break;
      case 2: // 날짜 선택
        // 시작일부터 종료일까지 모든 날짜 추가
        DateTime currentDate = _selectedStartDate;
        while (!currentDate.isAfter(_selectedEndDate)) {
          holidayDates.add(currentDate);
          currentDate = currentDate.add(const Duration(days: 1));
        }
        
        if (_selectedStartDate == _selectedEndDate) {
          holidayDescription = description.isEmpty 
              ? '${_selectedStartDate.month}월 ${_selectedStartDate.day}일 임시휴무' 
              : description;
        } else {
          holidayDescription = description.isEmpty 
              ? '${_selectedStartDate.month}월 ${_selectedStartDate.day}일 ~ ${_selectedEndDate.month}월 ${_selectedEndDate.day}일 임시휴무'
              : description;
        }
        break;
    }
    
    // 각 날짜에 대해 임시휴무 추가
    for (final date in holidayDates) {
      provider.addTemporaryHoliday(date, holidayDescription);
    }
    
    // 입력 필드 초기화
    _tempHolidayDescController.clear();
    
    // 성공 메시지
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          holidayDates.length == 1 
              ? '임시휴무일이 추가되었습니다'
              : '임시휴무일 ${holidayDates.length}일이 추가되었습니다'
        ),
        backgroundColor: Colors.orange[600],
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _removeTemporaryHoliday(StoreInfoProvider provider, int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('임시휴무일 삭제'),
          content: const Text('이 임시휴무일을 삭제하시겠습니까?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () {
                provider.removeTemporaryHoliday(index);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('임시휴무일이 삭제되었습니다'),
                    backgroundColor: Colors.orange[600],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('삭제', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _saveOperatingHours(BuildContext context, StoreInfoProvider provider) async {
    try {
      await provider.saveOperatingHours();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('영업시간이 저장되었습니다'),
            backgroundColor: Colors.green[600],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('저장 중 오류가 발생했습니다: $e'),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    }
  }
}
