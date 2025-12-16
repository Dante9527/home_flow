/// 登入表單
///
/// 提供 Email 和密碼輸入欄位的登入表單元件
library;

import 'package:flutter/material.dart';

import '../../../config/constants/app_constants.dart' as constants;
import '../../../config/tokens/ui_tokens.dart';
import '../../../l10n/app_localizations.dart';

/// 登入表單
///
/// 包含 Email 和密碼輸入欄位,並進行基本驗證
///
/// 參數:
/// - [onSubmit] 表單提交回調,傳入 email 和 password
/// - [isSubmitting] 是否正在提交中,用於禁用表單
/// - [errorMessage] 錯誤訊息,顯示於表單上方
///
/// 範例:
/// ```dart
/// LoginForm(
///   onSubmit: (email, password) async {
///     await authNotifier.login(email, password);
///   },
///   isSubmitting: authState.isSubmitting,
///   errorMessage: authState.errorMessage,
/// )
/// ```
class LoginForm extends StatefulWidget {
  /// 表單提交回調
  final Future<void> Function(String email, String password) onSubmit;

  /// 是否正在提交中
  final bool isSubmitting;

  /// 錯誤訊息
  final String? errorMessage;

  const LoginForm({
    super.key,
    required this.onSubmit,
    this.isSubmitting = false,
    this.errorMessage,
  });

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState?.validate() ?? false) {
      await widget.onSubmit(
        _emailController.text.trim(),
        _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 錯誤訊息
          if (widget.errorMessage != null) ...[
            _ErrorBanner(message: widget.errorMessage!),
            const SizedBox(height: spacingBase),
          ],

          // Email 欄位
          TextFormField(
            controller: _emailController,
            focusNode: _emailFocusNode,
            enabled: !widget.isSubmitting,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              labelText: 'Email',
              hintText: s.loginEmailHint,
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            validator: (value) => _validateEmail(context, value),
            onFieldSubmitted: (_) {
              _passwordFocusNode.requestFocus();
            },
          ),
          const SizedBox(height: spacingBase),

          // 密碼欄位
          TextFormField(
            controller: _passwordController,
            focusNode: _passwordFocusNode,
            enabled: !widget.isSubmitting,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: s.loginPasswordLabel,
              hintText: s.loginPasswordHint,
              prefixIcon: const Icon(Icons.lock_outlined),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
            validator: (value) => _validatePassword(context, value),
            onFieldSubmitted: (_) => _handleSubmit(),
          ),
          const SizedBox(height: spacingExtraLarge),

          // 登入按鈕
          FilledButton(
            onPressed: widget.isSubmitting ? null : _handleSubmit,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: spacingExtraSmall),
              child: widget.isSubmitting
                  ? SizedBox(
                      height: iconBase,
                      width: iconBase,
                      child: CircularProgressIndicator(
                        strokeWidth: borderWidthMedium,
                        color: theme.colorScheme.onPrimary,
                      ),
                    )
                  : Text(s.loginButton),
            ),
          ),
        ],
      ),
    );
  }

  /// 驗證 Email
  String? _validateEmail(BuildContext context, String? value) {
    final s = AppLocalizations.of(context);
    if (value == null || value.trim().isEmpty) {
      return s.loginEmailValidationRequired;
    }

    final emailRegex = RegExp(constants.emailRegex);
    if (!emailRegex.hasMatch(value.trim())) {
      return s.loginEmailValidationInvalid;
    }

    return null;
  }

  /// 驗證密碼
  String? _validatePassword(BuildContext context, String? value) {
    final s = AppLocalizations.of(context);
    if (value == null || value.isEmpty) {
      return s.loginPasswordValidationRequired;
    }

    if (value.length < constants.minPasswordLength) {
      return s.loginPasswordValidationTooShort;
    }

    return null;
  }
}

/// 錯誤訊息橫幅
class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(spacingMedium),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(buttonRadius),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: theme.colorScheme.onErrorContainer,
            size: iconBase,
          ),
          const SizedBox(width: spacingSmall),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
