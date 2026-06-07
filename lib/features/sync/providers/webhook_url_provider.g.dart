// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'webhook_url_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$webhookUrlHash() => r'f7411af8e7231074fd5873717a5033329bc82446';

/// Runtime webhook target — editable from the courier UI.
///
/// Defaults to [ApiService.WEBHOOK_URL]; updated when the agent pastes a new
/// webhook.site link into the input field.
///
/// Copied from [WebhookUrl].
@ProviderFor(WebhookUrl)
final webhookUrlProvider = NotifierProvider<WebhookUrl, String>.internal(
  WebhookUrl.new,
  name: r'webhookUrlProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$webhookUrlHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$WebhookUrl = Notifier<String>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
