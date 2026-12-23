class ApiConstants {
  static const String baseUrl = 'https://iskan-backend.onrender.com';

  // Health
  static const String healthLive = '/api/health/live';
  static const String healthReady = '/api/health/ready';

  // Auth
  static const String register = '/api/auth/register';
  static const String verifyEmail = '/api/auth/verify-email';
  static const String resendVerification = '/api/auth/resend-verification';
  static const String login = '/api/auth/login';
  static const String me = '/api/auth/me';
  static const String refresh = '/api/auth/refresh';
  static const String logout = '/api/auth/logout';
  static const String googleAuth = '/api/auth/google';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';

  // Locations
  static const String governorates = '/api/locations/governorates';
  static String governorateAreas(String governorateId) =>
      '/api/locations/governorates/$governorateId/areas';

  // Listings (public)
  static const String listings = '/api/listings';
  static String listingDetails(String id) => '/api/listings/$id';

  // Favorites
  static const String favorites = '/api/favorites';
  static String favoriteItem(String id) => '/api/favorites/$id';

  // Owner Listings
  static const String ownerListings = '/api/owner/listings';
  static String ownerListing(String id) => '/api/owner/listings/$id';
  static String ownerListingSubmit(String id) =>
      '/api/owner/listings/$id/submit';
  static String ownerListingClose(String id) => '/api/owner/listings/$id/close';
  static String ownerListingSold(String id) => '/api/owner/listings/$id/sold';
  static String ownerListingRented(String id) =>
      '/api/owner/listings/$id/rented';
  static String ownerListingImages(String id) =>
      '/api/owner/listings/$id/images';
  static String ownerListingImage(String id, String imageId) =>
      '/api/owner/listings/$id/images/$imageId';
  static String ownerListingImageMain(String id, String imageId) =>
      '/api/owner/listings/$id/images/$imageId/main';

  // Inquiries
  static String listingInquiries(String listingId) =>
      '/api/listings/$listingId/inquiries';
  static const String inquiries = '/api/inquiries';
  static String answerInquiry(String id) => '/api/inquiries/$id/answer';

  // Admin Listing Review
  static const String adminPendingListings = '/api/admin/listings/pending';
  static const String adminBulkApproveListings =
      '/api/admin/listings/bulk-approve';
  static String adminApproveListing(String id) =>
      '/api/admin/listings/$id/approve';
  static String adminRejectListing(String id) =>
      '/api/admin/listings/$id/reject';
  static String adminHideListing(String id) => '/api/admin/listings/$id/hide';
}
