# omeo_api.model.AnnotatorStats

## Load the model package
```dart
import 'package:omeo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**todayCount** | **int** |  | 
**dailyGoal** | **int** |  | 
**streakDays** | **int** | Jours consécutifs avec au moins un avis | 
**weekCount** | **int** |  | 
**weekCorrect** | **int** | Avis jugés corrects cette semaine | 
**rulesThisWeek** | **int** | Corrections de l'annotateur devenues règles cette semaine | 
**badges** | [**List&lt;AnnotatorStatsBadgesInner&gt;**](AnnotatorStatsBadgesInner.md) | Plats maîtrisés | 
**weakDishes** | [**List&lt;AnnotatorStatsWeakDishesInner&gt;**](AnnotatorStatsWeakDishesInner.md) | Plats où l'annotateur se trompe le plus (3 au plus) | 
**leaderboard** | [**AnnotatorStatsLeaderboard**](AnnotatorStatsLeaderboard.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


