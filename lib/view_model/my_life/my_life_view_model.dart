import 'dart:async';
import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:camera/camera.dart';
import 'package:carousel_slider/carousel_controller.dart';
import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:do_x/constants/enum/overlay_type.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/repository/client/error_handler.dart';
import 'package:do_x/router/app_router.gr.dart';
import 'package:do_x/screen/modal/crop_image_modal.dart';
import 'package:do_x/services/my_life/my_life_service.dart';
import 'package:do_x/services/my_life/upload_service.dart';
import 'package:do_x/services/temp_file_service.dart';
import 'package:do_x/store/app_data.dart';
import 'package:do_x/utils/logger.dart';
import 'package:do_x/view_model/core/core_view_model.dart';
import 'package:do_x/view_model/my_life/overlays.mixin.dart';
import 'package:do_x/widgets/dialog/app_modal.dart';
import 'package:do_x/widgets/do_camera.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_sficon/flutter_sficon.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class MyLifeViewModel extends CoreViewModel with MyLifeOverlays {
  late final MyLifeService _myLifeService;
  late final UploadService _uploadService;

  @override
  void initState() {
    _myLifeService = context.read<MyLifeService>();
    _uploadService = context.read<UploadService>();
    super.initState();
  }

  final cameraKey = GlobalKey();

  DoCameraState? get _cameraState => cameraKey.currentState as DoCameraState?;

  Uint8List? _croppedImage;
  Uint8List? get croppedImage => _croppedImage;

  late final carouselController = CarouselSliderController();

  bool _isPickingFile = false;
  bool get isPickingFile => _isPickingFile;

  late final _picker = ImagePicker();

  Uint8List? _videoCroped;
  Uint8List? get videoCroped => _videoCroped;

  FlashMode get flashMode => _cameraState?.flashMode ?? FlashMode.off;

  void _setPickingFile(bool value) {
    _isPickingFile = value;
    notifyListenersSafe();
  }

  Future<void> pickPhoto() async {
    _setPickingFile(true);
    final xFile = await _picker.pickImage(source: ImageSource.gallery);
    _setPickingFile(false);
    if (xFile == null) return;

    final imageData = await xFile.readAsBytes();
    unawaited(tempFileService.delete(xFile.path));
    if (!context.mounted) return;
    _openCropImage(imageData);
  }

  Future<void> pickVideo() async {
    _setPickingFile(true);
    final xFile = await _picker.pickVideo(source: ImageSource.gallery);
    _setPickingFile(false);
    if (xFile == null) return;
    if (!context.mounted) {
      unawaited(tempFileService.delete(xFile.path));
      return;
    }

    final result = await context.router.push<List<dynamic>?>(
      TrimmerRoute(file: File(xFile.path)),
    );
    // The trimmer has made its own copy by now; the picked one is done with.
    unawaited(tempFileService.delete(xFile.path));
    if (result == null) return;
    final [videoPath, coverData] = result;
    if (videoPath == null) {
      if (!context.mounted) return;
      showErrorMessage(context, message: "Can't export video!");
      return;
    }
    if (coverData == null) {
      unawaited(tempFileService.delete(videoPath));
      if (!context.mounted) return;
      showErrorMessage(context, message: "Can't get video thumbnail!");
      return;
    }
    _croppedImage = coverData;
    _videoCroped = await File(videoPath).readAsBytes();
    unawaited(tempFileService.delete(videoPath));
    notifyListenersSafe();
  }

  void _openCropImage(Uint8List image) {
    showAppBottomSheet<void>(
      context,
      enableDrag: false,
      scrollable: false,
      builder: (_) => CropImageModal(onCropped: _onCropped, image: image),
    );
  }

  void startUpload() async {
    if (_croppedImage == null) {
      showErrorMessage(context, message: "Thumbnail is not set!");
      return;
    }
    if (_videoCroped != null) {
      _postVideo();
      return;
    }
    _postImage();
  }

  void cancelUpload() {
    cancelRequest("upload");
    setBusy(false);
    _clearInput();
  }

  void showOverlaysModal() {
    showAppBottomSheet<void>(
      context,
      builder: (BuildContext context) {
        return Align(
          alignment: Alignment.topCenter,
          child: Wrap(
            runSpacing: 15,
            spacing: 8,
            children: [
              ...OverlayType.values.mapIndexed((index, type) {
                return TextButton(
                  style: ButtonStyle(
                    backgroundColor: WidgetStatePropertyAll(
                      context.theme.colorScheme.primaryContainer,
                    ), //
                  ),
                  onPressed: () {
                    carouselController.jumpToPage(index);
                    context.pop();
                  },
                  child: switch (type) {
                    OverlayType.standard => Text("Aa Text"),
                    OverlayType.review => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SFIcon(
                          SFIcons.sf_star_fill,
                          fontSize: 16,
                          color: Colors.amber, //
                        ),
                        SizedBox(width: 4),
                        Text("Review"),
                      ],
                    ),
                    // OverlayType.music =>
                    OverlayType.location => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_on),
                        SizedBox(width: 4),
                        Text("Location"),
                      ],
                    ),
                    OverlayType.weather => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SFIcon(SFIcons.sf_sun_max_fill, fontSize: 16),
                        SizedBox(width: 4),
                        Text("Weather"),
                      ],
                    ),
                    OverlayType.time => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SFIcon(SFIcons.sf_clock, fontSize: 16),
                        SizedBox(width: 4),
                        Text("Time"),
                      ],
                    ),
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Future<Result<UploadedFile>> _uploadImage(CancelToken token) async {
    final imgData = await FlutterImageCompress.compressWithList(
      _croppedImage!, //
      minWidth: 1020,
      minHeight: 1020,
      format: CompressFormat.webp,
    );
    final uploadRes = await _uploadService.uploadImage(
      data: imgData, //
      user: appData.user!,
      cancelToken: token,
    );
    logger.d("thumbnailUrl: ${uploadRes.data?.url}");
    return uploadRes;
  }

  Future<Result<UploadedFile>> _uploadVideo(
    Uint8List videoCompressed,
    CancelToken token,
  ) async {
    logger.d(
      "upload video size: ${(videoCompressed.lengthInBytes / 1024 / 1024).toStringAsFixed(2)} MB",
    );
    final uploadRes = await _uploadService.uploadVideo(
      data: videoCompressed, //
      user: appData.user!,
      cancelToken: token,
    );
    logger.d("videoUrl: ${uploadRes.data?.url}");
    return uploadRes;
  }

  Future<void> _postImage() async {
    renewCancelToken("upload image");
    setBusy(true);

    // Cancelled by the user, or by the next upload taking over: either way what
    // is on screen by now is no longer this one's.
    final token = cancelToken;
    final upload = await _uploadImage(token);
    if (token.isCancelled) return;
    if (upload.isError) {
      setBusy(false);
      // ignore: use_build_context_synchronously
      showAppError(context, upload.error, onRetry: _postImage);
      return;
    }
    final thumbnail = upload.data;

    final resPost = await _myLifeService.postImage(
      thumbnail?.url, //
      md5: thumbnail?.md5,
      overlayType: OverlayType.options[overlayIndex],
      user: appData.user!,
      cancelToken: token,
      caption: caption,
      reviewCaption: reviewCaption,
      reviewRating: reviewRating,
      currentTime: currentTime,
      weather: weatherData,
      locationName: currentLocation,
      textColor: overlayTextColor,
      bgColors: [overlayBgColor, overlayBgColor],
    );
    if (token.isCancelled) return;
    setBusy(false);
    if (resPost.isError) {
      showAppError(
        // ignore: use_build_context_synchronously
        context,
        resPost.error,
        onRetry: () => _postImage(),
      );
      return;
    }
    if (!context.mounted) return;
    _clearInput();
    showErrorMessage(context, message: "Post photo success!");
  }

  Future<void> _postVideo() async {
    if (videoCroped == null) {
      return;
    }
    renewCancelToken("upload video");
    setBusy(true);

    final token = cancelToken;
    final uploads = await Future.wait([
      _uploadImage(token), //
      _uploadVideo(videoCroped!, token),
    ]);
    if (token.isCancelled) return;
    final failed = uploads.firstWhereOrNull((upload) => upload.isError);
    if (failed != null) {
      setBusy(false);
      // ignore: use_build_context_synchronously
      showAppError(context, failed.error, onRetry: _postVideo);
      return;
    }
    final [thumbnail, video] = [for (final upload in uploads) upload.data];

    final resPost = await _myLifeService.postVideo(
      overlayType: OverlayType.values[overlayIndex],
      user: appData.user!,
      cancelToken: token,
      thumbnailUrl: thumbnail?.url, //
      videoUrl: video?.url,
      // The moment is identified by the video it carries, not by its cover.
      md5: video?.md5,
      caption: caption,
      reviewCaption: reviewCaption,
      reviewRating: reviewRating,
      currentTime: currentTime,
      weather: weatherData,
      locationName: currentLocation,
      textColor: overlayTextColor,
      bgColors: [overlayBgColor, overlayBgColor],
    );
    if (token.isCancelled) return;
    setBusy(false);
    if (resPost.isError) {
      showAppError(
        // ignore: use_build_context_synchronously
        context,
        resPost.error,
        onRetry: () => _postVideo(),
      );
      return;
    }
    if (!context.mounted) return;
    _clearInput();
    showErrorMessage(context, message: "Post video success!");
  }

  void _clearInput() {
    _croppedImage = null;
    clearOverlayInput();
    _videoCroped = null;
    notifyListenersSafe();
  }

  void _onCropped(Uint8List imgData) async {
    _croppedImage = imgData;
    // Only now is the photo chosen: a video waiting to be sent stays one if the
    // crop sheet is closed instead.
    _videoCroped = null;
    notifyListenersSafe();
  }

  void capture() async {
    final dataImg = await _cameraState?.takePicture();
    if (dataImg == null) return;
    _croppedImage = dataImg;
    notifyListenersSafe();
  }

  void toggleFlash() async {
    await _cameraState?.toggleFlashMode();
    notifyListenersSafe();
  }

  void switchCamera() {
    _cameraState?.switchCamera();
  }
}
