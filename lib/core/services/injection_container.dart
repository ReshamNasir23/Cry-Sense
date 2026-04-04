import 'package:cry_sense/core/services/audio_service.dart';
import 'package:cry_sense/core/services/local_storage_service.dart';
import 'package:cry_sense/core/services/permission_service.dart';
import 'package:cry_sense/core/services/record_audio_service.dart';
import 'package:cry_sense/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:cry_sense/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:cry_sense/features/auth/domain/repositories/auth_repository.dart';
import 'package:cry_sense/features/auth/domain/usecases/login_usecase.dart';
import 'package:cry_sense/features/auth/domain/usecases/signup_usecase.dart';
import 'package:cry_sense/features/auth/presentation/controllers/auth_provider.dart';
import 'package:cry_sense/features/cry_detection/data/datasources/cry_history_local_datasource.dart';
import 'package:cry_sense/features/cry_detection/data/datasources/local_ai_datasource.dart';
import 'package:cry_sense/features/cry_detection/data/repositories/cry_detection_repository_impl.dart';
import 'package:cry_sense/features/cry_detection/domain/repositories/cry_detection_repository.dart';
import 'package:cry_sense/features/cry_detection/domain/usecases/fetch_history_usecase.dart';
import 'package:cry_sense/features/cry_detection/domain/usecases/predict_cry_usecase.dart';
import 'package:cry_sense/features/cry_detection/domain/usecases/record_cry_usecase.dart';
import 'package:cry_sense/features/cry_detection/domain/usecases/save_history_usecase.dart';
import 'package:cry_sense/features/cry_detection/presentation/controllers/cry_detection_provider.dart';
import 'package:cry_sense/features/history/data/datasources/history_local_datasource.dart';
import 'package:cry_sense/features/history/data/repositories/history_repository_impl.dart';
import 'package:cry_sense/features/history/domain/repositories/history_repository.dart';
import 'package:cry_sense/features/history/domain/usecases/delete_history_item_usecase.dart';
import 'package:cry_sense/features/history/domain/usecases/fetch_history_items_usecase.dart';
import 'package:cry_sense/features/history/presentation/controllers/history_provider.dart';
import 'package:cry_sense/features/parenting_tips/data/datasources/tips_local_datasource.dart';
import 'package:cry_sense/features/parenting_tips/data/repositories/parenting_tips_repository_impl.dart';
import 'package:cry_sense/features/parenting_tips/domain/repositories/parenting_tips_repository.dart';
import 'package:cry_sense/features/parenting_tips/domain/usecases/fetch_parenting_tips_usecase.dart';
import 'package:cry_sense/features/parenting_tips/presentation/controllers/tips_provider.dart';
import 'package:cry_sense/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:cry_sense/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:cry_sense/features/profile/domain/repositories/profile_repository.dart';
import 'package:cry_sense/features/profile/domain/usecases/get_baby_profile_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/get_dark_mode_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/get_notifications_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/get_onboarding_status_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/get_parent_profile_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/save_baby_profile_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/save_baby_profile_with_onboarding_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/save_parent_profile_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/update_dark_mode_usecase.dart';
import 'package:cry_sense/features/profile/domain/usecases/update_notifications_usecase.dart';
import 'package:cry_sense/features/profile/presentation/controllers/profile_provider.dart';
import 'package:get_it/get_it.dart';
import 'package:record/record.dart';

final GetIt serviceLocator = GetIt.instance;

Future<void> initializeDependencies() async {
  final storage = LocalStorageService();
  await storage.init();

  serviceLocator
    ..registerSingleton<LocalStorageService>(storage)
    ..registerLazySingleton<PermissionService>(PermissionServiceImpl.new)
    ..registerLazySingleton<AudioRecorder>(AudioRecorder.new)
    ..registerLazySingleton<AudioService>(
      () => RecordAudioService(
        serviceLocator<AudioRecorder>(),
        serviceLocator<PermissionService>(),
      ),
    )
    ..registerLazySingleton<AuthLocalDataSource>(AuthLocalDataSourceImpl.new)
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(serviceLocator<AuthLocalDataSource>()),
    )
    ..registerLazySingleton(() => LoginUseCase(serviceLocator<AuthRepository>()))
    ..registerLazySingleton(() => SignupUseCase(serviceLocator<AuthRepository>()))
    ..registerFactory(
      () => AuthProvider(
        serviceLocator<LoginUseCase>(),
        serviceLocator<SignupUseCase>(),
      ),
    )
    ..registerLazySingleton<LocalAiDataSource>(LocalAiDataSourceImpl.new)
    ..registerLazySingleton<CryHistoryLocalDataSource>(
      () => CryHistoryLocalDataSourceImpl(serviceLocator<LocalStorageService>()),
    )
    ..registerLazySingleton<CryDetectionRepository>(
      () => CryDetectionRepositoryImpl(
        serviceLocator<LocalAiDataSource>(),
        serviceLocator<CryHistoryLocalDataSource>(),
      ),
    )
    ..registerLazySingleton(() => RecordCryUseCase(serviceLocator<AudioService>()))
    ..registerLazySingleton(() => PredictCryUseCase(serviceLocator<CryDetectionRepository>()))
    ..registerLazySingleton(() => SaveHistoryUseCase(serviceLocator<CryDetectionRepository>()))
    ..registerLazySingleton(() => FetchHistoryUseCase(serviceLocator<CryDetectionRepository>()))
    ..registerFactory(
      () => CryDetectionProvider(
        serviceLocator<RecordCryUseCase>(),
        serviceLocator<PredictCryUseCase>(),
        serviceLocator<SaveHistoryUseCase>(),
        serviceLocator<FetchHistoryUseCase>(),
        serviceLocator<GetBabyProfileUseCase>(),
      ),
    )
    ..registerLazySingleton<HistoryLocalDataSource>(
      () => HistoryLocalDataSourceImpl(serviceLocator<LocalStorageService>()),
    )
    ..registerLazySingleton<HistoryRepository>(
      () => HistoryRepositoryImpl(serviceLocator<HistoryLocalDataSource>()),
    )
    ..registerLazySingleton(() => FetchHistoryItemsUseCase(serviceLocator<HistoryRepository>()))
    ..registerLazySingleton(() => DeleteHistoryItemUseCase(serviceLocator<HistoryRepository>()))
    ..registerFactory(
      () => HistoryProvider(
        serviceLocator<FetchHistoryItemsUseCase>(),
        serviceLocator<DeleteHistoryItemUseCase>(),
      ),
    )
    ..registerLazySingleton<TipsLocalDataSource>(TipsLocalDataSourceImpl.new)
    ..registerLazySingleton<ParentingTipsRepository>(
      () => ParentingTipsRepositoryImpl(serviceLocator<TipsLocalDataSource>()),
    )
    ..registerLazySingleton(() => FetchParentingTipsUseCase(serviceLocator<ParentingTipsRepository>()))
    ..registerFactory(() => TipsProvider(serviceLocator<FetchParentingTipsUseCase>()))
    ..registerLazySingleton<ProfileLocalDataSource>(
      () => ProfileLocalDataSourceImpl(serviceLocator<LocalStorageService>()),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(serviceLocator<ProfileLocalDataSource>()),
    )
    ..registerLazySingleton(() => GetParentProfileUseCase(serviceLocator<ProfileRepository>()))
    ..registerLazySingleton(() => GetBabyProfileUseCase(serviceLocator<ProfileRepository>()))
    ..registerLazySingleton(() => SaveParentProfileUseCase(serviceLocator<ProfileRepository>()))
    ..registerLazySingleton(() => SaveBabyProfileUseCase(serviceLocator<ProfileRepository>()))
    ..registerLazySingleton(() => SaveBabyProfileWithOnboardingUseCase(serviceLocator<ProfileRepository>()))
    ..registerLazySingleton(() => UpdateNotificationsUseCase(serviceLocator<ProfileRepository>()))
    ..registerLazySingleton(() => GetNotificationsUseCase(serviceLocator<ProfileRepository>()))
    ..registerLazySingleton(() => UpdateDarkModeUseCase(serviceLocator<ProfileRepository>()))
    ..registerLazySingleton(() => GetDarkModeUseCase(serviceLocator<ProfileRepository>()))
    ..registerLazySingleton(() => GetOnboardingStatusUseCase(serviceLocator<ProfileRepository>()))
    ..registerFactory(
      () => ProfileProvider(
        serviceLocator<GetParentProfileUseCase>(),
        serviceLocator<GetBabyProfileUseCase>(),
        serviceLocator<SaveParentProfileUseCase>(),
        serviceLocator<SaveBabyProfileUseCase>(),
        serviceLocator<SaveBabyProfileWithOnboardingUseCase>(),
        serviceLocator<UpdateNotificationsUseCase>(),
        serviceLocator<GetNotificationsUseCase>(),
        serviceLocator<UpdateDarkModeUseCase>(),
        serviceLocator<GetDarkModeUseCase>(),
        serviceLocator<GetOnboardingStatusUseCase>(),
      ),
    );
}
