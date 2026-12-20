String rupiah(num angka) {
  final nilai = angka.round().toString();
  final hasil = StringBuffer();

  for (int i = 0; i < nilai.length; i++) {
    if (i > 0 && (nilai.length - i) % 3 == 0) {
      hasil.write('.');
    }
    hasil.write(nilai[i]);
  }

  return 'Rp${hasil.toString()}';
}

String formatBerat(num berat) {
  if (berat % 1 == 0) {
    return berat.toInt().toString();
  }
  return berat.toStringAsFixed(2);
}