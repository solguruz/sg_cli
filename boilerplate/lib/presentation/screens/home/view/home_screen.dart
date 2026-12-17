import 'package:material_ui/material_ui.dart';
import 'package:max_arch/presentation/screens/home/logic/home_bloc.dart';
import 'package:max_arch/presentation/widgets/appbar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  late final bloc = context.homeBloc;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: CommonAppbar(title: 'Home Screen'),
      body: Center(child: Text('Welcome to Home Screen!')),
    );
  }
}
