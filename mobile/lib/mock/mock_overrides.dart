import 'package:flutter_riverpod/misc.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo/mock/activity_mock.dart';
import 'package:omeo/mock/auth_mock.dart';
import 'package:omeo/mock/blog_mock.dart';
import 'package:omeo/mock/content_mock.dart';
import 'package:omeo/mock/gamification_mock.dart';
import 'package:omeo/mock/marketing_mock.dart';
import 'package:omeo/mock/meals_mock.dart';
import 'package:omeo/mock/notifications_mock.dart';
import 'package:omeo/mock/offline_mock.dart';
import 'package:omeo/mock/profile_mock.dart';
import 'package:omeo/mock/programs_mock.dart';
import 'package:omeo/mock/subscription_mock.dart';
import 'package:omeo/mock/support_mock.dart';
import 'package:omeo/mock/tracking_mock.dart';
import 'package:omeo/mock/training_mock.dart';
import 'package:omeo_client/token_store.dart';

export 'package:omeo/mock/mock_backend_provider.dart';

/// Surcharges du flavor mock : une ligne par module (`mock/<module>_mock.dart`).
List<Override> mockOverrides() => [
  tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
  ...authMockOverrides(),
  ...trackingMockOverrides(),
  ...mealsMockOverrides(),
  ...offlineMockOverrides(),
  ...subscriptionMockOverrides(),
  ...marketingMockOverrides(),
  ...activityMockOverrides(),
  ...trainingMockOverrides(),
  ...profileMockOverrides(),
  ...notificationsMockOverrides(),
  ...supportMockOverrides(),
  ...programsMockOverrides(),
  ...gamificationMockOverrides(),
  ...contentMockOverrides(),
  ...blogMockOverrides(),
];
