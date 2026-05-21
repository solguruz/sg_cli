part of '../../select_country_bs.dart';

class _ItemCountryList extends StatelessWidget {
  const _ItemCountryList({
    super.key,
    required this.country,
    required this.isSelected,
    required this.onTap,
  });

  final CountryCode country;
  final bool isSelected;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      selectedColor: context.colors.bgBrandHover,
      onTap: onTap,
      selected: isSelected,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: country.flagImage(width: 24),
      ),
      title: Text(
        "${country.name} (${country.dialCode})",
        style: AppTextStyles.p2Regular.copyWith(
          color: isSelected ? context.colors.textBrandSecondary : context.colors.textNeutralPrimary,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}
