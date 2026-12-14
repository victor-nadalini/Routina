import 'package:routina/models/listTasks.dart';
import 'package:uuid/uuid.dart';
import 'package:hive/hive.dart';
import 'package:logger/logger.dart';

class ListTasksController {
  final Logger logger = Logger();

  List<Listtasks> taskLists = [];

  static Box<Listtasks> get listTasks => Hive.box<Listtasks>(
    'listtasks',
  ); // estava abrindo o open box dinoov aaqui
  final _uuid = Uuid();

  List<TaskListSublist> sublistTasks = [];

  static Box<TaskListSublist> get taskSublist => // erro esta possivelmente na ma cconfiguração dessa parte
      Hive.box<TaskListSublist>('TaskListSublist');

  Listtasks buscarListaPorId(String tituloOuId) {
    return listTasks.values.firstWhere(
      (l) =>
          l.titulo == tituloOuId ||
          l.id == tituloOuId, // 👈 Procura por ambos para garantir!
      orElse:
          () => Listtasks(
            id: "erro_404",
            titulo: "não encontrado",
            tarefas: [],
            planosB: [],
          ),
    );
  }

  void addTaskList(String titulo) {
    String tituloOriginal = titulo.trim();
    String tituloFinal = tituloOriginal;
    int contador = 1;

    while (listTasks.values.any(
      (lista) => lista.titulo.toLowerCase() == tituloFinal.toLowerCase(),
    )) {
      tituloFinal = "$tituloOriginal ($contador)";
      contador++;
    }

    Listtasks newList = Listtasks(
      id: _uuid.v4(),
      titulo: tituloFinal,
      tarefas: [],
      planosB: [],
    );

    listTasks.add(newList);

    logger.d("nova lista adicionada: $tituloFinal");
  }

  void addTaskInSublist(String titulo) {
   
    TaskListSublist novaTarefa = TaskListSublist(
      id: _uuid.v4(),
      titulo: titulo,
      concluida: false,
    );
    taskSublist.add(novaTarefa); //o erro esta no box o hive box não esta encontrado a caixa para guardar os dados devo ter errado alguma coisa no inicio do main ou noi inicio desse arquivo ao configurar o tasksublist
    logger.d("teste da função tarefa em sublista");
  }

  void updateTask({
    required String idDaLista,
    required String idDaTarefa,
    required String novoTitulo,
  }) {
    final Listtasks? listaCorreta =
        listTasks.values
            .where(
              (lista) => lista.id == idDaLista || lista.titulo == idDaLista,
            )
            .firstOrNull;

    if (listaCorreta != null) {
      final TaskListSublist? tarefaParaAtualizar =
          listaCorreta.tarefas.where((t) => t.id == idDaTarefa).firstOrNull;

      if (tarefaParaAtualizar != null) {
        tarefaParaAtualizar.titulo = novoTitulo;

        listaCorreta.save();

        logger.d("tarefa atualizada com sucesso $novoTitulo");
      } else {
        logger.e("Tarefa não encontrada dentro da sublista.");
      }
    } else {
      logger.e("Sublista não encontrada.");
    }
  }

  void deletarSublistas(Listtasks lista) {
    lista.delete();
  }

  void updateTituloDaLista(int id, String newTitle) {
    final lista = listTasks.getAt(id) as Listtasks;

    final updateLista = (
      id: lista.id,
      titulo: newTitle,
    ); // funnção não utilizada revisar utilidade

    listTasks.putAt(id, updateLista as Listtasks);
  }

  void deleteAllLists() {
    listTasks.clear();
  } // funnção não utilizada revisar utilidade
} // quebrou todo o codigo por causa de ter atualizado a classe TaskListSublist vou ter que mexer em todo o codigo para corrigir
