class PdfDocumentItem {
  final String id;
  final String title;
  final String category; // e.g. "ملخصات", "كتب مرجعية", "أبحاث ومذكرات", "ملفاتي المرفوعة"
  final String fileSize;
  final DateTime dateAdded;
  final String? localFilePath;
  final String? downloadUrl;
  final String description;

  const PdfDocumentItem({
    required this.id,
    required this.title,
    required this.category,
    required this.fileSize,
    required this.dateAdded,
    this.localFilePath,
    this.downloadUrl,
    required this.description,
  });
}
