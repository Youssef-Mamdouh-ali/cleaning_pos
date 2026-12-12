import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../database/database_helper.dart';
import '../models/statistics_summary.dart';

class StatsRepository {
  final DatabaseHelper _db;

  StatsRepository({DatabaseHelper? database})
      : _db = database ?? DatabaseHelper.instance;

  Future<Result<StatisticsSummary>> getStatistics({
    required DateTime from,
    required DateTime to,
  }) =>
      guard(
            () async => StatisticsSummary.fromMap(
          await _db.getStatistics(from: from, to: to),
        ),
        message: AppStrings.statsLoadFailed,
      );
}