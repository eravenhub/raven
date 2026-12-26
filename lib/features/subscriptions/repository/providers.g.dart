// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(savePublisher)
final savePublisherProvider = SavePublisherFamily._();

final class SavePublisherProvider
    extends
        $FunctionalProvider<
          AsyncValue<Publisher>,
          Publisher,
          FutureOr<Publisher>
        >
    with $FutureModifier<Publisher>, $FutureProvider<Publisher> {
  SavePublisherProvider._({
    required SavePublisherFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'savePublisherProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$savePublisherHash();

  @override
  String toString() {
    return r'savePublisherProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Publisher> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Publisher> create(Ref ref) {
    final argument = this.argument as String;
    return savePublisher(ref, url: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SavePublisherProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$savePublisherHash() => r'c1b2fcf43d3275d98ee611055d8d9d6de90c2565';

final class SavePublisherFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Publisher>, String> {
  SavePublisherFamily._()
    : super(
        retry: null,
        name: r'savePublisherProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SavePublisherProvider call({required String url}) =>
      SavePublisherProvider._(argument: url, from: this);

  @override
  String toString() => r'savePublisherProvider';
}

@ProviderFor(saveRavenPublisher)
final saveRavenPublisherProvider = SaveRavenPublisherFamily._();

final class SaveRavenPublisherProvider
    extends
        $FunctionalProvider<
          AsyncValue<Publisher>,
          Publisher,
          FutureOr<Publisher>
        >
    with $FutureModifier<Publisher>, $FutureProvider<Publisher> {
  SaveRavenPublisherProvider._({
    required SaveRavenPublisherFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'saveRavenPublisherProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$saveRavenPublisherHash();

  @override
  String toString() {
    return r'saveRavenPublisherProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Publisher> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Publisher> create(Ref ref) {
    final argument = this.argument as String;
    return saveRavenPublisher(ref, url: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SaveRavenPublisherProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$saveRavenPublisherHash() =>
    r'8abdd6c0ea5f2dbe9a2abdc10ae0ad958339b08a';

final class SaveRavenPublisherFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Publisher>, String> {
  SaveRavenPublisherFamily._()
    : super(
        retry: null,
        name: r'saveRavenPublisherProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SaveRavenPublisherProvider call({required String url}) =>
      SaveRavenPublisherProvider._(argument: url, from: this);

  @override
  String toString() => r'saveRavenPublisherProvider';
}

@ProviderFor(saveRSSPublisher)
final saveRSSPublisherProvider = SaveRSSPublisherFamily._();

final class SaveRSSPublisherProvider
    extends
        $FunctionalProvider<
          AsyncValue<Publisher>,
          Publisher,
          FutureOr<Publisher>
        >
    with $FutureModifier<Publisher>, $FutureProvider<Publisher> {
  SaveRSSPublisherProvider._({
    required SaveRSSPublisherFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'saveRSSPublisherProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$saveRSSPublisherHash();

  @override
  String toString() {
    return r'saveRSSPublisherProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Publisher> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Publisher> create(Ref ref) {
    final argument = this.argument as String;
    return saveRSSPublisher(ref, url: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SaveRSSPublisherProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$saveRSSPublisherHash() => r'2515ad40393251f36597cbdc19d1b18a38987f80';

final class SaveRSSPublisherFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Publisher>, String> {
  SaveRSSPublisherFamily._()
    : super(
        retry: null,
        name: r'saveRSSPublisherProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SaveRSSPublisherProvider call({required String url}) =>
      SaveRSSPublisherProvider._(argument: url, from: this);

  @override
  String toString() => r'saveRSSPublisherProvider';
}

@ProviderFor(downloadWatch)
final downloadWatchProvider = DownloadWatchFamily._();

final class DownloadWatchProvider
    extends $FunctionalProvider<AsyncValue<Watch>, Watch, FutureOr<Watch>>
    with $FutureModifier<Watch>, $FutureProvider<Watch> {
  DownloadWatchProvider._({
    required DownloadWatchFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'downloadWatchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$downloadWatchHash();

  @override
  String toString() {
    return r'downloadWatchProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Watch> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Watch> create(Ref ref) {
    final argument = this.argument as String;
    return downloadWatch(ref, url: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DownloadWatchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$downloadWatchHash() => r'27d674a6f040812c2f99d8a0b3537ae1f64573fe';

final class DownloadWatchFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Watch>, String> {
  DownloadWatchFamily._()
    : super(
        retry: null,
        name: r'downloadWatchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DownloadWatchProvider call({required String url}) =>
      DownloadWatchProvider._(argument: url, from: this);

  @override
  String toString() => r'downloadWatchProvider';
}

@ProviderFor(downloadTrend)
final downloadTrendProvider = DownloadTrendFamily._();

final class DownloadTrendProvider
    extends $FunctionalProvider<AsyncValue<Trends>, Trends, FutureOr<Trends>>
    with $FutureModifier<Trends>, $FutureProvider<Trends> {
  DownloadTrendProvider._({
    required DownloadTrendFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'downloadTrendProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$downloadTrendHash();

  @override
  String toString() {
    return r'downloadTrendProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Trends> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Trends> create(Ref ref) {
    final argument = this.argument as String;
    return downloadTrend(ref, url: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DownloadTrendProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$downloadTrendHash() => r'597c475c8f2573afdb03998f10f840e5b5cff5d7';

final class DownloadTrendFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Trends>, String> {
  DownloadTrendFamily._()
    : super(
        retry: null,
        name: r'downloadTrendProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DownloadTrendProvider call({required String url}) =>
      DownloadTrendProvider._(argument: url, from: this);

  @override
  String toString() => r'downloadTrendProvider';
}
