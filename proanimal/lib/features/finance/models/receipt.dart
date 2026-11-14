import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'receipt.freezed.dart';

/// Comprovante pronto para gravar: PDF ou imagem já reduzida (ADR 0012).
@freezed
abstract class Receipt with _$Receipt {
  const factory Receipt({
    required String name,
    required String contentType,
    required Uint8List bytes,
  }) = _Receipt;
}
