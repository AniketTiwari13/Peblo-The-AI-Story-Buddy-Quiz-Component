// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$storyDatasourceHash() => r'ef9cdeea9bcaf6dde1c2149f0757b6e457b879e6';

/// Provides the local datasource.
///
/// Copied from [storyDatasource].
@ProviderFor(storyDatasource)
final storyDatasourceProvider =
    AutoDisposeProvider<StoryLocalDatasource>.internal(
      storyDatasource,
      name: r'storyDatasourceProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$storyDatasourceHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef StoryDatasourceRef = AutoDisposeProviderRef<StoryLocalDatasource>;
String _$quizDataHash() => r'8413324d44079d8ede56ad9bd6a3696183e05749';

/// Manages the loaded quiz model.
///
/// Copied from [quizData].
@ProviderFor(quizData)
final quizDataProvider = AutoDisposeFutureProvider<QuizModel>.internal(
  quizData,
  name: r'quizDataProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$quizDataHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef QuizDataRef = AutoDisposeFutureProviderRef<QuizModel>;
String _$quizNotifierHash() => r'2a4f2f1aea73e23f9ce387237258c2c2870593a9';

/// Manages quiz interaction state (answering, feedback, completion).
///
/// Copied from [QuizNotifier].
@ProviderFor(QuizNotifier)
final quizNotifierProvider =
    AutoDisposeNotifierProvider<QuizNotifier, QuizState>.internal(
      QuizNotifier.new,
      name: r'quizNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$quizNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$QuizNotifier = AutoDisposeNotifier<QuizState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
