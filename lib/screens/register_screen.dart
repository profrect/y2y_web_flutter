import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:y2y/screens/login_screen.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() =>
      setState(() => _obscurePassword = !_obscurePassword);

  void _navigateToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    await authProvider.register(
      username: _usernameController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (authProvider.error != null) {
      Fluttertoast.showToast(
        msg: authProvider.error!,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.red,
      );
      authProvider.clearError();
    } else {
      Fluttertoast.showToast(msg: '注册成功');
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/');
      }
    }
  }

  // ✅ 统一 TextFormField 样式创建方法，减少重复代码
  InputDecoration _inputDecoration({
    required String label,
    required String iconPath,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: Color(0xFFB1B5BB),
        fontSize: 15,
        fontFamily: 'PingFang SC',
      ),
      filled: true,
      fillColor: const Color(0xFFF9F9F9),
      prefixIcon: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Image.asset(iconPath, width: 24, height: 24),
      ),
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 0.8),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFFF7634), width: 1),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                const Text(
                  'Hello！',
                  style: TextStyle(
                    color: Color(0xFF353434),
                    fontSize: 32,
                    fontFamily: 'PingFang SC',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '欢迎来到 Y2Y Mall',
                  style: TextStyle(
                    color: Color(0xFF79828A),
                    fontSize: 15,
                    fontFamily: 'PingFang SC',
                  ),
                ),
                const SizedBox(height: 50),

                // 用户名
                TextFormField(
                  controller: _usernameController,
                  decoration: _inputDecoration(
                    label: '请设置账号',
                    iconPath: 'assets/icons/username.png',
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return '请输入用户名';
                    if (v.length < 3) return '用户名长度不能少于3位';
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // 密码
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: _inputDecoration(
                    label: '请设置密码',
                    iconPath: 'assets/icons/password.png',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: _togglePasswordVisibility,
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return '请输入密码';
                    if (v.length < 6) return '密码长度不能少于6位';
                    return null;
                  },
                ),
                const SizedBox(height: 40),

                // 注册按钮
                ElevatedButton(
                  onPressed: authProvider.isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: const Color(0xFFFF7634),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    authProvider.isLoading ? '注册中...' : '注册',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
                const SizedBox(height: 10),

                // 登录提示
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      '已有账号,',
                      style: TextStyle(
                        color: Color(0xFF79828A),
                        fontSize: 15,
                      ),
                    ),
                    TextButton(
                      onPressed: _navigateToLogin,
                      child: const Text(
                        '登录',
                        style: TextStyle(
                          color: Color(0xFFFF7634),
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
