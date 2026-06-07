/// Cloud upload target for the blind courier.
///
/// Replace [WEBHOOK_URL] with your webhook.site link before field testing:
/// `https://webhook.site/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`
abstract final class ApiService {
  // ignore: constant_identifier_names — field-agent swap target; keep ALL_CAPS.
  static const String WEBHOOK_URL = 
      'https://krishe-api.onrender.com/api/payloads';
}
