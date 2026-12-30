# Regras do projeto

Jogo Roblox em Luau. O documento de design em `docs/GDD.md` manda; se ele for ambíguo, pergunte antes de programar.

## Onde fica cada coisa
- `src/shared/Data`: dados fixos e balanceamento. Nenhum número de jogo fora daqui.
- `src/shared/Logic`: regras puras, sem `game:GetService`. Toda regra nova tem teste em `tests/`.
- `src/server`: autoridade do jogo e dados do jogador (ProfileStore). Código secreto só aqui.
- `src/client`: câmera, interface e efeitos. Nunca decide recompensa, dano, progresso ou compra.

## Regras obrigatórias
1. `--!strict` em todo arquivo de `src`.
2. Edite scripts nos arquivos do disco. Nunca edite scripts pelo MCP: o Rojo sobrescreve.
3. Use o MCP para mapa, assets, playtest, console e captura de tela.
4. O servidor valida tipo, limite, distância e frequência de todo RemoteEvent.
5. Compras: `ProcessReceipt` só confirma depois de salvar, e nunca entrega duas vezes.
6. Modelos da Creator Store: liste todos os scripts deles e remova os desconhecidos.
7. Nunca publique, faça push na `main`, nem altere dados de produção.

## Pronto significa
1. `lune run check` termina em APROVADO.
2. Playtest pelo MCP sem erros no console, com captura de tela.
3. Resumo do que mudou, do que não foi testado e das dúvidas de design.
