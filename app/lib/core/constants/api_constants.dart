class ApiConstants {
  ApiConstants._();

  static const baseUrl = 'http://localhost:3000/api/v1';

  // Auth
  static const signup = '/auth/signup';
  static const login = '/auth/login';
  static const refresh = '/auth/refresh';

  // Communities
  static const communities = '/communities';
  static const myCommunities = '/communities/mine';

  // Posts
  static const posts = '/posts';
  static const feed = '/posts/feed';

  // Reactions
  static const reactions = '/reactions';

  // Reports
  static const reports = '/reports';

  // Welfare Benefits
  static const welfareBenefits = '/welfare-benefits';

  // Rehab Centers
  static const rehabCenters = '/rehab-centers';
}
