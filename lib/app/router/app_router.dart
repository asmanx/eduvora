import 'package:go_router/go_router.dart';

import '../../features/auth/data/models/user_role.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/assessment/presentation/screens/teacher_assessment_list_screen.dart';
import '../../features/assessment/presentation/screens/student_assessment_list_screen.dart';
import '../../features/assessment/presentation/screens/student_assessment_attempt_screen.dart';
import '../../features/assessment/presentation/screens/student_assessment_result_screen.dart';
import '../../features/assessment/data/repositories/student_assessment_submission_repository.dart';
import '../../features/assessment/presentation/screens/teacher_assessment_detail_screen.dart';
import '../../features/assessment/presentation/screens/create_assessment_screen.dart';
import '../../features/classes/presentation/screens/class_detail_screen.dart';
import '../../features/classes/presentation/screens/class_material_detail_screen.dart';
import '../../features/classes/presentation/screens/class_list_screen.dart';
import '../../features/classes/presentation/screens/create_class_screen.dart';
import '../../features/classes/presentation/screens/create_material_screen.dart';
import '../../features/classes/presentation/screens/join_class_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/teacher/teacher_statistics_screen.dart';
import '../../features/planner/presentation/screens/personal_planner_screen.dart';
import '../../features/planner/presentation/screens/personal_activities_screen.dart';
import '../../features/planner/presentation/screens/sticky_note_screen.dart';
import '../../features/schedule/presentation/screens/class_schedule_screen.dart';
import '../../features/schedule/data/repositories/schedule_repository.dart';
import '../../features/collaboration/presentation/screens/collaboration_screen.dart';
import '../../features/progress/presentation/screens/learning_progress_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/materials/presentation/screens/flashcard_screen.dart';
import '../../features/materials/data/repositories/material_notes_repository.dart';
import '../../features/materials/data/repositories/flashcard_repository.dart';
import '../../features/materials/presentation/screens/material_notes_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/communication/presentation/screens/eduvora_connect_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';
import 'app_navigation_shell.dart';
import 'route_names.dart';

const _publicPaths = {
  RouteNames.welcome,
  RouteNames.login,
  RouteNames.register,
};

/// Router aplikasi. Halaman diatur otomatis berdasarkan status login.
GoRouter createAppRouter(
  AuthController auth, {
  required MaterialNotesRepository notesRepository,
  required FlashcardRepository flashcardRepository,
  required ScheduleRepository scheduleRepository,
}) {
  return GoRouter(
    initialLocation: RouteNames.welcome,
    refreshListenable: auth,
    redirect: (context, state) {
      final path = state.uri.path;

      if (auth.status == AuthStatus.checking ||
          auth.status == AuthStatus.restoreFailed) {
        return path == RouteNames.splash ? null : RouteNames.splash;
      }

      if (auth.isAuthenticated) {
        final leaveAuthPages =
            _publicPaths.contains(path) || path == RouteNames.splash;
        return leaveAuthPages ? RouteNames.home : null;
      }

      final allowed = _publicPaths.contains(path);
      return allowed ? null : RouteNames.welcome;
    },
    routes: [
      GoRoute(path: RouteNames.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: RouteNames.welcome,
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(path: RouteNames.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: RouteNames.register,
        builder: (_, _) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppNavigationShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: RouteNames.home, builder: (_, _) => const HomeScreen()),
          GoRoute(
            path: RouteNames.teacherStatistics,
            redirect: (_, _) =>
                auth.session?.role == UserRole.teacher ? null : RouteNames.home,
            builder: (_, _) => const TeacherStatisticsScreen(),
          ),
          GoRoute(
            path: RouteNames.legacyJourney,
            redirect: (_, _) => RouteNames.personalActivities,
          ),
          GoRoute(
            path: RouteNames.personalActivities,
            redirect: (_, _) =>
                auth.session?.role == UserRole.student ? null : RouteNames.home,
            builder: (_, _) => const PersonalActivitiesScreen(),
          ),
          GoRoute(
            path: RouteNames.stickyNotes,
            redirect: (_, _) =>
                auth.session?.role == UserRole.student ? null : RouteNames.home,
            builder: (_, _) => const StickyNoteScreen(),
          ),
          GoRoute(
            path: RouteNames.planner,
            builder: (_, _) => const PersonalPlannerScreen(),
          ),
          GoRoute(
            path: RouteNames.schedule,
            builder: (_, _) => ClassScheduleScreen(repository: scheduleRepository),
          ),
          GoRoute(
            path: RouteNames.collaboration,
            builder: (_, _) => const CollaborationScreen(),
          ),
          GoRoute(
            path: RouteNames.progress,
            builder: (_, _) => const LearningProgressScreen(),
          ),
          GoRoute(
            path: RouteNames.profile,
            builder: (_, _) => const ProfileScreen(),
          ),
          GoRoute(
            path: RouteNames.leaderboard,
            redirect: (_, _) => auth.session?.role == UserRole.student
                ? RouteNames.stickyNotes
                : RouteNames.home,
          ),
          GoRoute(
            path: RouteNames.flashcards,
            builder: (_, _) => FlashcardScreen(repository: flashcardRepository),
          ),
          GoRoute(
            path: RouteNames.materialNotes,
            builder: (_, _) => MaterialNotesScreen(repository: notesRepository),
          ),
          GoRoute(
            path: RouteNames.notifications,
            builder: (_, _) => const NotificationsScreen(),
          ),
          GoRoute(
            path: RouteNames.messages,
            builder: (_, _) {
              if (auth.session?.role == UserRole.student) {
                return const CollaborationScreen(embedded: true);
              }

              return EduvoraConnectScreen(session: auth.session!);
            },
          ),
          GoRoute(
            path: RouteNames.classes,
            builder: (_, _) => const ClassListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                redirect: (_, _) => auth.session?.role == UserRole.teacher
                    ? null
                    : RouteNames.classes,
                builder: (_, _) => const CreateClassScreen(),
              ),
              GoRoute(
                path: 'join',
                redirect: (_, _) => auth.session?.role == UserRole.student
                    ? null
                    : RouteNames.classes,
                builder: (_, _) => const JoinClassScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (_, state) =>
                    ClassDetailScreen(classId: state.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'assessments',
                    redirect: (_, _) =>
                        auth.session?.role == UserRole.teacher ||
                            auth.session?.role == UserRole.student
                        ? null
                        : RouteNames.classes,
                    builder: (_, state) =>
                        auth.session?.role == UserRole.student
                        ? StudentAssessmentListScreen(
                            classId: state.pathParameters['id']!,
                            studentUsername: auth.session?.username ?? '',
                          )
                        : TeacherAssessmentListScreen(
                            classId: state.pathParameters['id']!,
                          ),
                    routes: [
                      GoRoute(
                        path: 'new',
                        redirect: (_, _) =>
                            auth.session?.role == UserRole.teacher
                            ? null
                            : RouteNames.classes,
                        builder: (_, state) => CreateAssessmentScreen(
                          classId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: ':assessmentId',
                        redirect: (_, _) =>
                            auth.session?.role == UserRole.teacher ||
                                auth.session?.role == UserRole.student
                            ? null
                            : RouteNames.classes,
                        builder: (_, state) {
                          final classId = state.pathParameters['id']!;
                          final assessmentId =
                              state.pathParameters['assessmentId']!;

                          if (auth.session?.role == UserRole.student) {
                            final session = auth.session;
                            final username = session?.username ?? '';
                            final studentName =
                                session?.displayName ?? username;

                            final hasSubmission =
                                StudentAssessmentSubmissionRepository.hasSubmission(
                                  assessmentId,
                                  username,
                                );

                            return hasSubmission
                                ? StudentAssessmentResultScreen(
                                    classId: classId,
                                    assessmentId: assessmentId,
                                    studentUsername: username,
                                  )
                                : StudentAssessmentAttemptScreen(
                                    classId: classId,
                                    assessmentId: assessmentId,
                                    studentUsername: username,
                                    studentName: studentName,
                                  );
                          }

                          return TeacherAssessmentDetailScreen(
                            classId: classId,
                            assessmentId: assessmentId,
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'materials',
                    redirect: (_, _) => null,
                    routes: [
                      GoRoute(
                        path: 'new',
                        redirect: (_, _) =>
                            auth.session?.role == UserRole.teacher
                            ? null
                            : RouteNames.home,
                        builder: (_, state) => CreateMaterialScreen(
                          classId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: ':materialId',
                        builder: (_, state) => ClassMaterialDetailScreen(
                          classId: state.pathParameters['id']!,
                          materialId: state.pathParameters['materialId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
