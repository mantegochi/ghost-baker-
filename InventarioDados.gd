extends Node
# Compatibilidade com os scripts antigos do jardim.
var tem_chave_jardim: bool:
    get: return DadosJogo.possui("chave_jardim")
    set(valor):
        if valor:
            DadosJogo.adicionar_item("chave_jardim")
        else:
            DadosJogo.itens.erase("chave_jardim")
var tem_chave_proxima_sala: bool:
    get: return DadosJogo.possui("chave_biblioteca")
    set(valor):
        if valor:
            DadosJogo.adicionar_item("chave_biblioteca")
        else:
            DadosJogo.itens.erase("chave_biblioteca")
