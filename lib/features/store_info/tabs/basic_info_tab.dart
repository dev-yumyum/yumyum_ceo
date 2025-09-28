import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/store_info.dart';
import '../providers/store_info_provider.dart';

class BasicInfoTab extends StatefulWidget {
  const BasicInfoTab({super.key});

  @override
  State<BasicInfoTab> createState() => _BasicInfoTabState();
}

class _BasicInfoTabState extends State<BasicInfoTab> {
  final _formKey = GlobalKey<FormState>();
  final _storeNameController = TextEditingController();
  final _storeDescriptionController = TextEditingController();
  final _announcementController = TextEditingController();
  final _originInfoController = TextEditingController();
  final _allergyInfoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeControllers();
    });
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _storeDescriptionController.dispose();
    _announcementController.dispose();
    _originInfoController.dispose();
    _allergyInfoController.dispose();
    super.dispose();
  }

  void _initializeControllers() {
    final storeInfo = Provider.of<StoreInfoProvider>(context, listen: false).storeInfo;
    _storeNameController.text = storeInfo.basicInfo.storeName;
    _storeDescriptionController.text = storeInfo.basicInfo.storeDescription;
    _announcementController.text = storeInfo.basicInfo.announcement;
    _originInfoController.text = storeInfo.basicInfo.originInfo;
    _allergyInfoController.text = storeInfo.basicInfo.allergyInfo;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoreInfoProvider>(
      builder: (context, storeInfoProvider, child) {
        final basicInfo = storeInfoProvider.storeInfo.basicInfo;
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 관리자 정보
                _buildAdminInfoSection(basicInfo.adminInfo, storeInfoProvider),
                
                const SizedBox(height: 24),
                
                // 매장 소개
                _buildStoreIntroSection(),
                
                const SizedBox(height: 24),
                
                // 공지사항
                _buildAnnouncementSection(),
                
                const SizedBox(height: 24),
                
                // 카테고리
                _buildCategorySection(basicInfo),
                
                const SizedBox(height: 24),
                
                // 원산지 표기
                _buildOriginInfoSection(),
                
                const SizedBox(height: 24),
                
                // 알레르기 유발 정보
                _buildAllergyInfoSection(),
                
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

  Widget _buildAdminInfoSection(AdminInfo adminInfo, StoreInfoProvider provider) {
    return _buildSectionCard(
      title: '관리자 정보',
      icon: Icons.person,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '관리자 이름',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      adminInfo.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '연락처',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      adminInfo.phoneNumber,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () => _showAdminInfoEditDialog(adminInfo, provider),
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('변경'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                    '관리자 정보 수정 시 휴대폰 본인인증이 필요합니다.',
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

  Widget _buildStoreIntroSection() {
    return _buildSectionCard(
      title: '매장 소개',
      icon: Icons.store,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _storeNameController,
            enabled: false,
            decoration: const InputDecoration(
              labelText: '매장명',
              hintText: '얌얌식당 (변경 불가)',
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
          TextFormField(
            controller: _storeDescriptionController,
            decoration: const InputDecoration(
              labelText: '매장 소개글',
              hintText: '매장을 소개하는 글을 작성해주세요 (최대 500자)',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.all(12),
            ),
            maxLines: 4,
            maxLength: 500,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '매장 소개글을 입력해주세요';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAnnouncementSection() {
    return _buildSectionCard(
      title: '공지사항',
      icon: Icons.campaign,
      child: TextFormField(
        controller: _announcementController,
        decoration: const InputDecoration(
          labelText: '공지사항',
          hintText: '고객에게 알릴 공지사항을 작성해주세요 (최대 500자)',
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.all(12),
        ),
        maxLines: 3,
        maxLength: 500,
      ),
    );
  }

  Widget _buildCategorySection(BasicInfo basicInfo) {
    return _buildSectionCard(
      title: '카테고리',
      icon: Icons.category,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '카테고리',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      basicInfo.primaryCategory,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '추가 카테고리',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      basicInfo.additionalCategory ?? '설정 안함',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: basicInfo.additionalCategory != null 
                            ? Colors.black87 
                            : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.help_outline, color: Colors.amber[700], size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '카테고리 변경은 고객센터로 문의해 주세요.',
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

  Widget _buildOriginInfoSection() {
    return _buildSectionCard(
      title: '원산지 표기',
      icon: Icons.location_on,
      child: TextFormField(
        controller: _originInfoController,
        decoration: const InputDecoration(
          labelText: '원산지 정보',
          hintText: '주요 식재료의 원산지 정보를 입력해주세요\n예) 쌀: 국내산, 배추: 국내산',
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.all(12),
        ),
        maxLines: 4,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '원산지 정보를 입력해주세요';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildAllergyInfoSection() {
    return _buildSectionCard(
      title: '알레르기 유발 정보',
      icon: Icons.warning,
      child: TextFormField(
        controller: _allergyInfoController,
        decoration: const InputDecoration(
          labelText: '알레르기 유발 정보',
          hintText: '알레르기 유발 가능한 식재료 정보를 입력해주세요\n예) 대두, 밀가루 포함',
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.all(12),
        ),
        maxLines: 3,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '알레르기 유발 정보를 입력해주세요';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildSaveButton(StoreInfoProvider provider) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () => _saveBasicInfo(provider),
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

  void _saveBasicInfo(StoreInfoProvider provider) {
    if (_formKey.currentState!.validate()) {
      final updatedBasicInfo = provider.storeInfo.basicInfo.copyWith(
        storeName: _storeNameController.text.trim(),
        storeDescription: _storeDescriptionController.text.trim(),
        announcement: _announcementController.text.trim(),
        originInfo: _originInfoController.text.trim(),
        allergyInfo: _allergyInfoController.text.trim(),
      );

      provider.updateBasicInfo(updatedBasicInfo);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('기본 정보가 저장되었습니다.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _showAdminInfoEditDialog(AdminInfo adminInfo, StoreInfoProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AdminInfoEditDialog(
          adminInfo: adminInfo,
          onSave: (updatedAdminInfo) {
            provider.updateAdminInfo(updatedAdminInfo);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('관리자 정보가 변경되었습니다.'),
                backgroundColor: Colors.green,
              ),
            );
          },
        );
      },
    );
  }
}

class AdminInfoEditDialog extends StatefulWidget {
  final AdminInfo adminInfo;
  final Function(AdminInfo) onSave;

  const AdminInfoEditDialog({
    super.key,
    required this.adminInfo,
    required this.onSave,
  });

  @override
  State<AdminInfoEditDialog> createState() => _AdminInfoEditDialogState();
}

class _AdminInfoEditDialogState extends State<AdminInfoEditDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _verificationCodeController = TextEditingController();
  
  bool _isVerificationSent = false;
  bool _isVerified = false;
  bool _isLoading = false;
  String? _verificationCode;
  int _secondsRemaining = 180; // 3분
  
  @override
  void initState() {
    super.initState();
    _nameController.text = widget.adminInfo.name;
    _phoneController.text = widget.adminInfo.phoneNumber;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _verificationCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: const Row(
        children: [
          Icon(Icons.person, color: Colors.orange, size: 24),
          SizedBox(width: 12),
          Text('관리자 정보 수정'),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '관리자 이름',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(12),
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: '휴대폰 번호',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.all(12),
                    ),
                    keyboardType: TextInputType.phone,
                    enabled: !_isVerified,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isVerified ? null : _sendVerificationCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isVerified ? Colors.green : Colors.orange,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          _isVerified ? '인증완료' : '인증번호',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ],
            ),
            
            if (_isVerificationSent && !_isVerified) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _verificationCodeController,
                      decoration: InputDecoration(
                        labelText: '인증번호',
                        hintText: '6자리 인증번호 입력',
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.all(12),
                        suffixText: '${_secondsRemaining}초',
                        suffixStyle: TextStyle(color: Colors.red[600]),
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _verifyCode,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    ),
                    child: const Text(
                      '확인',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '인증번호가 전송되었습니다. (개발용: 123456)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
            
            if (_isVerified) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green[600], size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      '휴대폰 인증이 완료되었습니다.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
        ElevatedButton(
          onPressed: _isVerified ? _saveAdminInfo : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            '저장',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Future<void> _sendVerificationCode() async {
    if (_phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('휴대폰 번호를 입력해주세요.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final provider = Provider.of<StoreInfoProvider>(context, listen: false);
      _verificationCode = await provider.requestPhoneVerification(_phoneController.text.trim());
      
      setState(() {
        _isVerificationSent = true;
        _isLoading = false;
      });
      
      // 타이머 시작
      _startCountdown();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('인증번호 전송에 실패했습니다.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _startCountdown() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _secondsRemaining > 0 && !_isVerified) {
        setState(() {
          _secondsRemaining--;
        });
        _startCountdown();
      }
    });
  }

  Future<void> _verifyCode() async {
    if (_verificationCodeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('인증번호를 입력해주세요.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final provider = Provider.of<StoreInfoProvider>(context, listen: false);
      final isValid = await provider.verifyPhoneCode(
        _phoneController.text.trim(),
        _verificationCodeController.text.trim(),
        _verificationCode!,
      );
      
      if (isValid) {
        setState(() {
          _isVerified = true;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('휴대폰 인증이 완료되었습니다.'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('인증번호가 일치하지 않습니다.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('인증 확인에 실패했습니다.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _saveAdminInfo() {
    final updatedAdminInfo = AdminInfo(
      name: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
    );
    
    widget.onSave(updatedAdminInfo);
    Navigator.of(context).pop();
  }
}
