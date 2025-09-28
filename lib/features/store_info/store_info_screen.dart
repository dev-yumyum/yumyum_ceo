import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/store_info_provider.dart';
import 'tabs/basic_info_tab.dart';
import 'tabs/ingredients_tab.dart';
import 'tabs/location_tab.dart';
import 'tabs/business_info_tab.dart';

class StoreInfoScreen extends StatefulWidget {
  const StoreInfoScreen({super.key});

  @override
  State<StoreInfoScreen> createState() => _StoreInfoScreenState();
}

class _StoreInfoScreenState extends State<StoreInfoScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(int index) {
    if (index == 0) {
      // 기본정보 - 맨 위로
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else if (index == 1) {
      // 원산지표기 섹션으로 스크롤
      _scrollController.animateTo(
        600, // 원산지표기 섹션 위치 (BasicInfoTab 이후)
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else if (index == 2) {
      // 매장위치 섹션으로 스크롤
      _scrollController.animateTo(
        1000, // 매장위치 섹션 위치 (IngredientsTab 이후)
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else if (index == 3) {
      // 사업자정보 섹션으로 스크롤  
      _scrollController.animateTo(
        1600, // 사업자정보 섹션 위치 (LocationTab 이후)
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => StoreInfoProvider(),
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            '매장정보',
            style: TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          bottom: TabBar(
            controller: _tabController,
            labelColor: Colors.orange,
            unselectedLabelColor: Colors.grey[600],
            indicatorColor: Colors.orange,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.normal,
              fontSize: 14,
            ),
            onTap: (index) {
              if (index == 0) {
                // 기본정보 - 맨 위로
                _scrollToSection(0);
              } else if (index == 1) {
                // 원산지 - 기본정보 탭으로 이동 후 원산지표기 섹션으로 스크롤
                _tabController.animateTo(0);
                Future.delayed(const Duration(milliseconds: 100), () {
                  _scrollToSection(1);
                });
              } else if (index == 2) {
                // 매장위치 - 기본정보 탭으로 이동 후 매장위치 섹션으로 스크롤
                _tabController.animateTo(0);
                Future.delayed(const Duration(milliseconds: 100), () {
                  _scrollToSection(2);
                });
              } else if (index == 3) {
                // 사업자정보 - 기본정보 탭으로 이동 후 사업자정보 섹션으로 스크롤
                _tabController.animateTo(0);
                Future.delayed(const Duration(milliseconds: 100), () {
                  _scrollToSection(3);
                });
              }
            },
            tabs: const [
              Tab(text: '기본정보'),
              Tab(text: '원산지'),
              Tab(text: '매장위치'),
              Tab(text: '사업자정보'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            CombinedBasicInfoTab(scrollController: _scrollController),
            CombinedBasicInfoTab(scrollController: _scrollController), // 원산지 클릭 시 기본정보 탭으로 이동
            CombinedBasicInfoTab(scrollController: _scrollController), // 매장위치 클릭 시 기본정보 탭으로 이동
            CombinedBasicInfoTab(scrollController: _scrollController), // 사업자정보 클릭 시 기본정보 탭으로 이동
          ],
        ),
      ),
    );
  }
}

// 모든 기본정보를 합친 새로운 탭
class CombinedBasicInfoTab extends StatelessWidget {
  final ScrollController? scrollController;
  
  const CombinedBasicInfoTab({super.key, this.scrollController});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 기존 기본정보 탭 내용
          const BasicInfoTab(),
          
          const SizedBox(height: 32),
          
          // 원산지표기 섹션 헤더
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.eco,
                    color: Colors.green[700],
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '원산지표기',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
              ],
            ),
          ),
          
          // 원산지표기 정보 추가
          const IngredientsTab(),
          
          const SizedBox(height: 32),
          
          // 매장위치 섹션 헤더
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.location_on,
                    color: Colors.blue[700],
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '매장위치',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
              ],
            ),
          ),
          
          // 매장위치 정보 추가
          const LocationTab(),
          
          const SizedBox(height: 32),
          
          // 사업자정보 섹션 헤더
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.purple[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple[200]!),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.business,
                    color: Colors.purple[700],
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '사업자정보',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple[800],
                  ),
                ),
              ],
            ),
          ),
          
          // 사업자정보 추가
          const BusinessInfoTab(),
        ],
      ),
    );
  }
}
