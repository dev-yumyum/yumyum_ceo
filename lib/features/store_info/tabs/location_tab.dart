import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/store_info.dart';
import '../providers/store_info_provider.dart';

class LocationTab extends StatefulWidget {
  const LocationTab({super.key});

  @override
  State<LocationTab> createState() => _LocationTabState();
}

class _LocationTabState extends State<LocationTab> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _detailAddressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _findingTipsController = TextEditingController();
  final _parkingDetailsController = TextEditingController();

  ParkingAvailability _selectedParkingAvailability = ParkingAvailability.unavailable;
  String? _selectedImageUrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeControllers();
    });
  }

  @override
  void dispose() {
    _addressController.dispose();
    _detailAddressController.dispose();
    _phoneController.dispose();
    _findingTipsController.dispose();
    _parkingDetailsController.dispose();
    super.dispose();
  }

  void _initializeControllers() {
    final locationInfo = Provider.of<StoreInfoProvider>(context, listen: false).storeInfo.locationInfo;
    _addressController.text = locationInfo.address;
    _detailAddressController.text = locationInfo.detailAddress;
    _phoneController.text = locationInfo.phoneNumber;
    _findingTipsController.text = locationInfo.findingTips;
    _parkingDetailsController.text = locationInfo.parkingDetails ?? '';
    _selectedParkingAvailability = locationInfo.parkingAvailability;
    _selectedImageUrl = locationInfo.findingTipsImageUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoreInfoProvider>(
      builder: (context, storeInfoProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 매장 주소
                _buildAddressSection(storeInfoProvider),
                
                const SizedBox(height: 24),
                
                // 매장 연락처
                _buildPhoneSection(),
                
                const SizedBox(height: 24),
                
                // 매장찾기 팁
                _buildFindingTipsSection(),
                
                const SizedBox(height: 24),
                
                // 주차 정보
                _buildParkingSection(),
                
                const SizedBox(height: 24),
                
                // 저장 버튼
                _buildSaveButton(storeInfoProvider),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
    IconData? icon,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.orange, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildAddressSection(StoreInfoProvider provider) {
    return _buildSectionCard(
      title: '매장 주소',
      icon: Icons.location_on,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: '기본 주소',
                    hintText: '주소를 검색해주세요',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.all(12),
                  ),
                  readOnly: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '주소를 선택해주세요';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _showAddressSearchDialog(provider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                child: const Text(
                  '주소검색',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _detailAddressController,
            decoration: const InputDecoration(
              labelText: '상세 주소',
              hintText: '상세 주소를 입력해주세요 (동, 호수 등)',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.all(12),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '상세 주소를 입력해주세요';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneSection() {
    return _buildSectionCard(
      title: '매장 연락처',
      icon: Icons.phone,
      child: TextFormField(
        controller: _phoneController,
        enabled: false,
        decoration: const InputDecoration(
          labelText: '매장 전화번호',
          hintText: '변경 불가능한 고정값',
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.all(12),
          filled: true,
          fillColor: Color(0xFFF5F5F5),
        ),
        style: const TextStyle(
          color: Colors.black54,
        ),
      ),
    );
  }

  Widget _buildFindingTipsSection() {
    return _buildSectionCard(
      title: '매장찾기 팁',
      icon: Icons.map,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _findingTipsController,
            decoration: const InputDecoration(
              labelText: '찾아오시는 길',
              hintText: '고객이 매장을 쉽게 찾을 수 있는 팁을 작성해주세요',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.all(12),
            ),
            maxLines: 3,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '찾아오시는 길 정보를 입력해주세요';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          const Text(
            '참고 사진',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          if (_selectedImageUrl != null) ...[
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  _selectedImageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(Icons.error, color: Colors.grey),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _selectImage,
                  icon: const Icon(Icons.add_a_photo),
                  label: Text(_selectedImageUrl != null ? '사진 변경' : '사진 추가'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.orange),
                    foregroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (_selectedImageUrl != null) ...[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _selectedImageUrl = null;
                    });
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('삭제'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildParkingSection() {
    return _buildSectionCard(
      title: '주차 정보',
      icon: Icons.local_parking,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '주차 가능 여부',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          ...ParkingAvailability.values.map((availability) {
            return RadioListTile<ParkingAvailability>(
              contentPadding: EdgeInsets.zero,
              title: Text(availability.displayName),
              value: availability,
              groupValue: _selectedParkingAvailability,
              activeColor: Colors.orange,
              onChanged: (ParkingAvailability? value) {
                setState(() {
                  _selectedParkingAvailability = value!;
                  if (value == ParkingAvailability.unavailable) {
                    _parkingDetailsController.clear();
                  }
                });
              },
            );
          }).toList(),
          
          if (_selectedParkingAvailability == ParkingAvailability.available) ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _parkingDetailsController,
              decoration: const InputDecoration(
                labelText: '주차 상세 정보',
                hintText: '주차장 위치, 주차 요금 등 상세 정보를 입력해주세요',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(12),
              ),
              maxLines: 2,
              validator: (value) {
                if (_selectedParkingAvailability == ParkingAvailability.available &&
                    (value == null || value.isEmpty)) {
                  return '주차 상세 정보를 입력해주세요';
                }
                return null;
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSaveButton(StoreInfoProvider provider) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () => _saveLocationInfo(provider),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          '저장하기',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showAddressSearchDialog(StoreInfoProvider provider) {
    final searchController = TextEditingController();
    List<String> searchResults = [];
    bool isSearching = false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Row(
                children: [
                  Icon(Icons.search, color: Colors.orange, size: 24),
                  SizedBox(width: 12),
                  Text('주소 검색'),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: Column(
                  children: [
                    TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: '주소를 입력하세요',
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.all(12),
                        suffixIcon: IconButton(
                          onPressed: () async {
                            if (searchController.text.trim().isNotEmpty) {
                              setState(() {
                                isSearching = true;
                              });
                              
                              final results = await provider.searchAddress(searchController.text.trim());
                              
                              setState(() {
                                searchResults = results;
                                isSearching = false;
                              });
                            }
                          },
                          icon: const Icon(Icons.search),
                        ),
                      ),
                      onSubmitted: (value) async {
                        if (value.trim().isNotEmpty) {
                          setState(() {
                            isSearching = true;
                          });
                          
                          final results = await provider.searchAddress(value.trim());
                          
                          setState(() {
                            searchResults = results;
                            isSearching = false;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: isSearching
                          ? const Center(
                              child: CircularProgressIndicator(),
                            )
                          : searchResults.isEmpty
                              ? const Center(
                                  child: Text(
                                    '주소를 검색해주세요',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: searchResults.length,
                                  itemBuilder: (context, index) {
                                    final address = searchResults[index];
                                    return ListTile(
                                      title: Text(address),
                                      onTap: () {
                                        _addressController.text = address;
                                        Navigator.of(context).pop();
                                      },
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    '취소',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _selectImage() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final urlController = TextEditingController();
        
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.add_a_photo, color: Colors.orange, size: 24),
              SizedBox(width: 12),
              Text('사진 추가'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: urlController,
                decoration: const InputDecoration(
                  labelText: '이미지 URL',
                  hintText: 'https://example.com/image.jpg',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '매장 외관이나 찾아오시는 길에 도움이 되는 사진을 추가해주세요.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                '취소',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (urlController.text.trim().isNotEmpty) {
                  setState(() {
                    _selectedImageUrl = urlController.text.trim();
                  });
                  Navigator.of(context).pop();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                '추가',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _saveLocationInfo(StoreInfoProvider provider) {
    if (_formKey.currentState!.validate()) {
      final updatedLocationInfo = LocationInfo(
        address: _addressController.text.trim(),
        detailAddress: _detailAddressController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        findingTips: _findingTipsController.text.trim(),
        findingTipsImageUrl: _selectedImageUrl,
        parkingAvailability: _selectedParkingAvailability,
        parkingDetails: _selectedParkingAvailability == ParkingAvailability.available
            ? _parkingDetailsController.text.trim()
            : null,
      );

      provider.updateLocationInfo(updatedLocationInfo);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('매장 위치 정보가 저장되었습니다.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
