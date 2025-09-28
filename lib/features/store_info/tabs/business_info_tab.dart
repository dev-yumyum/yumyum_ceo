import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/store_info.dart';
import '../providers/store_info_provider.dart';

class BusinessInfoTab extends StatefulWidget {
  const BusinessInfoTab({super.key});

  @override
  State<BusinessInfoTab> createState() => _BusinessInfoTabState();
}

class _BusinessInfoTabState extends State<BusinessInfoTab> {
  final _formKey = GlobalKey<FormState>();
  final _settlementBankController = TextEditingController();
  final _settlementAccountController = TextEditingController();
  final _settlementHolderController = TextEditingController();
  final _settlementBirthDateController = TextEditingController();

  BusinessType _selectedBusinessType = BusinessType.individual;
  String? _selectedBank;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeControllers();
    });
  }

  @override
  void dispose() {
    _settlementBankController.dispose();
    _settlementAccountController.dispose();
    _settlementHolderController.dispose();
    _settlementBirthDateController.dispose();
    super.dispose();
  }

  void _initializeControllers() {
    final businessInfo = Provider.of<StoreInfoProvider>(context, listen: false).storeInfo.businessInfo;
    _settlementBankController.text = businessInfo.settlementBankName;
    _settlementAccountController.text = businessInfo.settlementAccountNumber;
    _settlementHolderController.text = businessInfo.settlementAccountHolder;
    _settlementBirthDateController.text = businessInfo.settlementAccountHolderBirthDate;
    _selectedBusinessType = businessInfo.settlementBusinessType;
    _selectedBank = businessInfo.settlementBankName;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoreInfoProvider>(
      builder: (context, storeInfoProvider, child) {
        final businessInfo = storeInfoProvider.storeInfo.businessInfo;
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 등록된 사업자 정보
                _buildBusinessRegistrationSection(businessInfo),
                
                const SizedBox(height: 24),
                
                // 통장 정보
                _buildBankAccountSection(businessInfo),
                
                const SizedBox(height: 24),
                
                // 정산 계좌
                _buildSettlementAccountSection(storeInfoProvider),
                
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

  Widget _buildBusinessRegistrationSection(BusinessInfo businessInfo) {
    return _buildSectionCard(
      title: '사업자 등록 정보',
      icon: Icons.business,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('사업자번호', businessInfo.businessNumber),
          const SizedBox(height: 12),
          _buildInfoRow('상호명', businessInfo.businessName),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                '사업자등록증',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (businessInfo.businessRegistrationUrl != null)
                TextButton.icon(
                  onPressed: () => _showImageDialog(
                    '사업자등록증',
                    businessInfo.businessRegistrationUrl!,
                  ),
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text('보기'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.blue,
                  ),
                )
              else
                const Text(
                  '첨부된 파일 없음',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBankAccountSection(BusinessInfo businessInfo) {
    return _buildSectionCard(
      title: '통장 정보',
      icon: Icons.account_balance,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('계좌번호', businessInfo.bankAccountNumber),
          const SizedBox(height: 12),
          _buildInfoRow('예금주명', businessInfo.accountHolderName),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                '통장사본',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (businessInfo.bankBookUrl != null)
                TextButton.icon(
                  onPressed: () => _showImageDialog(
                    '통장사본',
                    businessInfo.bankBookUrl!,
                  ),
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text('보기'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.blue,
                  ),
                )
              else
                const Text(
                  '첨부된 파일 없음',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettlementAccountSection(StoreInfoProvider provider) {
    final bankList = provider.getBankList();
    
    return _buildSectionCard(
      title: '정산 계좌',
      icon: Icons.account_balance_wallet,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 은행명 선택
          DropdownButtonFormField<String>(
            value: _selectedBank,
            decoration: const InputDecoration(
              labelText: '은행명',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.all(12),
            ),
            items: bankList.map((bank) {
              return DropdownMenuItem<String>(
                value: bank,
                child: Text(bank),
              );
            }).toList(),
            onChanged: (String? value) {
              setState(() {
                _selectedBank = value;
                _settlementBankController.text = value ?? '';
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '은행을 선택해주세요';
              }
              return null;
            },
          ),
          
          const SizedBox(height: 16),
          
          // 개인/법인 선택
          const Text(
            '구분',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: BusinessType.values.map((type) {
              return Expanded(
                child: RadioListTile<BusinessType>(
                  contentPadding: EdgeInsets.zero,
                  title: Text(type.displayName),
                  value: type,
                  groupValue: _selectedBusinessType,
                  activeColor: Colors.orange,
                  onChanged: (BusinessType? value) {
                    setState(() {
                      _selectedBusinessType = value!;
                    });
                  },
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 16),
          
          // 계좌번호
          TextFormField(
            controller: _settlementAccountController,
            enabled: false,
            decoration: const InputDecoration(
              labelText: '계좌번호',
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
          
          const SizedBox(height: 16),
          
          // 예금주
          TextFormField(
            controller: _settlementHolderController,
            enabled: false,
            decoration: const InputDecoration(
              labelText: '예금주',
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
          
          const SizedBox(height: 16),
          
          // 생년월일
          TextFormField(
            controller: _settlementBirthDateController,
            decoration: const InputDecoration(
              labelText: '생년월일',
              hintText: 'YYYY-MM-DD 형식으로 입력해주세요',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.all(12),
            ),
            keyboardType: TextInputType.datetime,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '생년월일을 입력해주세요';
              }
              
              // 간단한 날짜 형식 검증
              final RegExp dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
              if (!dateRegex.hasMatch(value)) {
                return 'YYYY-MM-DD 형식으로 입력해주세요';
              }
              
              return null;
            },
            onTap: () => _selectBirthDate(),
            readOnly: true,
          ),
          
          const SizedBox(height: 16),
          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[600], size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '정산 계좌는 매주 수요일에 자동으로 정산됩니다.\n계좌 정보가 정확한지 확인해주세요.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(StoreInfoProvider provider) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () => _saveBusinessInfo(provider),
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

  void _showImageDialog(String title, String imageUrl) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.document_scanner, color: Colors.orange, size: 24),
                    const SizedBox(width: 12),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Container(
                height: 300,
                width: double.maxFinite,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error, size: 48, color: Colors.grey),
                            SizedBox(height: 8),
                            Text(
                              '이미지를 불러올 수 없습니다',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _selectBirthDate() {
    showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 30)), // 30년 전
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    ).then((selectedDate) {
      if (selectedDate != null) {
        setState(() {
          _settlementBirthDateController.text =
              '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
        });
      }
    });
  }

  void _saveBusinessInfo(StoreInfoProvider provider) {
    if (_formKey.currentState!.validate()) {
      final updatedBusinessInfo = provider.storeInfo.businessInfo.copyWith(
        settlementBankName: _settlementBankController.text.trim(),
        settlementBusinessType: _selectedBusinessType,
        settlementAccountNumber: _settlementAccountController.text.trim(),
        settlementAccountHolder: _settlementHolderController.text.trim(),
        settlementAccountHolderBirthDate: _settlementBirthDateController.text.trim(),
      );

      provider.updateBusinessInfo(updatedBusinessInfo);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('사업자 정보가 저장되었습니다.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
