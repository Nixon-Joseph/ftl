import 'package:ansybl/ansybl.dart';

/// What to tell the person when a feed couldn't be fetched (F1, F3).
String fetchFailureMessage(FetchFailed failure) => switch (failure.error) {
  FetchError.notHttps => 'FTL follows feeds at https:// addresses only.',
  FetchError.network =>
    "Couldn't reach the server. Check your connection and try again.",
  FetchError.timeout =>
    'The server took too long to answer. Try again in a while.',
  FetchError.httpError => switch (failure.statusCode) {
    404 ||
    410 => 'There is no feed at this address (HTTP ${failure.statusCode}).',
    401 ||
    403 => "The server won't share this feed (HTTP ${failure.statusCode}).",
    final code? when code >= 500 =>
      'The server had a problem (HTTP $code). Try again in a while.',
    final code => 'The server answered with an error (HTTP ${code ?? '?'}).',
  },
  FetchError.tooLarge =>
    'This feed is larger than 10 MB, more than FTL will download.',
  FetchError.tooManyRedirects => 'This address redirects too many times.',
  FetchError.insecureRedirect => "This address redirects to a plain http:// address, which FTL doesn't follow.",
  FetchError.notUtf8 => "This feed isn't UTF-8 text, so FTL can't read it.",
};

/// What to tell the person when a fetched document isn't a readable feed.
String unreadableMessage(FeedUnreadable unreadable) =>
    switch (unreadable.kind) {
      UnreadableKind.webPage =>
        'This is a web page, not an Ansybl feed. Finding feeds from web pages '
            'comes in a later version.',
      UnreadableKind.notJson ||
      UnreadableKind.notAnsybl => "This address doesn't serve an Ansybl feed.",
      UnreadableKind.missingRequired =>
        "This looks like an Ansybl feed, but it can't be read: "
            '${unreadable.reason}.',
    };

/// The short form for the feed list and feed details, from what [Feeds]
/// stores: a `FetchError` or `UnreadableKind` name.
String storedErrorSummary(String error) => switch (error) {
  'network' => "Couldn't reach the server",
  'timeout' => 'The server took too long',
  'httpError' => 'The server answered with an error',
  'tooLarge' => 'Larger than 10 MB',
  'tooManyRedirects' => 'Too many redirects',
  'insecureRedirect' => 'Redirects to http://',
  'notUtf8' => "Isn't UTF-8 text",
  'webPage' => 'Now a web page, not a feed',
  'notJson' || 'notAnsybl' => 'No longer an Ansybl feed',
  'missingRequired' => "Can't be read",
  _ => 'Failed to refresh',
};
