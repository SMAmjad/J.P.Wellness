
import 'package:flutter/material.dart';

import 'colors.dart';

Widget customMultiModelHeaderText(String text){
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 4),
    child: Text(
      text,
      style: const TextStyle(
        color: MyColors.newPrimaryColor,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

Widget customAppBarText({required String text,bool gravityStart = false,}){
  return customGlobalText(text: text, color: MyColors.mainSecondaryColor, fontSize: 25, fontWeight: FontWeight.w700,gravityStart: gravityStart);
}

Widget customHeadingText({required String text, bool gravityStart = false, double fontSize = 22, bool isUnderline = false,double? lineHeight, int? maxLines , FontWeight? fontWeight}){
  return customGlobalText(text: text, color: MyColors.mainSecondaryColor, fontSize: fontSize,fontWeight: fontWeight ?? FontWeight.w600,lineHeight: lineHeight, maxLines: maxLines, gravityStart: gravityStart, isUnderline: isUnderline);
}

Widget customDescriptionText({required String text, bool gravityStart = false, double fontSize = 16, bool isUnderline = false, FontWeight? fontWeight, double? lineHeight, int? maxLines}){
  return customGlobalText(text: text, color: MyColors.mainSecondaryColor, fontSize: fontSize,lineHeight: lineHeight, maxLines: maxLines, gravityStart: gravityStart, isUnderline: isUnderline, fontWeight: fontWeight ?? FontWeight.w400);
}

Widget customGlobalText({required String text, required Color color, required double fontSize,bool gravityStart = false, bool isUnderline = false, FontWeight? fontWeight,double? lineHeight, int? maxLines}){
  return Text(text,
      textAlign: gravityStart ? TextAlign.start : TextAlign.center,
      overflow: TextOverflow.ellipsis,
      maxLines: maxLines ?? 1,
      style: TextStyle(
          decoration: isUnderline ? TextDecoration.underline : null,
          fontSize: fontSize,
          color: color,
          // fontFamily: 'InknutAntiqua',
          fontWeight: fontWeight ?? FontWeight.bold,
          height: lineHeight ?? 0.0
        // fontWeight: isBold ? FontWeight.bold : FontWeight.normal
      ));
}


Widget customTextField(TextEditingController textCtrl, String hintText, {dynamic prefixIcon , dynamic suffixIcon, bool obscureText = false,Function(String)? onChanged,TextInputType? textInputType, bool enabled = true, bool readOnly = false, int maxLines = 1}){
  return TextFormField(
      maxLines: maxLines,
      style: TextStyle(
        color: Colors.black, // Set your desired color for disabled text
      ),
      readOnly: readOnly,
      enabled: enabled,
      obscureText: obscureText,
      controller: textCtrl,
      onChanged: onChanged,
      keyboardType: textInputType,
      decoration: InputDecoration(
          prefixIcon:  prefixIcon != null ? Padding(padding: EdgeInsets.all(15),child: prefixIcon,) : null,
          suffixIcon: suffixIcon != null ? Padding(padding: EdgeInsets.all(15),child: suffixIcon,) : null,
          filled: true,
          fillColor: MyColors.textFieldFillColor,
          hintText: hintText,
          hintStyle: TextStyle(color: MyColors.textFieldBorderColor,fontWeight: FontWeight.w500),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: MyColors.textFieldBorderColor,width: .2),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: MyColors.textFieldBorderColor,width: .2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: MyColors.textFieldBorderColor,width: .2),
          ),),
  );
}