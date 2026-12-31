import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/di/injection.dart';

import '../onboarding/onboarding_flow.dart';
import '../bloc/validation_bloc.dart';
import '../bloc/validation_event.dart';

/// Entry point for onboarding. Provides the validation bloc and hands the
/// rest to [OnboardingFlow]. The router refers to this class by name.
class ValidationPage extends StatelessWidget {
  const ValidationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<ValidationBloc>()..add(const ValidationEvent.initialize()),
      child: const OnboardingFlow(),
    );
  }
}
