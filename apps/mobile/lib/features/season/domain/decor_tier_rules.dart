import '../../../core/season/season.dart';

/// What decides the first guess at a phone's strength. Memory is what the
/// system reports, always a little under the size on the box.
class PhoneSpecs {
  const PhoneSpecs({
    required this.memoryMb,
    required this.cores,
    this.lowMemory = false,
    this.apple = false,
  });

  final int memoryMb;
  final int cores;

  /// Android's own "low RAM device" mark.
  final bool lowMemory;
  final bool apple;
}

/// 3 GB Android phones report under this, 4 GB ones over it.
const _stillBelowMb = 3400;

/// 6 GB Android phones report under this, 8 GB ones over it.
const _lightBelowMb = 6200;

/// iPhones with 4 GB report over this.
const _appleLightBelowMb = 3400;

/// The first guess; real frames can only lower it. Unknown specs get the
/// middle one.
DecorTier tierFor(PhoneSpecs? specs) {
  if (specs == null) return DecorTier.light;
  if (specs.apple) {
    return specs.memoryMb < _appleLightBelowMb
        ? DecorTier.light
        : DecorTier.full;
  }
  if (specs.lowMemory || specs.memoryMb < _stillBelowMb || specs.cores <= 4) {
    return DecorTier.still;
  }
  return specs.memoryMb < _lightBelowMb ? DecorTier.light : DecorTier.full;
}

DecorTier lowerTier(DecorTier tier) => switch (tier) {
  DecorTier.full => DecorTier.light,
  DecorTier.light || DecorTier.still => DecorTier.still,
};

/// The lowered tier of one holiday, as kept on the phone. It holds until that
/// holiday ends, so the scene does not come and go.
String encodeTierCap(String periodId, DecorTier tier) =>
    '$periodId=${tier.name}';

DecorTier? decodeTierCap(String? stored, String periodId) {
  final prefix = '$periodId=';
  if (stored == null || !stored.startsWith(prefix)) return null;
  final name = stored.substring(prefix.length);
  return DecorTier.values.where((tier) => tier.name == name).firstOrNull;
}
