"""Copia o jogo para dentro do app e troca a dica de travar o iPhone pela do Android."""
import sys

src, dst = sys.argv[1], sys.argv[2]
t = open(src, encoding='utf-8').read()

ANDROID = """<details><summary>Travar o Android com Fixar app</summary><ol>
   <li>Configurações, Segurança (às vezes em Mais configurações de segurança), Fixar app: ligue, e ligue também Pedir PIN antes de liberar.</li>
   <li>Abra o Bolinhas, abra a tela de apps recentes, toque no ícone do Bolinhas no topo da janela e escolha Fixar.</li>
   <li>Para sair: deslize de baixo para cima e segure (ou segure Voltar e Recentes juntos) e digite o PIN.</li>
  </ol></details>"""

i = t.find('<details><summary>Travar o iPhone')
if i >= 0:
    j = t.find('</details>', i) + len('</details>')
    t = t[:i] + ANDROID + t[j:]
open(dst, 'w', encoding='utf-8').write(t)
