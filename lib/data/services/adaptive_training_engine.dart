import 'dart:math';

import 'package:math_sprint/domain/models/math_question.dart';
import 'package:math_sprint/domain/models/skill_node.dart';
import 'package:math_sprint/domain/models/training_plan.dart';

class AnswerOutcomeUpdate {
  const AnswerOutcomeUpdate({
    required this.profile,
    required this.eloDelta,
    required this.computedWeight,
  });

  final AdaptiveProfile profile;
  final int eloDelta;
  final double computedWeight;
}

class AdaptiveTrainingEngine {
  AdaptiveTrainingEngine({Random? random}) : _rng = random ?? Random();

  final Random _rng;

  static const double minWeight = 0.25;
  static const double maxWeight = 12.0;
  static const double errorPenaltyValue = 1.5;
  static const int masteryThresholdMs = 1200;
  static const int masteryRequiredStreak = 3;
  static const int masteredReviewDays = 14;

  /// Exact priority weight formula:
  ///   W = clamp( (T_actual / T_target)^2 * (1 + E_penalty), 0.25, 12.0 )
  double computePriorityWeight({
    required int actualMs,
    required int targetMs,
    required bool isCorrect,
  }) {
    final safeTarget = max(500, targetMs);
    final safeActual = max(200, actualMs);
    final ratio = safeActual / safeTarget;
    final penalty = isCorrect ? 0.0 : errorPenaltyValue;
    final raw = (ratio * ratio) * (1.0 + penalty);
    return raw.clamp(minWeight, maxWeight);
  }

  /// Dynamic Elo adjustment combining correctness and speed vs target latency.
  int computeEloDelta({
    required int playerElo,
    required int questionElo,
    required int actualMs,
    required int targetMs,
    required bool isCorrect,
    double kFactor = 24.0,
  }) {
    final expected = 1.0 / (1.0 + pow(10.0, (questionElo - playerElo) / 400.0));
    final double actualScore;
    if (!isCorrect) {
      actualScore = 0.0;
    } else {
      final ratio = actualMs / max(400, targetMs);
      if (ratio <= 0.75) {
        actualScore = 1.0;
      } else if (ratio <= 1.0) {
        actualScore = 0.88;
      } else if (ratio <= 1.35) {
        actualScore = 0.65;
      } else {
        actualScore = 0.48; // Correct but slow -> nudge down gently vs high Elo
      }
    }
    return (kFactor * (actualScore - expected)).round();
  }

  /// Updates SkillNodeStats (W via EMA, SRS interval, Elo), global Elo,
  /// Bottleneck rolling average, and Individual Item Matrix for squares/cubes/roots.
  AnswerOutcomeUpdate recordAnswer({
    required AdaptiveProfile profile,
    required MathQuestion question,
    required int actualMs,
    required bool isCorrect,
    required int thinkingMs,
    required int typingMs,
    required double avgInterKeyMs,
    double strictnessMultiplier = 1.0,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final nodeId = question.skillNodeId;
    final adjustedTarget = (question.targetLatencyMs * strictnessMultiplier)
        .round()
        .clamp(600, 6000);

    final weightSample = computePriorityWeight(
      actualMs: actualMs,
      targetMs: adjustedTarget,
      isCorrect: isCorrect,
    );

    final eloDelta = computeEloDelta(
      playerElo: profile.globalElo,
      questionElo: question.complexityElo,
      actualMs: actualMs,
      targetMs: adjustedTarget,
      isCorrect: isCorrect,
    );

    final nextGlobalElo = (profile.globalElo + eloDelta).clamp(400, 2600);

    // Update Node Stats (Latency-Based SRS + EMA Priority Weight)
    final updatedNodes = Map<SkillNodeId, SkillNodeStats>.from(
      profile.nodeStats,
    );
    if (nodeId != null) {
      final prev = profile.statsFor(nodeId);
      final newAttempts = prev.attempts + 1;
      final newEmaMs = prev.attempts == 0
          ? actualMs.toDouble()
          : (prev.emaMs * 0.65 + actualMs * 0.35);
      final newWeight = prev.attempts == 0
          ? weightSample
          : (prev.priorityWeight * 0.60 + weightSample * 0.40).clamp(
              minWeight,
              maxWeight,
            );

      final nodeEloDelta = computeEloDelta(
        playerElo: prev.elo,
        questionElo: question.complexityElo,
        actualMs: actualMs,
        targetMs: adjustedTarget,
        isCorrect: isCorrect,
        kFactor: 20.0,
      );

      final double nextInterval;
      if (!isCorrect) {
        nextInterval = 0;
      } else if (actualMs <= adjustedTarget) {
        nextInterval = prev.intervalDays <= 0
            ? 1.0
            : min(30.0, prev.intervalDays * 2.0);
      } else {
        // Correct but slow -> keep tight review interval (weakness!)
        nextInterval = max(0.0, prev.intervalDays * 0.5);
      }

      updatedNodes[nodeId] = prev.copyWith(
        priorityWeight: newWeight,
        elo: (prev.elo + nodeEloDelta).clamp(400, 2600),
        emaMs: newEmaMs,
        attempts: newAttempts,
        correctCount: prev.correctCount + (isCorrect ? 1 : 0),
        mistakes: prev.mistakes + (isCorrect ? 0 : 1),
        intervalDays: nextInterval,
        lastPracticedAt: timestamp,
        nextReviewAt: timestamp.add(
          Duration(hours: (nextInterval * 24).round()),
        ),
      );
    }

    // Update Individual Item Matrix (squares, cubes, roots)
    final updatedItems = Map<String, ItemMastery>.from(profile.itemMastery);
    final itemKey = question.itemKey;
    if (itemKey != null && nodeId != null) {
      final prev =
          updatedItems[itemKey] ??
          ItemMastery(
            itemKey: itemKey,
            label: question.prompt,
            answer: question.answer,
            nodeId: nodeId,
          );

      final itemTarget = min(masteryThresholdMs, adjustedTarget);
      if (!isCorrect) {
        updatedItems[itemKey] = prev.copyWith(
          consecutiveFastHits: 0,
          lastMs: actualMs,
          attempts: prev.attempts + 1,
          mistakes: prev.mistakes + 1,
          mastered: false,
          nextReviewAt: timestamp,
        );
      } else {
        final fastHit = actualMs <= itemTarget;
        final nextStreak = fastHit ? prev.consecutiveFastHits + 1 : 0;
        final nowMastered = nextStreak >= masteryRequiredStreak;
        final best = prev.bestMs == 0 ? actualMs : min(prev.bestMs, actualMs);

        updatedItems[itemKey] = prev.copyWith(
          consecutiveFastHits: nextStreak,
          bestMs: best,
          lastMs: actualMs,
          attempts: prev.attempts + 1,
          mastered: nowMastered,
          nextReviewAt: nowMastered
              ? timestamp.add(const Duration(days: masteredReviewDays))
              : timestamp,
        );
      }
    }

    // Update Bottleneck Snapshot rolling average (only for valid correct hits)
    var updatedBottleneck = profile.bottleneck;
    if (isCorrect && thinkingMs > 0) {
      final count = profile.bottleneck.sampleCount;
      final alpha = count < 10 ? 1.0 / (count + 1) : 0.12;
      final safeThinking = thinkingMs.clamp(50, 15000).toDouble();
      final safeTyping = typingMs.clamp(0, 10000).toDouble();
      final safeInterKey = avgInterKeyMs.clamp(0, 5000);

      updatedBottleneck = BottleneckSnapshot(
        avgThinkingMs:
            profile.bottleneck.avgThinkingMs * (1 - alpha) +
            safeThinking * alpha,
        avgTypingMs:
            profile.bottleneck.avgTypingMs * (1 - alpha) + safeTyping * alpha,
        avgInterKeyMs:
            profile.bottleneck.avgInterKeyMs * (1 - alpha) +
            safeInterKey * alpha,
        sampleCount: count + 1,
      );
    }

    return AnswerOutcomeUpdate(
      profile: profile.copyWith(
        globalElo: nextGlobalElo,
        nodeStats: updatedNodes,
        itemMastery: updatedItems,
        bottleneck: updatedBottleneck,
      ),
      eloDelta: eloDelta,
      computedWeight: weightSample,
    );
  }

  /// Weighted Random Selection favoring higher priority weight W.
  SkillNodeId pickWeightedNode(
    List<SkillNodeId> candidates,
    AdaptiveProfile profile, {
    DateTime? now,
  }) {
    if (candidates.isEmpty) return SkillNodeId.addSubBasic;
    if (candidates.length == 1) return candidates.first;

    final ref = now ?? DateTime.now();
    final weights = <double>[];
    var total = 0.0;
    for (final id in candidates) {
      final stats = profile.statsFor(id);
      var w = max(minWeight, stats.priorityWeight);
      // Slight boost for overdue or never-practiced nodes
      if (stats.attempts == 0) {
        w *= 1.45;
      } else if (stats.nextReviewAt != null &&
          !stats.nextReviewAt!.isAfter(ref)) {
        w *= 1.3;
      }
      weights.add(w);
      total += w;
    }

    var roll = _rng.nextDouble() * total;
    for (var i = 0; i < candidates.length; i++) {
      roll -= weights[i];
      if (roll <= 0) return candidates[i];
    }
    return candidates.last;
  }

  /// Builds the ordered 3-phase (20% Warm-up / 60% Targeted / 20% Overload)
  /// node plan for a given 30-day curriculum day.
  List<(SkillNodeId, SessionPhase)> buildDayQueuePlan({
    required TrainingDaySpec daySpec,
    required AdaptiveProfile profile,
    DateTime? now,
  }) {
    final queue = <(SkillNodeId, SessionPhase)>[];

    // 1. Warm-up (20%): pick strongest (lowest W) nodes from day's warmUp pool
    final warmSorted = List<SkillNodeId>.from(daySpec.warmUpNodes)
      ..sort(
        (a, b) => profile
            .statsFor(a)
            .priorityWeight
            .compareTo(profile.statsFor(b).priorityWeight),
      );
    for (var i = 0; i < daySpec.warmUpCount; i++) {
      queue.add((warmSorted[i % warmSorted.length], SessionPhase.warmUp));
    }

    // 2. Targeted Weakness Zone (60%): prescribed coreNodes weighted by W
    //    (plus blend in user's top global weak node if it has W > 2.0)
    final targetedPool = List<SkillNodeId>.from(daySpec.coreNodes);
    final globalWeakest = weakestNodes(profile, limit: 2);
    for (final weak in globalWeakest) {
      if (profile.statsFor(weak).priorityWeight >= 2.0 &&
          !targetedPool.contains(weak)) {
        targetedPool.add(weak);
      }
    }
    for (var i = 0; i < daySpec.coreCount; i++) {
      final picked = pickWeightedNode(targetedPool, profile, now: now);
      queue.add((picked, SessionPhase.targeted));
    }

    // 3. Overload / Hybrid Sprint (20%): harder nodes & hybrids (+10% Elo)
    for (var i = 0; i < daySpec.overloadCount; i++) {
      final node = daySpec.overloadNodes[i % daySpec.overloadNodes.length];
      queue.add((node, SessionPhase.overload));
    }

    return queue;
  }

  /// Returns weakest nodes sorted descending by priorityWeight W.
  List<SkillNodeId> weakestNodes(AdaptiveProfile profile, {int limit = 3}) {
    final practiced = SkillCatalog.all
        .map((m) => m.id)
        .where((id) => profile.statsFor(id).attempts > 0)
        .toList();
    if (practiced.isEmpty) return const [];
    practiced.sort(
      (a, b) => profile
          .statsFor(b)
          .priorityWeight
          .compareTo(profile.statsFor(a).priorityWeight),
    );
    return practiced.take(limit).toList();
  }

  /// Selects an unmastered/due item from a candidate integer list for squares/cubes/roots.
  T pickAdaptiveItem<T>({
    required List<T> items,
    required String Function(T) keyOf,
    required AdaptiveProfile profile,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final due = items.where((item) {
      final rec = profile.itemMastery[keyOf(item)];
      return rec == null || rec.isDue(ref);
    }).toList();

    final pool = due.isNotEmpty ? due : items;
    // Slightly favor weak items with mistakes or slow lastMs
    final weights = <double>[];
    var total = 0.0;
    for (final item in pool) {
      final rec = profile.itemMastery[keyOf(item)];
      double w = 1.2;
      if (rec != null) {
        if (rec.mistakes > 0) w += rec.mistakes * 0.9;
        if (rec.lastMs > masteryThresholdMs) {
          w += (rec.lastMs / masteryThresholdMs).clamp(0.0, 3.0);
        }
        if (rec.mastered && !rec.isDue(ref)) w = 0.15;
      }
      weights.add(w);
      total += w;
    }

    var roll = _rng.nextDouble() * total;
    for (var i = 0; i < pool.length; i++) {
      roll -= weights[i];
      if (roll <= 0) return pool[i];
    }
    return pool.last;
  }

  /// Marks a day of the 30-day plan complete and advances currentPlanDay if passed.
  AdaptiveProfile recordDayCompletion({
    required AdaptiveProfile profile,
    required TrainingDaySpec daySpec,
    required int avgMsPerQuestion,
    required double accuracy,
    required int avgThinkingMs,
    required int avgTypingMs,
    required double strictnessMultiplier,
    DateTime? now,
  }) {
    final targetMs = (daySpec.targetAvgMs * strictnessMultiplier).round();
    final passed =
        avgMsPerQuestion <= targetMs && accuracy >= daySpec.targetAccuracy;

    final prev = profile.completedDays[daySpec.dayNumber];
    final bestAvgMs = prev == null
        ? avgMsPerQuestion
        : min(prev.avgMsPerQuestion, avgMsPerQuestion);
    final bestAcc = prev == null ? accuracy : max(prev.accuracy, accuracy);

    final record = DayCompletionRecord(
      dayNumber: daySpec.dayNumber,
      completedAt: now ?? DateTime.now(),
      avgMsPerQuestion: bestAvgMs,
      accuracy: bestAcc,
      passedTarget: (prev?.passedTarget ?? false) || passed,
      eloAfter: profile.globalElo,
      avgThinkingMs: avgThinkingMs,
      avgTypingMs: avgTypingMs,
    );

    final updatedDays = Map<int, DayCompletionRecord>.from(
      profile.completedDays,
    )..[daySpec.dayNumber] = record;

    var nextDay = profile.currentPlanDay;
    if (daySpec.dayNumber == profile.currentPlanDay && daySpec.dayNumber < 30) {
      nextDay = daySpec.dayNumber + 1;
    }

    return profile.copyWith(
      completedDays: updatedDays,
      currentPlanDay: nextDay,
    );
  }
}
