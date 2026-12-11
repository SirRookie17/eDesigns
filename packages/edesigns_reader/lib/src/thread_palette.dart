// GENERATED from the Brother PEC thread palette (64 entries, index 1-64).
// Do not edit by hand; index 0 is intentionally unused (PEC has no color 0).
import 'models.dart';

const List<ThreadColor?> kPecThreadPalette = [
  null, // index 0 unused
  ThreadColor(paletteIndex: 1, name: 'Prussian Blue', hex: '#0e1f7c'),
  ThreadColor(paletteIndex: 2, name: 'Blue', hex: '#0a55a3'),
  ThreadColor(paletteIndex: 3, name: 'Teal Green', hex: '#008777'),
  ThreadColor(paletteIndex: 4, name: 'Cornflower Blue', hex: '#4b6baf'),
  ThreadColor(paletteIndex: 5, name: 'Red', hex: '#ed171f'),
  ThreadColor(paletteIndex: 6, name: 'Reddish Brown', hex: '#d15c00'),
  ThreadColor(paletteIndex: 7, name: 'Magenta', hex: '#913697'),
  ThreadColor(paletteIndex: 8, name: 'Light Lilac', hex: '#e49acb'),
  ThreadColor(paletteIndex: 9, name: 'Lilac', hex: '#915fac'),
  ThreadColor(paletteIndex: 10, name: 'Mint Green', hex: '#9ed67d'),
  ThreadColor(paletteIndex: 11, name: 'Deep Gold', hex: '#e8a900'),
  ThreadColor(paletteIndex: 12, name: 'Orange', hex: '#feba35'),
  ThreadColor(paletteIndex: 13, name: 'Yellow', hex: '#ffff00'),
  ThreadColor(paletteIndex: 14, name: 'Lime Green', hex: '#70bc1f'),
  ThreadColor(paletteIndex: 15, name: 'Brass', hex: '#ba9800'),
  ThreadColor(paletteIndex: 16, name: 'Silver', hex: '#a8a8a8'),
  ThreadColor(paletteIndex: 17, name: 'Russet Brown', hex: '#7d6f00'),
  ThreadColor(paletteIndex: 18, name: 'Cream Brown', hex: '#ffffb3'),
  ThreadColor(paletteIndex: 19, name: 'Pewter', hex: '#4f5556'),
  ThreadColor(paletteIndex: 20, name: 'Black', hex: '#000000'),
  ThreadColor(paletteIndex: 21, name: 'Ultramarine', hex: '#0b3d91'),
  ThreadColor(paletteIndex: 22, name: 'Royal Purple', hex: '#770176'),
  ThreadColor(paletteIndex: 23, name: 'Dark Gray', hex: '#293133'),
  ThreadColor(paletteIndex: 24, name: 'Dark Brown', hex: '#2a1301'),
  ThreadColor(paletteIndex: 25, name: 'Deep Rose', hex: '#f64a8a'),
  ThreadColor(paletteIndex: 26, name: 'Light Brown', hex: '#b27624'),
  ThreadColor(paletteIndex: 27, name: 'Salmon Pink', hex: '#fcbbc5'),
  ThreadColor(paletteIndex: 28, name: 'Vermilion', hex: '#fe370f'),
  ThreadColor(paletteIndex: 29, name: 'White', hex: '#f0f0f0'),
  ThreadColor(paletteIndex: 30, name: 'Violet', hex: '#6a1c8a'),
  ThreadColor(paletteIndex: 31, name: 'Seacrest', hex: '#a8ddc4'),
  ThreadColor(paletteIndex: 32, name: 'Sky Blue', hex: '#2584bb'),
  ThreadColor(paletteIndex: 33, name: 'Pumpkin', hex: '#feb343'),
  ThreadColor(paletteIndex: 34, name: 'Cream Yellow', hex: '#fff36b'),
  ThreadColor(paletteIndex: 35, name: 'Khaki', hex: '#d0a660'),
  ThreadColor(paletteIndex: 36, name: 'Clay Brown', hex: '#d15400'),
  ThreadColor(paletteIndex: 37, name: 'Leaf Green', hex: '#66ba49'),
  ThreadColor(paletteIndex: 38, name: 'Peacock Blue', hex: '#134a46'),
  ThreadColor(paletteIndex: 39, name: 'Gray', hex: '#878787'),
  ThreadColor(paletteIndex: 40, name: 'Warm Gray', hex: '#d8ccc6'),
  ThreadColor(paletteIndex: 41, name: 'Dark Olive', hex: '#435607'),
  ThreadColor(paletteIndex: 42, name: 'Flesh Pink', hex: '#fdd9de'),
  ThreadColor(paletteIndex: 43, name: 'Pink', hex: '#f993bc'),
  ThreadColor(paletteIndex: 44, name: 'Deep Green', hex: '#003822'),
  ThreadColor(paletteIndex: 45, name: 'Lavender', hex: '#b2afd4'),
  ThreadColor(paletteIndex: 46, name: 'Wisteria Violet', hex: '#686ab0'),
  ThreadColor(paletteIndex: 47, name: 'Beige', hex: '#efe3b9'),
  ThreadColor(paletteIndex: 48, name: 'Carmine', hex: '#f73866'),
  ThreadColor(paletteIndex: 49, name: 'Amber Red', hex: '#b54b64'),
  ThreadColor(paletteIndex: 50, name: 'Olive Green', hex: '#132b1a'),
  ThreadColor(paletteIndex: 51, name: 'Dark Fuchsia', hex: '#c70156'),
  ThreadColor(paletteIndex: 52, name: 'Tangerine', hex: '#fe9e32'),
  ThreadColor(paletteIndex: 53, name: 'Light Blue', hex: '#a8deeb'),
  ThreadColor(paletteIndex: 54, name: 'Emerald Green', hex: '#00673e'),
  ThreadColor(paletteIndex: 55, name: 'Purple', hex: '#4e2990'),
  ThreadColor(paletteIndex: 56, name: 'Moss Green', hex: '#2f7e20'),
  ThreadColor(paletteIndex: 57, name: 'Flesh Pink', hex: '#ffcccc'),
  ThreadColor(paletteIndex: 58, name: 'Harvest Gold', hex: '#ffd911'),
  ThreadColor(paletteIndex: 59, name: 'Electric Blue', hex: '#095ba6'),
  ThreadColor(paletteIndex: 60, name: 'Lemon Yellow', hex: '#f0f970'),
  ThreadColor(paletteIndex: 61, name: 'Fresh Green', hex: '#e3f35b'),
  ThreadColor(paletteIndex: 62, name: 'Orange', hex: '#ff9900'),
  ThreadColor(paletteIndex: 63, name: 'Cream Yellow', hex: '#fff08d'),
  ThreadColor(paletteIndex: 64, name: 'Applique', hex: '#ffc8c8'),
];

/// Looks up a thread by its raw PEC color byte. The palette has 64 real
/// entries (index 1-64); this wraps any byte into that range the same
/// way the machine does, so it never throws on an out-of-range value.
ThreadColor pecThreadForByte(int byte) {
  const paletteSize = 64;
  final resolved = ((byte - 1) % paletteSize + paletteSize) % paletteSize + 1;
  return kPecThreadPalette[resolved]!;
}
