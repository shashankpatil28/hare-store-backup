import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../config/colors.dart';
import '../config/dimens.dart';
import '../main.dart';
import 'my_widgets.dart';

class ImageSelection extends StatelessWidget {
  final Function onPressedCamera, onPressedGallery;

  const ImageSelection(
      {super.key,
      required this.onPressedCamera,
      required this.onPressedGallery});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          vertical: deviceHeight * 0.01, horizontal: deviceWidth * 0.01),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(deviceAverageSize * 0.05),
            topRight: Radius.circular(deviceAverageSize * 0.05),
          ),
          color: colorMainBackground),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: deviceWidth * 0.12,
            child: Divider(
              color: colorPrimary,
              thickness: deviceHeight * 0.0035,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 1,
                child: CustomRoundedButton(
                  context,
                  languages.camera.toUpperCase(),
                  () {
                    onPressedCamera();
                  },
                  bgColor: colorPrimary,
                  maxLine: 1,
                  textAlign: TextAlign.center,
                  textSize: textSizeRegular,
                  textColor: colorWhite,
                  fontWeight: FontWeight.w700,
                  minHeight: commonBtnHeightSmall,
                  setBorder: false,
                  minWidth: 0.4,
                  icon: const Icon(
                    Icons.camera_alt,
                    color: colorWhite,
                  ),
                  margin: EdgeInsetsDirectional.only(
                      start: deviceWidth * 0.04,
                      end: deviceWidth * 0.04,
                      top: deviceHeight * 0.015,
                      bottom: deviceHeight * 0.015),
                ),
              ),
              Expanded(
                flex: 1,
                child: CustomRoundedButton(
                  context,
                  languages.gallery.toUpperCase(),
                  () {
                    onPressedGallery();
                  },
                  bgColor: colorPrimary,
                  maxLine: 1,
                  textAlign: TextAlign.center,
                  textSize: textSizeRegular,
                  textColor: colorWhite,
                  fontWeight: FontWeight.w700,
                  minHeight: commonBtnHeightSmall,
                  setBorder: false,
                  minWidth: 0.4,
                  icon: const Icon(
                    Icons.photo_library_rounded,
                    color: colorWhite,
                  ),
                  margin: EdgeInsetsDirectional.only(
                      start: deviceWidth * 0.04,
                      end: deviceWidth * 0.04,
                      top: deviceHeight * 0.015,
                      bottom: deviceHeight * 0.015),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<File?> _getImage(
    BuildContext context, bool isCamera, String toolbarTitle) async {
  CroppedFile? croppedFile;
  var pickedFile = await ImagePicker()
      .pickImage(source: isCamera ? ImageSource.camera : ImageSource.gallery);

  if (pickedFile != null) {
    croppedFile = (await ImageCropper().cropImage(
      sourcePath: pickedFile.path,
      aspectRatioPresets: [
        CropAspectRatioPreset.square,
        CropAspectRatioPreset.ratio3x2,
        CropAspectRatioPreset.original,
        CropAspectRatioPreset.ratio4x3,
        CropAspectRatioPreset.ratio16x9
      ],
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: toolbarTitle,
          toolbarColor: colorPrimary,
          toolbarWidgetColor: colorWhite,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false,
        ),
        IOSUiSettings(minimumAspectRatio: 1.0),
      ],
    ));
  }
  return File(croppedFile != null ? croppedFile.path : "");
}

selectImgFromCameraOrGallery(
    BuildContext context, Function(File file) fileCallback) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) {
      return ImageSelection(
        onPressedCamera: () {
          Navigator.pop(context);
          _getImage(context, true, languages.cropper).then((value) {
            if (value != null && value.existsSync()) {
              fileCallback(value);
            }
          });
        },
        onPressedGallery: () {
          Navigator.pop(context);
          _getImage(context, false, languages.cropper).then((value) {
            if (value != null && value.existsSync()) {
              fileCallback(value);
            }
          });
        },
      );
    },
  );
}

Future<File?> compressImage(File file) async {
  final filePath = file.absolute.path;
  final lastIndex = filePath.lastIndexOf(RegExp(r'.jp'));
  final splitted = filePath.substring(0, (lastIndex));
  final outPath = "${splitted}_out${filePath.substring(lastIndex)}";
  final compressedImage = await FlutterImageCompress.compressAndGetFile(
      filePath, outPath,
      quality: 85);
  return compressedImage != null ? File(compressedImage.path) : null;
}
