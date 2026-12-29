/// R-BO-02: only `app_metadata.role` of `admin` counts as an Admin.
bool isAdminRole(Map<String, dynamic> appMetadata) {
  return appMetadata['role'] == 'admin';
}
