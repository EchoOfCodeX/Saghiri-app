import 'package:flutter/material.dart';
import 'package:babycare/core/api_client.dart';
import 'package:babycare/models/baby_model.dart';

///هذا يحمل بيانات الطفل و يخليها متاحة
/// في جميع انحاء التطبيق و وين تحتاجها الصفحات
class BabyInfoProvider with ChangeNotifier {
  BabyModel? _baby;
  bool isLoading = false;
  String? errorMessage;

  // Getters
  BabyModel? get baby => _baby;
  int? get babyId => _baby?.id;
  String get childName => _baby?.firstName ?? '';
  String get childLastName => _baby?.lastName ?? '';
  String get gender => _baby?.gender ?? '';
  int get ageInMonths => _baby?.ageInMonths ?? 0;

  /// جلب بيانات الطفل من السيرفر عن طريق parentId في تسجل الدخول
  /// و في تسجيل الخروج تمسح البيانات من الذاكرة
  Future<void> fetchBabyByParentId(int parentId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    // قراءة البيانات كobject
    try {
      final response = await ApiClient.get('/babies/parent/$parentId');
      final List data = response.data['data'];
      if (data.isNotEmpty) {
        _baby = BabyModel.fromJson(response.data['data']);
      }
    } catch (e) {
      errorMessage = ' can not get baby data';
    }

    isLoading = false;
    notifyListeners();
  }

  // تحديث بيانات الطفل بعد التسجيل مباشرة
  void setBaby(BabyModel baby) {
    _baby = baby;
    notifyListeners();
  }

  // مسح البيانات عند تسجيل الخروج
  void clear() {
    _baby = null;
    notifyListeners();
  }

  // تحديث الاسم محلياً
  void updateChildName(String newName) {
    if (_baby == null) return;
    _baby = BabyModel(
      id: _baby!.id,
      firstName: newName,
      lastName: _baby!.lastName,
      gender: _baby!.gender,
      birthDate: _baby!.birthDate,
      parentId: _baby!.parentId,
      ageInMonths: _baby!.ageInMonths,
    );
    notifyListeners();
  }

  void updateChildLastName(String newLastName) {
    if (_baby == null) return;
    _baby = BabyModel(
      id: _baby!.id,
      firstName: _baby!.firstName,
      lastName: newLastName,
      gender: _baby!.gender,
      birthDate: _baby!.birthDate,
      parentId: _baby!.parentId,
      ageInMonths: _baby!.ageInMonths,
    );
    notifyListeners();
  }

  void updateGender(String newGender) {
    if (_baby == null) return;
    _baby = BabyModel(
      id: _baby!.id,
      firstName: _baby!.firstName,
      lastName: _baby!.lastName,
      gender: newGender,
      birthDate: _baby!.birthDate,
      parentId: _baby!.parentId,
      ageInMonths: _baby!.ageInMonths,
    );
    notifyListeners();
  }

  void updateAgeInMonths(int newAge) {
    if (_baby == null) return;
    _baby = BabyModel(
      id: _baby!.id,
      firstName: _baby!.firstName,
      lastName: _baby!.lastName,
      gender: _baby!.gender,
      birthDate: _baby!.birthDate,
      parentId: _baby!.parentId,
      ageInMonths: newAge,
    );
    notifyListeners();
  }
}
