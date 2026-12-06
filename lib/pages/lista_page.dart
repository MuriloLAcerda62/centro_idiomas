import 'package:flutter/material.dart';

import '../models/curso.dart';
import '../services/curso_service.dart';
import 'form_page.dart';

class ListaPage extends StatefulWidget {
  const ListaPage({super.key});

  @override
  State<ListaPage> createState() => _ListaPageState();
}

class _ListaPageState extends State<ListaPage> {
  final _service = CursoService();
  List<Curso> _cursos = [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final dados = await _service.listar();
      if (!mounted) return;
      setState(() => _cursos = dados);
    } catch (e) {
      if (!mounted) return;
      setState(() => _erro = 'Não foi possível carregar os cursos.\n$e');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _msg(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _abrirForm([Curso? curso]) async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormPage(curso: curso)),
    );
    if (salvou == true) {
      _msg(curso == null ? 'Curso cadastrado!' : 'Curso atualizado!');
      _carregar(); // atualiza a listagem
    }
  }

  Future<void> _excluir(Curso curso) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir curso'),
        content: Text('Deseja excluir "${curso.idioma} - ${curso.nivel}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmou != true) return;
    try {
      await _service.excluir(curso.id!);
      _msg('Curso excluído!');
      _carregar();
    } catch (e) {
      _msg('Erro ao excluir: $e');
    }
  }

  Widget _corpo() {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_erro!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
                onPressed: _carregar, child: const Text('Tentar novamente')),
          ]),
        ),
      );
    }
    if (_cursos.isEmpty) {
      return const Center(child: Text('Nenhum curso cadastrado.'));
    }
    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.separated(
        itemCount: _cursos.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final c = _cursos[i];
          return ListTile(
            title: Text(c.idioma),
            subtitle: Text('Nível: ${c.nivel}  |  Vagas: ${c.vagas}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _abrirForm(c)),
              IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _excluir(c)),
            ]),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Centro de Idiomas')),
      body: _corpo(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
