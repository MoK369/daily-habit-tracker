import 'package:claude_code/core/base/presentation/base_state.dart';
import 'package:claude_code/core/errors/app_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const failure = CacheFailure();

  test('defaults to initial with no data or failure', () {
    const state = BaseState<int>();

    expect(state.status, BaseStatus.initial);
    expect(state.data, isNull);
    expect(state.failure, isNull);
  });

  group('copyWith', () {
    const state = BaseState<int>(
      status: BaseStatus.failure,
      data: 1,
      failure: failure,
    );

    test('keeps omitted fields', () {
      expect(state.copyWith(), state);
    });

    test('sets passed fields', () {
      final next = state.copyWith(status: BaseStatus.success, data: 2);

      expect(next.status, BaseStatus.success);
      expect(next.data, 2);
      expect(next.failure, failure);
    });

    test('clears data and failure passed as null', () {
      final next = state.copyWith(data: null, failure: null);

      expect(next.data, isNull);
      expect(next.failure, isNull);
    });

    test('keeps status when passed null', () {
      expect(state.copyWith(status: null).status, BaseStatus.failure);
    });
  });

  test('compares by value', () {
    const a = BaseState<int>(status: BaseStatus.success, data: 1);

    expect(a, const BaseState<int>(status: BaseStatus.success, data: 1));
    expect(a, isNot(const BaseState<int>(status: BaseStatus.loading, data: 1)));
    expect(a, isNot(const BaseState<int>(status: BaseStatus.success, data: 2)));
  });

  test('status getters match status', () {
    expect(const BaseState<int>().isInitial, isTrue);
    expect(const BaseState<int>(status: BaseStatus.loading).isLoading, isTrue);
    expect(const BaseState<int>(status: BaseStatus.success).isSuccess, isTrue);
    expect(const BaseState<int>(status: BaseStatus.failure).isFailure, isTrue);
  });
}
