part of '../max.dart';

void _preparePageImports() {
  String roleType = '';
  if (_role.isNotEmpty) {
    roleType = '$_role/';
  }
  _viewImport = "import 'package:$_moduleName/$_contentPath/view/${_pageName}_$_toBeCreated.dart';".replaceAll('lib/', '');
  _blocImport = "import 'package:$_moduleName/$_contentPath/logic/${_pageName}_bloc.dart';".replaceAll('lib/', '');
}
