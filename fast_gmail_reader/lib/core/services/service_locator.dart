import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/mail/data/repositories/mail_repository_impl.dart';
import '../../features/mail/domain/repositories/mail_repository.dart';
import '../../features/mail/domain/usecases/get_emails_usecase.dart';
import '../../features/mail/domain/usecases/mark_as_read_usecase.dart';
import '../../features/mail/domain/usecases/mark_as_important_usecase.dart';
import '../../features/mail/domain/usecases/undo_action_usecase.dart';
import '../../features/mail/presentation/bloc/mail_bloc.dart';

final sl = GetIt.instance;

void setupLocator() {
  // External
  sl.registerLazySingleton(() => GoogleSignIn(scopes: ['https://www.googleapis.com/auth/gmail.modify']));
  sl.registerLazySingleton(() => FirebaseAuth.instance);

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<MailRepository>(
    () => MailRepositoryImpl(sl()),
  );

  // UseCases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => GetEmailsUseCase(sl()));
  sl.registerLazySingleton(() => MarkAsReadUseCase(sl()));
  sl.registerLazySingleton(() => MarkAsImportantUseCase(sl()));
  sl.registerLazySingleton(() => UndoActionUseCase(sl()));

  // BLoCs
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      authRepository: sl(),
    ),
  );
  sl.registerFactory(
    () => MailBloc(
      getEmailsUseCase: sl(),
      markAsReadUseCase: sl(),
      markAsImportantUseCase: sl(),
      undoActionUseCase: sl(),
    ),
  );
}
