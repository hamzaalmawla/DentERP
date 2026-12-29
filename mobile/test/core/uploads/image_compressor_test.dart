import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';

import 'upload_fakes.dart';

void main() {
  late Directory temp;
  late String source;
  late String target;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('compress_');
    source = pickedPhoto(temp).path;
    target = '${temp.path}/out.jpg';
  });

  tearDown(() => temp.deleteSync(recursive: true));

  test('a photo already small enough is written once at the sharpest step', () async {
    final encoder = FakeEncoder(1024 * 1024);
    final compressor = ImageCompressor(encoder: encoder);

    final size = await compressor.compress(source: source, target: target);

    expect(encoder.calls, [ImageCompressor.steps.first]);
    expect(size, lessThanOrEqualTo(defaultMaxUploadBytes));
    expect(File(target).lengthSync(), size);
  });

  test('compresses a 12 MB phone photo to 2 MB or less, stepping down', () async {
    final encoder = FakeEncoder(12 * 1024 * 1024);
    final compressor = ImageCompressor(encoder: encoder);

    final size = await compressor.compress(source: source, target: target);

    expect(size, lessThanOrEqualTo(2 * 1024 * 1024));
    expect(File(target).lengthSync(), lessThanOrEqualTo(2 * 1024 * 1024));
    expect(encoder.calls.length, greaterThan(1));
    expect(encoder.calls, ImageCompressor.steps.take(encoder.calls.length).toList());
  });

  test('the limit can be lower (the photo_max_mb setting)', () async {
    final compressor = ImageCompressor(
      encoder: FakeEncoder(4 * 1024 * 1024),
      maxBytes: 1024 * 1024,
    );

    final size = await compressor.compress(source: source, target: target);

    expect(size, lessThanOrEqualTo(1024 * 1024));
  });

  test('an image that cannot be made small enough fails and leaves no file', () async {
    final compressor = ImageCompressor(encoder: FakeEncoder(500 * 1024 * 1024));

    await expectLater(
      compressor.compress(source: source, target: target),
      throwsA(isA<ImageCompressionException>()),
    );
    expect(File(target).existsSync(), isFalse);
  });

  group('the canvas of a browser', () {
    test('has the shorter side of the step and keeps the shape', () {
      expect(canvasSize(4032, 3024, 2048), (2730, 2048));
      expect(canvasSize(3024, 4032, 2048), (2048, 2730));
    });

    test('never enlarges a small image', () {
      expect(canvasSize(800, 600, 2560), (800, 600));
    });

    test('stays under the largest canvas of an iPhone, also for a panorama', () {
      final (width, height) = canvasSize(16000, 3000, 2560);

      expect(width * height, lessThanOrEqualTo(maxCanvasPixels));
      expect(width / height, closeTo(16000 / 3000, 0.01));
    });
  });
}
