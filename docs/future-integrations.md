# Future integration ideas

Potential integrations and features for Raven to consider implementing later:

## Feed-reader sync

- Support OPML import and export for moving subscriptions between apps.
- Consider syncing subscriptions with FreshRSS or Miniflux so users can keep feeds consistent across devices.

## Read-it-later

- Integrate with Wallabag or Linkwarden to save articles for later.
- Include extracted article text where possible, while retaining the original URL.

## Article extraction

- Extract readable article content from publisher pages when feeds provide only a headline or short excerpt.
- Make extraction optional and preserve the original source link.

## Android share-sheet capture

- Let users share links from other apps into Raven.
- Offer actions to save a shared link as a subscription, watch, bookmark, or read-later item.

## Notifications

- Notify users about new articles from selected feeds, watch changes, or keyword matches.
- Provide per-source controls to reduce unwanted notifications.

## Podcast support

- Recognize podcast RSS enclosures and present episodes in a player.
- Consider playback progress and background audio support.

## Local AI summaries

- Offer optional article summaries or topic tags through a user-configured local model such as Ollama.
- Make the feature opt-in and clearly explain what content is sent to the configured model.

## News discovery

- Consider GDELT as an optional source for global news discovery.
- Keep RSS and SearXNG as user-controlled sources and defaults.

## Opt-in peer-to-peer article sharing

- Cache article content locally after a user opens an article.
- Let users explicitly opt in to sharing eligible cached content with other Raven peers.
- When opening an article, try to find and retrieve a verified P2P copy first; if no copy is available or retrieval fails, load it from its original source as usual.
- Use a content hash as the stable identifier for shared content. A peer-discovery/content-routing layer can advertise which peers have a copy, while a separate Raven protocol transfers the content.
- Expire or unprovide content when it is removed locally, and add limits for cache size, download size, bandwidth, and background activity.
- Protect users with explicit controls for P2P participation, metered-network behavior, and clearing locally cached/shared data.
- Only share content the user is authorized to redistribute. Respect publisher copyright, license terms, and access controls; do not make paywalled or otherwise restricted full text shareable by default.
- Validate content hashes and metadata before storing or displaying received content.

### Possible networking building blocks

- Evaluate [`dart_libp2p`](https://pub.dev/packages/dart_libp2p) for peer connections, encrypted/authenticated transport, and NAT traversal.
- Evaluate [`dart_libp2p_kad_dht`](https://pub.dev/packages/dart_libp2p_kad_dht) for peer discovery and content-provider announcements.
- These packages provide networking and DHT primitives, not a complete article cache or sharing protocol. Raven would still need to define content identifiers, metadata, eligibility/permissions, request and transfer behavior, retention, and abuse controls.
- Prototype on supported mobile platforms before committing to this design; connectivity, background execution, battery use, and data usage need careful handling.

## Suggested implementation order

1. OPML import and export.
2. Article extraction.
3. Android share-sheet capture.
4. Prototype opt-in P2P article sharing and validate mobile-platform support.
