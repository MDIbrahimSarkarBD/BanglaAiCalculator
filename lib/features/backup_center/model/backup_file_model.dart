class BackupFileModel {
  final int? id;
  final int? backupId;
  final String fileName;
  final String filePath;
  final String createdAt;

  BackupFileModel({
    this.id,
    this.backupId,
    required this.fileName,
    required this.filePath,
    required this.createdAt,
  });

  Map<String, dynamic> backupFileToMap() {
    return {
      'id': id,
      'backupID': backupId,
      'fileName': fileName,
      'filePath': filePath,
      'createdAt': createdAt,
    };
  }

  factory BackupFileModel.fromMap(Map<String, dynamic> map) {
    return BackupFileModel(
      id: map['id'],
      backupId: map['backupID'],
      fileName: map['fileName'],
      filePath: map['filePath'],
      createdAt: map['createdAt'],
    );
  }
}
