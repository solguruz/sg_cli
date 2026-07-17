part of '../../select_country_bs.dart';

class _SearchBar extends StatelessWidget {
  const _SearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return PinnedHeaderSliver(
      child: Container(
        color: context.colors.shadesWhite,
        padding: const EdgeInsets.symmetric(horizontal: kHorizontalPadding, vertical: kVerticalPadding),
        child: CommonTextFormField.search(
          hintText: AppStrings.searchCountry,
          textFieldController: context.selectCountryBloc.searchController,
          onChanged: (val) => context.selectCountryBloc.add(SearchCountry(val)),
        ),
      ),
    );
  }
}
