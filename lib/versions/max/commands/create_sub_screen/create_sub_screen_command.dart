part of '../../max.dart';

void _createSubScreenStructure() {
  // Prepare route data
  final prepared = _prepareRouteData();
  if (!prepared) return;

  final isAlreadyExists = _checkExistingRoute(parentPageName: _parentPageName);
  if (isAlreadyExists) {
    ConsoleLogger.error('Route already exists');
    return;
  }
  _moduleName = getModuleName();
  _role = '';

  _toBeCreated = 'screen';
  _pagePathType = 'screens';

  _parentContentPath = 'lib/presentation/$_pagePathType/$_parentPageName';
  _contentPath = '$_parentContentPath/sub_screens/$_pageName';
  _logicPath = '$_contentPath/logic';
  _viewPath = '$_contentPath/view';
  _widgetsPath = '$_viewPath/widgets';

  // Create directories
  createDirectory(_contentPath);
  createDirectory(_logicPath);
  createDirectory(_viewPath);
  createDirectory(_widgetsPath);

  // import lines of view and bloc for appRoutes and route names
  _preparePageImports();
  // adding contents in appRoutes
  _addSubRouteData(subPageName: _pageName, parentPageName: _parentPageName);
  // adding contents in route names
  _addRouteName(parentPageName: _parentPageName);

  // Create BLoC, Event and State files
  createFile('$_logicPath/${_pageName}_bloc.dart', _generateBlocContent(_pageName));
  createFile('$_logicPath/${_pageName}_event.dart', _generateEventContent(_pageName));
  createFile('$_logicPath/${_pageName}_state.dart', _generateStateContent(_pageName));

  // Create View file
  createFile('$_viewPath/${_pageName}_$_toBeCreated.dart', _generateScreenContent(_pageName));

  // Add route info in config file
  _addSubScreenRouteToConfig();

  ConsoleLogger.success('$_pagePathType structure for "$_pageName" created successfully!');
}
