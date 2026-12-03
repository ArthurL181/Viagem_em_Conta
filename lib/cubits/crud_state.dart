// estados das listas
sealed class CrudState<T> {
  const CrudState();
}

class CrudCarregando<T> extends CrudState<T> {
  const CrudCarregando();
}

class CrudVazio<T> extends CrudState<T> {
  const CrudVazio();
}

class CrudCarregado<T> extends CrudState<T> {
  const CrudCarregado(this.itens);
  final List<T> itens;
}

class CrudErro<T> extends CrudState<T> {
  const CrudErro(this.mensagem);
  final String mensagem;
}
