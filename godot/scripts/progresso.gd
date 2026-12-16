extends Node
## O que passa de um capítulo para o outro: qual capítulo está em jogo, as Brasas e as escolhas.
## Só na memória por enquanto (fechar o jogo volta ao capítulo 1). `-- --cap2` e `-- --cap3` começam
## direto no capítulo 2 ou 3.

var capitulo := 1
var brasas := 5
var escolhas := {}


func _enter_tree() -> void:
	if "--cap2" in OS.get_cmdline_user_args():
		capitulo = 2
	if "--cap3" in OS.get_cmdline_user_args():
		capitulo = 3
