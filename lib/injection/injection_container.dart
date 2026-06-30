// lib/injection/injection_container.dart

import 'package:get_it/get_it.dart';
import 'package:isar/isar.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';

import '../data/datasources/local/task_local_datasource.dart';
import '../data/datasources/local/category_local_datasource.dart';
import '../data/models/task_model.dart';
import '../data/models/category_model.dart';
import '../data/models/reminder_model.dart';
import '../data/repositories/task_repository_impl.dart';
import '../data/repositories/category_repository_impl.dart';
import '../data/repositories/notification_service_impl.dart';

import '../domain/repositories/i_task_repository.dart';
import '../domain/repositories/i_category_repository.dart';
import '../domain/repositories/i_notification_service.dart';

import '../domain/usecases/task/create_task_usecase.dart';
import '../domain/usecases/task/update_task_usecase.dart';
import '../domain/usecases/task/delete_task_usecase.dart';
import '../domain/usecases/task/get_all_tasks_usecase.dart';
import '../domain/usecases/task/get_task_by_id_usecase.dart';
import '../domain/usecases/task/complete_task_usecase.dart';
import '../domain/usecases/task/filter_tasks_usecase.dart';
import '../domain/usecases/category/create_category_usecase.dart';
import '../domain/usecases/category/get_categories_usecase.dart';
import '../domain/usecases/reminder/schedule_reminder_usecase.dart';
import '../domain/usecases/reminder/cancel_reminder_usecase.dart';

import '../presentation/bloc/task/task_bloc.dart';
import '../presentation/bloc/category/category_bloc.dart';
import '../presentation/bloc/reminder/reminder_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ─── Isar ───────────────────────────────────────────────────────────────
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [TaskModelSchema, CategoryModelSchema, ReminderModelSchema],
    directory: dir.path,
  );
  sl.registerSingleton<Isar>(isar);

  // ─── Notifications ──────────────────────────────────────────────────────
  final notificationsPlugin = FlutterLocalNotificationsPlugin();
  const androidSettings =
  AndroidInitializationSettings('@mipmap/ic_launcher');
  const iosSettings = DarwinInitializationSettings();
  const linuxSettings = LinuxInitializationSettings(
    defaultActionName: 'Open notification',
  );
  const initSettings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
    linux: linuxSettings,
  );
  await notificationsPlugin.initialize(initSettings);
  sl.registerSingleton<FlutterLocalNotificationsPlugin>(notificationsPlugin);

  // ─── DataSources ────────────────────────────────────────────────────────
  sl.registerLazySingleton<ITaskLocalDataSource>(
        () => TaskLocalDataSource(sl()),
  );
  sl.registerLazySingleton<ICategoryLocalDataSource>(
        () => CategoryLocalDataSource(sl()),
  );

  // ─── Repositories ───────────────────────────────────────────────────────
  sl.registerLazySingleton<ITaskRepository>(
        () => TaskRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<ICategoryRepository>(
        () => CategoryRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<INotificationService>(
        () => NotificationServiceImpl(sl()),
  );

  // ─── UseCases — Task ────────────────────────────────────────────────────
  sl.registerLazySingleton(() => CreateTaskUseCase(sl()));
  sl.registerLazySingleton(() => UpdateTaskUseCase(sl()));
  sl.registerLazySingleton(() => DeleteTaskUseCase(sl()));
  sl.registerLazySingleton(() => GetAllTasksUseCase(sl()));
  sl.registerLazySingleton(() => GetTaskByIdUseCase(sl()));
  sl.registerLazySingleton(() => CompleteTaskUseCase(sl()));
  sl.registerLazySingleton(() => FilterTasksUseCase(sl()));

  // ─── UseCases — Category ────────────────────────────────────────────────
  sl.registerLazySingleton(() => CreateCategoryUseCase(sl()));
  sl.registerLazySingleton(() => GetCategoriesUseCase(sl()));

  // ─── UseCases — Reminder ────────────────────────────────────────────────
  sl.registerLazySingleton(() => ScheduleReminderUseCase(sl()));
  sl.registerLazySingleton(() => CancelReminderUseCase(sl()));

  // ─── BLoCs ──────────────────────────────────────────────────────────────
  sl.registerFactory(
        () => TaskBloc(
      createTask: sl(),
      updateTask: sl(),
      deleteTask: sl(),
      getAllTasks: sl(),
      getTaskById: sl(),
      completeTask: sl(),
      filterTasks: sl(),
    ),
  );
  sl.registerFactory(
        () => CategoryBloc(
      createCategory: sl(),
      getCategories: sl(),
    ),
  );
  sl.registerFactory(
        () => ReminderBloc(
      scheduleReminder: sl(),
      cancelReminder: sl(),
      notificationService: sl(),
    ),
  );
}