import 'package:auto_route/auto_route.dart';
import 'package:do_x/constants/dimens.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/extensions/text_style_extensions.dart';
import 'package:do_x/extensions/widget_extensions.dart';
import 'package:do_x/gen/assets.gen.dart';
import 'package:do_x/screen/core/screen_state.dart';
import 'package:do_x/view_model/login_view_model.dart';
import 'package:do_x/widgets/app_bar/app_bar_base.dart';
import 'package:do_x/widgets/app_scaffold.dart';
import 'package:do_x/widgets/button/button.dart';
import 'package:do_x/widgets/text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

@RoutePage()
class LoginScreen extends StatefulScreen implements AutoRouteWrapper {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();

  @override
  Widget wrappedRoute(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginViewModel(), //
      child: this,
    );
  }
}

class _LoginScreenState<V extends LoginViewModel>
    extends ScreenState<LoginScreen, V> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      // A guard redirects here, so this screen is often the only thing on the
      // stack the user can see. Without a bar there is no back button and no
      // way out of a feature they decided not to sign in to — so show one
      // whenever there is somewhere to go back to.
      appBar: Navigator.of(context).canPop() ? const DoAppBar() : null,
      top: true,
      bottom: true,
      body: SingleChildScrollView(
        child: Padding(
          padding: Dimens.screenPadding,
          child: _buildBody(),
        ).contentConstrainedBox(),
      ),
    );
  }

  Widget _buildLoginForms() {
    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Dimens.pagePadding),
        child: Column(
          children: [
            Selector<V, String>(
              selector: (p0, p1) => p1.username,
              builder: (context, username, _) {
                return DoTextField(
                  value: username,
                  labelText: "Email",
                  autofillHints: [AutofillHints.username, AutofillHints.email],
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (value) => vm.onUsernameChanged(value), //
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email!';
                    }
                    return null;
                  },
                );
              },
            ),
            SizedBox(height: 15),
            Selector<V, String>(
              selector: (p0, p1) => p1.password,
              builder: (context, password, _) {
                return DoTextField(
                  labelText: "Password",
                  value: password,
                  autofillHints: [AutofillHints.password],
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: true,
                  onChanged: (value) => vm.onPasswordChanged(value),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your password!';
                    }
                    return null;
                  },
                );
              },
            ),
            SizedBox(height: 50),
            Selector<V, bool>(
              selector: (p0, p1) => p1.isBusy,
              builder: (context, isBusy, _) {
                return DoButton(
                  isBusy: isBusy,
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }
                    vm.onLogin();
                  },
                  text: context.l10n.login, //
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        SizedBox(height: 50), //
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Assets.images.appIcon.image(
              width: 60,
              height: 60,
              fit: BoxFit.contain, //
            ), //
            SizedBox(width: 10),
            Text(
              "Do X",
              style: context.textTheme.primary.size24.copyWith(
                color: context.theme.colorScheme.primary, //
              ), //
            ),
          ],
        ),
        SizedBox(height: 50), //

        _buildLoginForms(),
      ],
    );
  }
}
