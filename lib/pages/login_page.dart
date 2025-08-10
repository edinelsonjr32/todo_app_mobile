import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../store.dart';
import 'task_list_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final pass = TextEditingController();
  final name = TextEditingController();
  bool registering = false;
  String? error;
  bool loading = false;

  // Substitua TODO o método _submit() por este bloco em lib/pages/login_page.dart
  Future<void> _submit() async {
    setState(() {
      loading = true;
      error = null;
    });

    final auth = context.read<AuthStore>();
    final tasks = context.read<TaskStore>(); // precisamos da store de tarefas

    try {
      if (registering) {
        // CHAMADA COM PARÂMETROS NOMEADOS (combine com seu AuthStore)
        await auth.register(name.text.trim(), email.text.trim(), pass.text);
      } else {
        await auth.login(email.text.trim(), pass.text);
      }

      // Carrega as tarefas antigas com o token já salvo
      await tasks.refresh();

      if (!mounted) return;
      // Se você usa HomeShell, troque TaskListPage por HomeShell
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const TaskListPage()),
      );
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const fieldGap = SizedBox(height: 12); // espaçamento padrão entre campos
    final isRegister = registering;

    return Scaffold(
      appBar: AppBar(title: Text(isRegister ? '' : '')),
      body: Center(
        child: SingleChildScrollView(
          // evita overflow com teclado
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
                maxWidth: 420), // centraliza e limita largura
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // (Opcional) Título central
                Image.asset(
                  'assets/images/icon_app.png',
                  height: 70, // ajuste de tamanho
                ),
                Text(
                  'Minhas Tarefas',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                if (isRegister) ...[
                  TextField(
                    controller: name,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Nome'),
                  ),
                  fieldGap,
                ],

                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                fieldGap,

                TextField(
                  controller: pass,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(labelText: 'Senha'),
                ),

                const SizedBox(height: 16),

                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child:
                        Text(error!, style: const TextStyle(color: Colors.red)),
                  ),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(8), // mesmo raio dos inputs
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: loading ? null : _submit,
                    child: Text(
                      loading
                          ? 'Aguarde...'
                          : (isRegister ? 'Registrar' : 'Entrar'),
                    ),
                  ),
                ),

                TextButton(
                  onPressed: loading
                      ? null
                      : () {
                          setState(() => registering = !registering);
                        },
                  child:
                      Text(isRegister ? 'Já tenho conta' : 'Criar nova conta'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
