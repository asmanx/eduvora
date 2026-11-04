class RouteNames {
  RouteNames._();

  static const splash = '/splash';
  static const welcome = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';

  static const classes = '/classes';
  static const classCreate = '/classes/new';
  static const classJoin = '/classes/join';
  static String classDetail(String id) => '/classes/$id';
}
