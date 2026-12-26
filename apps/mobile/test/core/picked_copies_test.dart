import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/features/profile/data/gallery_avatar_picker.dart';
import 'package:mobile/features/profile/domain/avatar_picker.dart';
import 'package:mobile/features/transaction_import/data/platform_import_file_picker.dart';

final class _Statement extends PlatformFile {
  @override
  String get name => 'statement.csv';

  @override
  Future<Uint8List> readAsBytes() async => Uint8List.fromList([1, 2, 3]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Files extends FilePickerPlatform {
  int cleared = 0;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => _Statement();

  @override
  Future<void> clearTemporaryFiles() async => cleared++;
}

class _Photos extends Fake implements ImagePicker {
  _Photos(this.copy);
  final File copy;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async => XFile(copy.path);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'MOB-P6-023 the copy of a picked statement is not left behind',
    () async {
      final files = _Files();
      FilePickerPlatform.instance = files;
      final picked = await PlatformImportFilePicker().pick();
      expect(picked!.bytes, [1, 2, 3]);
      expect(files.cleared, 1);
    },
  );

  test('MOB-P6-023 the copy of a picked photo is not left behind', () async {
    final dir = await Directory.systemTemp.createTemp('freeva-photo');
    addTearDown(() => dir.delete(recursive: true));
    final copy = await File('${dir.path}/photo.jpg').writeAsBytes([4, 5]);
    final bytes = await GalleryAvatarPicker(picker: _Photos(copy))
        .pick(AvatarSource.library);
    expect(bytes, [4, 5]);
    expect(await copy.exists(), isFalse);
  });
}
