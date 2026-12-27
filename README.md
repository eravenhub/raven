# raven
Newsreader

This app uses APIs and web scraping to fetch news articles.

## Features
- Multiple sources
- Category selection
- Translation (needs LibreTranslate instance)
- No ads / paywalls


## Installation
Get it on
- [![IzzyOnDroid](https://img.shields.io/endpoint?url=https://apt.izzysoft.de/fdroid/api/v1/shield/kshib.raven)](https://apt.izzysoft.de/fdroid/index/apk/kshib.raven)
- [![F-Droid Version](https://img.shields.io/f-droid/v/kshib.raven?color=blue&label=F-Droid)](https://f-droid.org/en/packages/kshib.raven)
- [![Github releases](https://img.shields.io/github/v/release/ksh-b/raven?label=Github)](https://github.com/ksh-b/raven/releases/latest)
- Or via [Obtanium](https://github.com/ImranR98/Obtainium)
- [Github actions](https://github.com/ksh-b/raven/actions)

## Screenshots
<table>
  <tr>
    <td><a href="https://github.com/ksh-b/raven/blob/master/fastlane/metadata/android/en-US/images/phoneScreenshots/1.png"><img src="https://github.com/ksh-b/raven/blob/master/fastlane/metadata/android/en-US/images/phoneScreenshots/1.png?raw=true" width="200"  alt="Feed"></a></td>
    <td><a href="https://github.com/ksh-b/raven/blob/master/fastlane/metadata/android/en-US/images/phoneScreenshots/2.png"><img src="https://github.com/ksh-b/raven/blob/master/fastlane/metadata/android/en-US/images/phoneScreenshots/2.png?raw=true" width="200"  alt="Subscriptions"></a></td>
    <td><a href="https://github.com/ksh-b/raven/blob/master/fastlane/metadata/android/en-US/images/phoneScreenshots/3.png"><img src="https://github.com/ksh-b/raven/blob/master/fastlane/metadata/android/en-US/images/phoneScreenshots/3.png?raw=true" width="200"  alt="Settings"></a></td>
  </tr>
</table>
<table>
  <tr>
    <td><a href="https://github.com/ksh-b/raven/blob/master/fastlane/metadata/android/en-US/images/phoneScreenshots/4.png"><img src="https://github.com/ksh-b/raven/blob/master/fastlane/metadata/android/en-US/images/phoneScreenshots/4.png?raw=true" width="300"  alt="English Article"></a></td>
    <td><a href="https://github.com/ksh-b/raven/blob/master/fastlane/metadata/android/en-US/images/phoneScreenshots/5.png"><img src="https://github.com/ksh-b/raven/blob/master/fastlane/metadata/android/en-US/images/phoneScreenshots/5.png?raw=true" width="300"  alt="Translated Article"></a></td>
  </tr>
</table>

## Status
Thank you for your interest in this project! Please note that this project is maintained in my spare time, so updates and new features may not be as frequent.
Due to multiple requests for including various sources directly within the app, I made the decision to remove all built-in sources starting with version 1.0.0. This change simplifies maintenance and allows users to create and manage their own sources independently.<br>
For a quick start on adding and managing your own sources, please refer to guide in [klaws](https://github.com/eravenhub/klaws/blob/master/docs/source-json.md). Please do not create further issues for adding new sources. If you have any questions feel free to reach out.

## Contributing
All contributions are welcome! Please read [contributing.md](https://github.com/ksh-b/raven/blob/master/contributing.md) if you are interested.

## Tests

Run the full deterministic test suite:

```sh
flutter test
```

Collect LCOV coverage locally:

```sh
flutter test --coverage
```

Coverage is written to `coverage/lcov.info`. CI uploads the same report as a
`flutter-coverage` artifact.

## License
GNU GPLv3
