import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/uploads/picked_copy.dart';

import 'upload_fakes.dart';

void main() {
  late Directory phone;
  late Directory cache;

  setUp(() {
    phone = Directory.systemTemp.createTempSync('picked_');
    cache = Directory('${phone.path}/cache')..createSync();
  });
  tearDown(() => phone.deleteSync(recursive: true));

  Future<void> delete(String path) => deletePickedCopy(path, roots: [cache]);

  test("the camera's copy is deleted, and the cache stays", () async {
    final copy = pickedPhoto(cache);
    await delete(copy.path);
    expect(copy.existsSync(), isFalse);
    expect(cache.existsSync(), isTrue);
  });

  test("the gallery's copy goes with the folder made for it", () async {
    final folder = Directory('${cache.path}/0f3a')..createSync();
    await delete(pickedPhoto(folder).path);
    expect(folder.existsSync(), isFalse);
  });

  test('a folder with something else in it stays', () async {
    final folder = Directory('${cache.path}/shared')..createSync();
    final other = pickedPhoto(folder, 'other.jpg');
    await delete(pickedPhoto(folder).path);
    expect(folder.listSync().map((f) => f.uri.pathSegments.last), [
      other.uri.pathSegments.last,
    ]);
  });

  test("the gallery's original is never deleted", () async {
    final gallery = Directory('${phone.path}/DCIM')..createSync();
    // Its path only begins like the one of the cache.
    final alike = Directory('${phone.path}/cache_of_the_gallery')..createSync();
    final originals = [pickedPhoto(gallery), pickedPhoto(alike)];
    for (final original in originals) {
      await delete(original.path);
      await delete('${cache.path}/../${original.parent.uri.pathSegments[original.parent.uri.pathSegments.length - 2]}/IMG_0001.jpg');
      expect(original.existsSync(), isTrue);
    }
  });

  test('a copy that is gone, or a cache that is not there, is no error', () async {
    await delete('${cache.path}/gone.jpg');
    final original = pickedPhoto(phone);
    await deletePickedCopy(original.path, roots: [Directory('${phone.path}/none')]);
    expect(original.existsSync(), isTrue);
  });
}
