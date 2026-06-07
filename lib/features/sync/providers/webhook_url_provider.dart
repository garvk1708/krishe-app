import 'package:krishe_mrv_courier/core/services/api_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'webhook_url_provider.g.dart';

/// Runtime webhook target — editable from the courier UI.
///
/// Defaults to [ApiService.WEBHOOK_URL]; updated when the agent pastes a new
/// webhook.site link into the input field.
@Riverpod(keepAlive: true)
class WebhookUrl extends _$WebhookUrl {
  @override
  String build() => ApiService.WEBHOOK_URL;

  void setUrl(String url) => state = url.trim();
}
