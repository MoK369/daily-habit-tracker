import 'package:equatable/equatable.dart';

import '../../errors/app_failure.dart';

enum BaseStatus { initial, loading, success, failure }

/// Status of one cubit action. A cubit state holds one field per action, or
/// one shared by several actions, so each can be selected and rebuilt alone.
final class BaseState<T> extends Equatable {
  final BaseStatus status;
  final T? data;
  final AppFailure? failure;

  const BaseState({this.status = BaseStatus.initial, this.data, this.failure});

  bool get isInitial => status == BaseStatus.initial;
  bool get isLoading => status == BaseStatus.loading;
  bool get isSuccess => status == BaseStatus.success;
  bool get isFailure => status == BaseStatus.failure;

  BaseStateCopyWith<T> get copyWith => _BaseStateCopyWith<T>(this);

  @override
  List<Object?> get props => [status, data, failure];
}

/// Typed `copyWith` signature: an omitted argument keeps the current value,
/// an explicit `null` clears `data` / `failure`.
abstract interface class BaseStateCopyWith<T> {
  BaseState<T> call({BaseStatus? status, T? data, AppFailure? failure});
}

// Sentinel telling "omitted" apart from an explicit null, as freezed does.
const Object _unset = Object();

final class _BaseStateCopyWith<T> implements BaseStateCopyWith<T> {
  final BaseState<T> _state;

  const _BaseStateCopyWith(this._state);

  @override
  BaseState<T> call({
    Object? status = _unset,
    Object? data = _unset,
    Object? failure = _unset,
  }) => BaseState<T>(
    status: status is BaseStatus ? status : _state.status,
    data: identical(data, _unset) ? _state.data : data as T?,
    failure: identical(failure, _unset)
        ? _state.failure
        : failure as AppFailure?,
  );
}
