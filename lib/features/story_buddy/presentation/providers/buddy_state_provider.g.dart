// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'buddy_state_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$buddyStateNotifierHash() =>
    r'fc0571f5c3693175bdc431064ac8e8091248c805';

/// Manages the AI buddy character's visual state.
/// Observed by [AiBuddyWidget] to drive animations.
///
/// Copied from [BuddyStateNotifier].
@ProviderFor(BuddyStateNotifier)
final buddyStateNotifierProvider =
    AutoDisposeNotifierProvider<BuddyStateNotifier, BuddyState>.internal(
      BuddyStateNotifier.new,
      name: r'buddyStateNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$buddyStateNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$BuddyStateNotifier = AutoDisposeNotifier<BuddyState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
