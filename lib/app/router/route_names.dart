class RouteNames {
  RouteNames._();

  static const splash = '/splash';
  static const welcome = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const teacherStatistics = '/teacher/statistics';

  static const personalActivities = '/personal-activities';
  static const stickyNotes = '/sticky-notes';

  static const legacyJourney = '/journey';
  static const planner = '/planner';
  static const schedule = '/schedule';
  static const collaboration = '/collaboration';
  static const progress = '/progress';
  static const profile = '/profile';
  static const leaderboard = '/leaderboard';
  static const flashcards = '/flashcards';
  static const materialNotes = '/material-notes';
  static const notifications = '/notifications';
  static const messages = '/messages';

  static const classes = '/classes';
  static const classCreate = '/classes/new';
  static const classJoin = '/classes/join';
  static String classDetail(String id) => '/classes/$id';
  static String classAssessmentList(String id) => '/classes/$id/assessments';
  static String classAssessmentCreate(String id) =>
      '/classes/$id/assessments/new';
  static String classAssessmentDetail(String classId, String assessmentId) =>
      '/classes/$classId/assessments/$assessmentId';
  static String classMaterialCreate(String id) => '/classes/$id/materials/new';
  static String classMaterialDetail(String classId, String materialId) =>
      '/classes/$classId/materials/$materialId';
}
