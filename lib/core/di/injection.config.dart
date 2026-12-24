// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:claude_code/core/di/core_module.dart' as _i242;
import 'package:claude_code/core/di/error_handler_module.dart' as _i818;
import 'package:claude_code/core/errors/error_handler.dart' as _i1026;
import 'package:claude_code/core/errors/exception_mapper.dart' as _i727;
import 'package:claude_code/core/errors/mappers/app_exception_mapper.dart'
    as _i701;
import 'package:claude_code/core/errors/mappers/hive_exception_mapper.dart'
    as _i565;
import 'package:claude_code/core/l10n/locale_manager.dart' as _i754;
import 'package:claude_code/core/secure_storage/secure_storage_module.dart'
    as _i253;
import 'package:claude_code/core/secure_storage/secure_storage_service.dart'
    as _i559;
import 'package:claude_code/core/secure_storage/secure_storage_service_impl.dart'
    as _i694;
import 'package:claude_code/core/theme/theme_manager.dart' as _i633;
import 'package:claude_code/features/habits/data/datasources/habits_local_datasource.dart'
    as _i1014;
import 'package:claude_code/features/habits/data/datasources/habits_local_datasource_impl.dart'
    as _i766;
import 'package:claude_code/features/habits/data/hive/habits_box.dart' as _i691;
import 'package:claude_code/features/habits/data/repositories/habits_repository_impl.dart'
    as _i78;
import 'package:claude_code/features/habits/domain/repositories/habits_repository.dart'
    as _i218;
import 'package:claude_code/features/habits/domain/usecases/add_habit_usecase.dart'
    as _i181;
import 'package:claude_code/features/habits/presentation/add_habit/cubit/add_habit_cubit.dart'
    as _i188;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:uuid/uuid.dart' as _i706;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    this.enableRegisteringMultipleInstancesOfOneType();
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final coreModule = _$CoreModule();
    final errorHandlerModule = _$ErrorHandlerModule();
    final secureStorageModule = _$SecureStorageModule();
    gh.lazySingleton<_i706.Uuid>(() => coreModule.uuid);
    gh.lazySingleton<_i1026.ErrorHandler>(
      () => errorHandlerModule.errorHandler,
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => secureStorageModule.secureStorage,
    );
    gh.lazySingleton<_i691.HabitsBox>(() => _i691.HabitsBox());
    gh.factory<_i727.ExceptionMapper>(() => _i701.AppExceptionMapper());
    gh.factory<_i727.ExceptionMapper>(() => _i565.HiveExceptionMapper());
    gh.lazySingleton<_i559.SecureStorageService>(
      () => _i694.SecureStorageServiceImpl(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i1014.HabitsLocalDataSource>(
      () => _i766.HabitsLocalDataSourceImpl(gh<_i691.HabitsBox>()),
    );
    gh.singleton<_i754.LocaleManager>(
      () => _i754.LocaleManager(gh<_i559.SecureStorageService>()),
    );
    gh.singleton<_i633.ThemeManager>(
      () => _i633.ThemeManager(gh<_i559.SecureStorageService>()),
    );
    gh.factory<_i218.HabitsRepository>(
      () => _i78.HabitsRepositoryImpl(
        gh<_i1014.HabitsLocalDataSource>(),
        gh<_i706.Uuid>(),
        gh<_i1026.ErrorHandler>(),
      ),
    );
    gh.factory<_i181.AddHabitUseCase>(
      () => _i181.AddHabitUseCase(gh<_i218.HabitsRepository>()),
    );
    gh.factory<_i188.AddHabitCubit>(
      () => _i188.AddHabitCubit(gh<_i181.AddHabitUseCase>()),
    );
    return this;
  }
}

class _$CoreModule extends _i242.CoreModule {}

class _$ErrorHandlerModule extends _i818.ErrorHandlerModule {}

class _$SecureStorageModule extends _i253.SecureStorageModule {}
