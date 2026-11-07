import 'package:freezed_annotation/freezed_annotation.dart';

part 'load_state.freezed.dart';

/// Estado de uma leitura assíncrona: carregando, com dados ou com erro.
@freezed
sealed class LoadState<T> with _$LoadState<T> {
  const factory LoadState.loading() = LoadStateLoading<T>;
  const factory LoadState.data(T value) = LoadStateData<T>;
  const factory LoadState.error(Object error) = LoadStateError<T>;
}
