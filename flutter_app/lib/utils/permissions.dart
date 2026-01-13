import '../providers/auth_provider.dart';
import '../utils/constants.dart';

class AppPermissions {
  final AuthProvider authProvider;

  AppPermissions(this.authProvider);

  String? get role => authProvider.userRole;

  // Timetable Permissions
  bool get canManageTimetable => role == AppConstants.roleFaculty || role == AppConstants.roleAdmin;
  bool get canViewGlobalTimetable => role == AppConstants.roleAdmin;
  
  // Events Permissions
  bool get canManageEvents => role == AppConstants.roleAdmin;
  
  // Knowledge Base Permissions
  bool get canManageKB => role == AppConstants.roleFaculty || role == AppConstants.roleAdmin;
  
  // Admin Features
  bool get isAdmin => role == AppConstants.roleAdmin;
  bool get isFaculty => role == AppConstants.roleFaculty;
  bool get isStudent => role == AppConstants.roleStudent;

  // For data filtering
  String? get department => authProvider.user?.department;
  String? get year => authProvider.user?.year;
  String? get section => authProvider.user?.section;
}
