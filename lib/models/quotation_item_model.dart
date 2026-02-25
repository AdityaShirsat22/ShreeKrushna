class QuotationItem {
  final int srNo;
  final String description;
  final int days;
  final double rate;

  QuotationItem({
    required this.srNo,
    required this.description,
    required this.days,
    required this.rate,
  });

  double get total => days * rate;
}
