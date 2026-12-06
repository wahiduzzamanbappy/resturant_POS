class Bill {
  Bill(this.subtotal, int discount, this.vatBps)
      : discount = discount.clamp(0, subtotal).toInt();
  final int subtotal, discount, vatBps;
  int get vat => ((subtotal - discount) * vatBps + 5000) ~/ 10000;
  int get total => subtotal - discount + vat;
}
