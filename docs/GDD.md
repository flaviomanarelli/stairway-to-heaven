# Stairway to Heaven (nome provisório)

Concept versão 2, de 30 de dezembro de 2026. Itens com **[confirmar]** são propostas ainda não aprovadas pelo dono do jogo. Não programe um item marcado sem perguntar.

## 1. Essência

- **Frase única:** recolha explosivos, suba a escada, quebre o teto explosão por explosão e suba andar por andar até o céu.
- **Gênero e público:** progressão, para todas as idades. Visual cartunesco, sem ferimento, sangue ou armas.
- **O que o jogador faz a cada 30 segundos:** corre pelo andar recolhendo explosivos, sobe a escada até o detonador, detona a carga, vê o teto rachar e desce pelo escorregador para buscar mais.
- **Por que ele volta amanhã:** quer ver o próximo andar, ficar mais rápido e chegar ao céu.

### Ciclo principal

1. **Recolher** explosivos no andar. Cada um aumenta a velocidade e ocupa um espaço na mochila.
2. **Subir** a escada do andar. Cada degrau aumenta a força, e a força aumenta a mochila.
3. **Detonar** a carga no topo da escada. Cada depósito causa uma explosão parcial e danifica o teto.
4. **Descer** pelo escorregador e repetir até atingir a meta do andar.
5. **Explosão final:** com 100% da meta, o teto abre e o jogador é lançado ao próximo andar.

## 2. Partida

- **Jogadores por servidor:** até 5.
- **Modo:** individual. Os jogadores se veem, mas não competem nem interferem um no outro.
- **Explosivos, minas e teto:** próprios de cada jogador. Ninguém vê nem recolhe os explosivos de outro.
- **Explosões:** a parcial aparece para os outros jogadores em versão reduzida; a final aparece inteira para todos.
- **Estado do teto:** cada jogador vê o dano do seu próprio teto, e a passagem abre só para quem o explodiu.
- **Fim:** explodir o teto do andar 10 e chegar ao céu.
- **Places:** um só.

## 3. Sistemas

### Andares
- 10 andares no total. A primeira versão de teste tem 3.
- O andar 0 é a base, com elevador para qualquer andar já liberado.
- Um andar liberado continua liberado.

### Explosivos e velocidade
- Tocar em um explosivo o recolhe, se houver espaço na mochila.
- Mochila cheia: o explosivo continua no chão e a interface avisa.
- No máximo 150 explosivos visíveis por jogador. Os recolhidos reaparecem em outro ponto do andar.
- A velocidade tem limite, para o personagem não atravessar nem cair da escada.

### Degraus e força
- Cada degrau vale uma vez por subida, e só para cima.
- Os degraus voltam a valer depois que o jogador deposita ao menos 1 explosivo.
- Descer, parar ou pular no mesmo degrau não rende força.
- A força só aumenta. Ela define o tamanho da mochila.

### Detonador e explosões parciais
- Recebe toda a carga da mochila de uma vez e a detona na hora.
- O tamanho da explosão parcial acompanha a quantidade de explosivos entregue.
- O dano do teto segue a porcentagem da meta, não o número de viagens. O número de viagens varia com a mochila.
- O dano é permanente: o que foi depositado está seguro, e o teto nunca se conserta.
- Ao chegar a 100%, uma contagem de 3 segundos leva à explosão final.
- Se um depósito passar por mais de um estágio, o teto vai direto ao estágio mais alto.

| Meta atingida | Estado do teto |
| --- | --- |
| 0% | Inteiro |
| 25% | Primeiras rachaduras |
| 50% | Pedaços caem e entra luz |
| 75% | Buraco pequeno, dá para espiar o próximo andar |
| 100% | Explosão final, teto aberto |

### Queda e minas
- **Cair do prédio ou pisar em uma mina** leva o jogador à base, no andar 0.
- A mina lança o jogador pelos ares, em tom cômico. Não há dano nem morte.
- **O que perde:** só a carga da mochila que ainda não foi depositada.
- **O que mantém:** força, velocidade, andares liberados, explosivos depositados e dano do teto.
- Volta ao andar em segundos, pelo elevador.
- Minas aparecem a partir do andar 2, piscam e fazem som de aviso. Nunca ficam na escada, no escorregador nem perto do ponto de chegada.
- Depois de voltar ao andar, o jogador fica 3 segundos imune.

A graça está no risco: levar mais carga em uma viagem é mais rápido, mas há mais a perder.

### Regras de segurança
- O servidor decide coleta, força, mochila, depósito, explosão e andar.
- O servidor sorteia as posições dos explosivos e das minas de cada jogador e confere distância e frequência de cada coleta.
- O cliente só mostra objetos, efeitos e interface.

## 4. Números

Valores iniciais, para ajustar no teste. Todos ficam em `src/shared/Data`.

| Regra | Valor |
| --- | --- |
| Degraus por andar | 50 |
| Força por degrau | número do andar (andar 1 dá 1, andar 2 dá 2) |
| Mochila | 20 + 2 × raiz quadrada da força, arredondado para baixo |
| Velocidade | 16 + 32 × (1 − e^(−explosivos recolhidos na vida ÷ 1800)) |
| Limite de velocidade | 48 |

| Andar | Meta de explosivos | Viagens | Mochila na última viagem | Velocidade ao final | Tempo simulado |
| --- | --- | --- | --- | --- | --- |
| 1 | 100 | 4 | 44 | 18 | 1,8 min |
| 2 | 200 | 4 | 64 | 21 | 2,5 min |
| 3 | 300 | 4 | 84 | 25 | 2,9 min |
| 4 | 400 | 5 | 109 | 30 | 3,2 min |
| 5 | 500 | 5 | 133 | 34 | 3,3 min |
| 6 | 600 | 5 | 156 | 38 | 3,4 min |
| 7 | 700 | 5 | 179 | 41 | 3,6 min |
| 8 | 800 | 5 | 202 | 44 | 3,8 min |
| 9 | 900 | 5 | 224 | 45 | 4,0 min |
| 10 | 1000 | 5 | 247 | 47 | 4,2 min |

A simulação soma cerca de 7 minutos nos 3 primeiros andares e 33 minutos nos 10. Ela supõe jogo perfeito: 10 studs entre explosivos, 3 studs por degrau, sem mina, queda ou pausa. O tempo real será maior; o teste com pessoas é que vale.

## 5. Dados salvos

| Campo | Valor inicial | Quando muda |
| --- | --- | --- |
| Força | 0 | Ao subir degrau |
| Explosivos recolhidos na vida | 0 | Ao recolher |
| Andar mais alto liberado | 1 | Ao explodir o teto |
| Explosivos depositados no andar atual | 0 | Ao depositar; zera ao liberar o próximo |

Velocidade, mochila e estágio do teto são calculados, não salvos. A carga na mochila não é salva ao sair do jogo.

## 6. Monetização [confirmar]

Fora da primeira versão. Ideias: rastros e efeitos de explosão visuais, mochila maior e dobro de força. Nada de itens pagos por sorteio.

## 7. Mapa e estilo visual

Uma torre única, com escada, escorregador, detonador e teto em cada andar. Cores fortes e formas simples.

**Temas:** 1 Canteiro de obras, 2 Fábrica de doces, 3 Selva, 4 Fundo do mar, 5 Deserto, 6 Gelo, 7 Vulcão, 8 Nuvens de tempestade, 9 Espaço, 10 Portões do céu.

**Explosivos:** foguetes, bombinhas e bombas de tinta coloridas, combinando com o tema do andar.

Nomes que o código procura no Workspace:

- `Tower/Floor01` a `Tower/Floor10`
- Em cada andar: `Steps` (degraus `Step01` a `Step50`), `Slide`, `Detonator`, `Ceiling`, `Arrival`, `ExplosiveArea`, `MineArea`
- Dentro de `Ceiling`, um modelo por estágio: `Stage0`, `Stage25`, `Stage50`, `Stage75`
- `Base`, com `Elevator` e `SpawnLocation`

## 8. Fora do escopo da primeira versão

- Andares 4 a 10
- Renascimento. Na simulação, só aumentar a força em 50% por renascimento encurta pouco a partida, de 33 para 29 minutos; precisa de um prêmio melhor.
- Loja e itens pagos
- Mascotes, trocas, placar e modo cooperativo

## 9. Critério do primeiro teste

Mapa cinza, 3 andares. Seguir em frente só se jogadores que nunca viram o jogo:

1. entenderem o ciclo sem explicação;
2. perceberem que cada depósito danifica o teto e fizerem a explosão final;
3. quiserem continuar depois do andar 3.
