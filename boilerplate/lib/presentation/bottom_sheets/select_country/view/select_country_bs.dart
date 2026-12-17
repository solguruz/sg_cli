import 'package:fl_country_code_picker/fl_country_code_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:max_arch/core/constants/app_strings.dart';
import 'package:max_arch/core/constants/constants.dart';
import 'package:max_arch/core/theme/styling/app_colors.dart';
import 'package:max_arch/core/theme/text_style/app_text_styles.dart';
import 'package:max_arch/core/utils/extensions.dart';
import 'package:max_arch/presentation/bottom_sheets/select_country/logic/select_country_bloc.dart';
import 'package:max_arch/presentation/widgets/text_field/common_text_form_field.dart';

part 'widgets/list/item_select_country_list.dart';

part 'widgets/list/select_country_list.dart';

part 'widgets/search/select_country_search_bar.dart';

class SelectCountryBottomSheet extends StatefulWidget {
  const SelectCountryBottomSheet({super.key});

  @override
  State<SelectCountryBottomSheet> createState() => _SelectCountryState();
}

class _SelectCountryState extends State<SelectCountryBottomSheet> {
  late final bloc = context.selectCountryBloc;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.7,
      expand: false,
      builder: (context, scrollController) {
        return CustomScrollView(
          controller: scrollController,
          slivers: const [
            _SearchBar(),
            _CountryList(),
          ],
        );
      },
    );
  }
}
