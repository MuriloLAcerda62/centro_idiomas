import 'package:flutter/material.dart';

import '../models/curso.dart';
import '../services/curso_service.dart';

class FormPage extends StatefulWidget {
  final Curso? curso; // null = cadastro, preenchido = edição
  const FormPage({super.key, this.curso});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = CursoService();
  late final TextEditingController _idioma;
  late final TextEditingController _nivel;
  late final TextEditingController _vagas;
  bool _salvando = false;

  bool get _editando => widget.curso != null;

  @override
  void initState() {
    super.initState();
    // Preenche previamente o formulário na edição.
    _idioma = TextEditingController(text: widget.curso?.idioma ?? '');
    _nivel = TextEditingController(text: widget.curso?.nivel ?? '');
    _vagas = TextEditingController(text: widget.curso?.vagas.toString() ?? '');
  }

  @override
  void dispose() {
    _idioma.dispose();
    _nivel.dispose();
    _vagas.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);
    final curso = Curso(
      id: widget.curso?.id, // preserva o id na alteração
      idioma: _idioma.text.trim(),
      nivel: _nivel.text.trim(),
      vagas: int.parse(_vagas.text.trim()),
    );
    try {
      if (_editando) {
        await _service.atualizar(curso);
      } else {
        await _service.cadastrar(curso);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro ao salvar: $e')));
    }
  }

  String? _obrigatorio(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar curso' : 'Novo curso')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(children: [
            TextFormField(
              controller: _idioma,
              decoration: const InputDecoration(labelText: 'Idioma'),
              validator: _obrigatorio,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nivel,
              decoration: const InputDecoration(labelText: 'Nível'),
              validator: _obrigatorio,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _vagas,
              decoration: const InputDecoration(labelText: 'Vagas'),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Campo obrigatório';
                final n = int.tryParse(v.trim());
                if (n == null || n < 0) return 'Informe um número inteiro válido';
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _salvando ? null : _salvar,
              child: _salvando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Salvar'),
            ),
          ]),
        ),
      ),
    );
  }
}
