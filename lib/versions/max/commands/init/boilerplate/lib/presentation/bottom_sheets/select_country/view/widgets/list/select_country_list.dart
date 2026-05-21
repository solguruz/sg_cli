part of '../../select_country_bs.dart';

class _CountryList extends StatefulWidget {
  const _CountryList({super.key});

  @override
  State<_CountryList> createState() => _CountryListState();
}

class _CountryListState extends State<_CountryList> {
  late final bloc = context.selectCountryBloc;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectCountryBloc, SelectCountryState>(
      buildWhen: (previous, current) => previous.countries != current.countries,
      builder: (context, state) {
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          sliver: SliverList.builder(
            itemCount: state.countries.length,
            itemBuilder: (context, index) {
              final country = state.countries[index];
              final isSelected = country.code == state.selectedCountry?.code;
              return _ItemCountryList(
                country: country,
                isSelected: isSelected,
                onTap: () => bloc.add(SelectCountry(country)),
              );
            },
          ),
        );
      },
    );
  }
}
