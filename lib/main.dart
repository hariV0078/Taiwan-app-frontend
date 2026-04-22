import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app.dart';
import 'core/network/dio_client.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/dashboard/data/repositories/opportunity_repository.dart';
import 'features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'features/negotiation/data/repositories/negotiation_repository.dart';
import 'features/negotiation/presentation/bloc/negotiation_bloc.dart';
import 'features/dpp/data/repositories/dpp_repository.dart';
import 'features/dpp/presentation/bloc/dpp_bloc.dart';
import 'features/logistics/data/repositories/logistics_repository.dart';
import 'features/logistics/presentation/bloc/logistics_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFF8FAFC), // AppColors.background
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  final dioClient = DioClient();
  final authRepo = AuthRepository(dioClient);
  final opportunityRepo = OpportunityRepository(dioClient);
  final negotiationRepo = NegotiationRepository(dioClient);
  final dppRepo = DppRepository(dioClient);
  final logisticsRepo = LogisticsRepository(dioClient);

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(authRepo)),
        BlocProvider(create: (_) => DashboardBloc(opportunityRepo)),
        BlocProvider(create: (_) => NegotiationBloc(negotiationRepo)),
        BlocProvider(create: (_) => DppBloc(dppRepo)),
        BlocProvider(create: (_) => LogisticsBloc(logisticsRepo)),
      ],
      child: const CircularXApp(),
    ),
  );
}
