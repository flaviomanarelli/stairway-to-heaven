# Stairway to Heaven (nome provisório)

Concept versão 4, de 31 de dezembro de 2026. Itens com **[confirmar]** são propostas ainda não aprovadas pelo dono do jogo. Não programe um item marcado sem perguntar.

**O que mudou da versão 3:** frutas no lugar de explosivos, canhão no lugar do detonador, inventário por fruta, velocidade fixa, e o teto passa a pedir energia (carga × força). O protótipo anterior está no Git com a marca `prototipo-1`.

## 1. Essência

- **Frase única:** recolha frutas, suba a escada, carregue o canhão e quebre o teto a tiros de fruta, andar por andar, até o céu.
- **Gênero e público:** progressão, para todas as idades. Visual cartunesco, sem ferimento, sangue ou armas realistas. O canhão é um brinquedo de festa: atira frutas e espirra suco colorido.
- **O que o jogador faz a cada 30 segundos:** corre pelo andar escolhendo frutas, sobe a escada, dispara o canhão, vê o teto rachar e desce pelo escorregador para buscar mais.
- **Por que ele volta amanhã:** quer ver o próximo andar, suas frutas novas e chegar ao céu.

### Ciclo principal

1. **Recolher** frutas. Cada uma ocupa um espaço no inventário e soma seu valor à carga.
2. **Subir** a escada. Cada degrau aumenta a força.
3. **Disparar** o canhão, no topo. A carga multiplicada pela força vira energia e danifica o teto.
4. **Descer** pelo escorregador e repetir até atingir a energia do andar.
5. **Disparo final:** com 100% da energia, o teto explode e o jogador é lançado ao próximo andar.

### A fórmula

**Energia do disparo = carga × força**

- **Carga:** soma dos valores das frutas no inventário.
- **Força:** cresce a cada degrau e nunca diminui.

Exemplo: 15 maçãs (15 × 1), 8 bananas (8 × 3) e 2 melancias (2 × 10) dão carga 59. Com força 150, a energia é 8.850.

## 2. Partida

- **Jogadores por servidor:** até 5.
- **Modo:** individual. Os jogadores se veem, mas não competem nem interferem um no outro.
- **Frutas, minas e teto:** próprios de cada jogador. Ninguém vê nem recolhe as frutas de outro.
- **Disparos:** o parcial aparece para os outros jogadores em versão reduzida; o final aparece inteiro para todos.
- **Estado do teto:** cada jogador vê o dano do seu próprio teto. No servidor o teto é sempre sólido: não se abre passagem, é o servidor que lança ao próximo andar quem o explodiu.
- **Fim:** explodir o teto do andar 10 e chegar ao céu.
- **Places:** um só.

## 3. Sistemas

### Andares
- 10 andares no total. A primeira versão de teste tem 3.
- O andar 0 é a base, com elevador para qualquer andar já liberado.
- Um andar liberado continua liberado.
- A energia vale só para o andar mais alto liberado. Nos andares já concluídos, o canhão não aceita carga.

### Frutas
- Cada andar tem 3 frutas, uma de cada raridade.
- 60 frutas visíveis por jogador. O andar começa com 42 baixas, 15 médias e 3 altas.
- Uma fruta recolhida reaparece em outro ponto do andar 2 segundos depois, com a raridade sorteada de novo em 70/25/5. Assim não dá para recolher só as raras.
- O servidor sorteia tipo e posição.
- Encostar recolhe. Quem quer guardar espaço para as melhores desvia das comuns.
- A raridade se reconhece pela forma, pelo tamanho e pelo brilho, não só pela cor: baixa sem efeito, média um pouco maior com brilho leve, alta maior com um facho de luz visível de longe.

| Raridade | Chance | Valor na carga |
| --- | --- | --- |
| Baixa | 70% | 1 |
| Média | 25% | 3 |
| Alta | 5% | 10 |

### Inventário
- 25 espaços, somando todas as frutas. O tamanho é fixo nesta versão.
- A interface mostra as 3 frutas do andar com a quantidade de cada uma, o total de espaços, a carga e a energia prevista (carga × força).
- Inventário cheio: a fruta continua no chão, a interface avisa e uma trilha leva até a escada.
- O canhão esvazia o inventário a cada disparo.
- Sem álbum, venda ou troca nesta versão.

### Velocidade
- Fixa em 20 studs por segundo. Não aumenta com o progresso.

### Degraus e força
- A força começa em 100. Cada degrau dá força igual ao número do andar.
- Cada degrau vale uma vez por subida, e só para cima.
- Uma subida só conta se começar por um dos 3 primeiros degraus.
- Os degraus voltam a valer depois de um disparo com ao menos 1 fruta.
- Descer, parar ou pular no mesmo degrau não rende força.
- A escada e a plataforma do canhão têm corrimão alto. O escorregador empurra para baixo e não serve de atalho para subir.

### Canhão e teto
- Chegar ao canhão com frutas dispara tudo de uma vez, na hora.
- O disparo mostra as frutas recolhidas voando até o teto e espirrando suco nas cores delas.
- O tamanho do disparo acompanha a porcentagem da meta que ele cumpriu.
- O número da energia aparece grande no momento do disparo.
- Todo disparo tem som e um tremor leve de câmera, mais fortes no final. O jogador pode desligar o tremor.
- A câmera só sai do jogador quando o teto muda de estágio, para mostrá-lo.
- O dano é permanente: a energia entregue está segura, e o teto nunca se conserta.
- Se um disparo passar por mais de um estágio, o teto mostra cada um em sequência rápida, cerca de 0,4 segundo cada. Em 100%, a contagem começa depois da sequência.
- Ao chegar a 100%, o servidor libera o próximo andar e zera a energia na mesma operação. A contagem de 3 segundos até o disparo final é só visual: quem sair durante ela não perde o andar.

| Energia atingida | Estado do teto |
| --- | --- |
| 0% | Inteiro |
| 20% | Primeiras rachaduras |
| 50% | Pedaços caem e entra luz |
| 75% | Buraco pequeno, dá para espiar o próximo andar |
| 100% | Disparo final, jogador lançado ao próximo andar |

### Queda e minas
- **Cair do prédio ou pisar em uma mina** leva o jogador à base, no andar 0.
- **Resetar o personagem** vale como cair do prédio.
- Cair dentro do andar, sem sair do prédio, não tira nada.
- A mina lança o jogador pelos ares, em tom cômico. Não há dano nem morte.
- **O que perde:** só as frutas do inventário.
- **O que mantém:** força, andares liberados, energia entregue e dano do teto.
- Volta ao andar em segundos, pelo elevador.
- Minas aparecem a partir do andar 2, piscam e fazem som de aviso. Nunca ficam na escada, no escorregador nem perto do ponto de chegada.
- Depois de voltar ao andar, o jogador fica 3 segundos imune.

A graça está na escolha: encher rápido com frutas comuns, ou andar mais atrás das raras com o risco de pisar em uma mina.

### Regras de segurança
- O servidor decide coleta, raridade, força, inventário, energia, disparo e andar.
- O servidor confere distância e frequência de cada coleta.
- **Obrigatório antes de abrir ao público, fora do protótipo:** o servidor confere a velocidade. Movimento acima do possível não rende coleta, degrau nem disparo, e o jogador volta à última posição válida.
- O Server Authority da Roblox não é usado por enquanto. Reavaliar antes de criar placar ou trocas.
- O cliente só mostra objetos, efeitos e interface.

## 4. Números

Valores iniciais, para ajustar no teste. Todos ficam em `src/shared/Data`.

| Regra | Valor |
| --- | --- |
| Velocidade | 20, fixa |
| Espaços no inventário | 25 |
| Frutas visíveis por jogador | 60 |
| Degraus por andar | 50 |
| Força inicial | 100 |
| Força por degrau | número do andar |
| Estágios do teto | 20%, 50%, 75% e 100% |
| Tempo de cada estágio na sequência | 0,4 s |

| Andar | Energia para o teto | Disparos | Força ao final | Tempo simulado |
| --- | --- | --- | --- | --- |
| 1 | 25 mil | 3 | 250 | 1,1 min |
| 2 | 85 mil | 4 | 650 | 1,5 min |
| 3 | 190 mil | 4 | 1.250 | 1,5 min |
| 4 | 350 mil | 4 | 2.050 | 1,5 min |
| 5 | 580 mil | 4 | 3.050 | 1,5 min |
| 6 | 870 mil | 4 | 4.250 | 1,5 min |
| 7 | 1,25 milhão | 5 | 6.000 | 1,9 min |
| 8 | 1,7 milhão | 4 | 7.600 | 1,5 min |
| 9 | 2,2 milhões | 5 | 9.850 | 1,9 min |
| 10 | 2,8 milhões | 5 | 12.350 | 1,9 min |

A tabela é de um jogador que escolhe as frutas. A simulação dá cerca de 4 minutos nos 3 primeiros andares e 16 nos 10, sem mina, queda ou pausa. O tempo real será maior; o teste com pessoas é que vale.

**Escolher compensa:** quem prefere as raras leva em média carga 61 e gasta cerca de 8 segundos recolhendo. Quem pega o que está mais perto leva 49 em cerca de 6 segundos.

Números grandes aparecem abreviados: 8.850, 25 mil, 1,2 mi.

## 5. Dados salvos

| Campo | Valor inicial | Quando muda |
| --- | --- | --- |
| Força | 100 | Ao subir degrau |
| Andar mais alto liberado | 1 | Ao explodir o teto |
| Energia entregue no andar mais alto liberado | 0 | A cada disparo; zera na mesma operação que libera o próximo |

O estágio do teto é calculado, não salvo. As frutas do inventário não são salvas ao sair do jogo.

- Cada jogador tem uma chave própria: `User_{UserId}`.
- Se os dados não carregarem, o jogador não joga com dados vazios: o jogo avisa e o desconecta, sem salvar nada.

## 6. Monetização [confirmar]

Fora da primeira versão. Ideias: mais espaços no inventário, canhões e respingos com visual especial, rastros. Nada de itens pagos por sorteio.

## 7. Mapa e estilo visual

Uma torre única, com escada, escorregador, canhão e teto em cada andar. Cores fortes e formas simples.

**Textos:** em português, todos em `src/shared/Data/Texts.luau`.

**Celular:** interface legível e nenhum botão cobrindo os controles de toque.

**Frutas:** modelos 3D arredondados, reconhecíveis de longe e leves, com menos de 500 triângulos cada. Sem marcas nem personagens de terceiros.

| Andar | Tema | Baixa (70%) | Média (25%) | Alta (5%) |
| --- | --- | --- | --- | --- |
| 1 | Canteiro de obras | Maçã | Banana | Melancia |
| 2 | Fábrica de doces | Cereja | Morango | Maçã do amor |
| 3 | Selva | Goiaba | Mamão | Abacaxi |
| 4 | Fundo do mar | Limão | Coco | Carambola |
| 5 | Deserto | Tâmara | Figo | Pitaya |
| 6 | Gelo | Mirtilo | Kiwi | Framboesa |
| 7 | Vulcão | Laranja | Manga | Romã |
| 8 | Nuvens de tempestade | Ameixa | Pera | Pêssego |
| 9 | Espaço | Uva | Lichia | Melão |
| 10 | Portões do céu | Maçã verde | Pera dourada | Maçã dourada |

A lista de frutas é **[confirmar]** do andar 2 em diante.

Nomes que o código procura no Workspace:

- `Tower/Floor01` a `Tower/Floor10`
- Em cada andar: `Steps` (degraus `Step01` a `Step50`), `Slide`, `Cannon`, `Ceiling`, `Arrival`, `FruitArea`, `MineArea`
- Dentro de `Ceiling`, um modelo por estágio: `Stage0`, `Stage20`, `Stage50`, `Stage75`
- `Base`, com `Elevator` e `SpawnLocation`

**Publicação:** `publicar-teste.yml` substitui o place inteiro pelo que está no Git. Não usar esse workflow enquanto o mapa existir só no Studio; antes, exportar o mapa para o repositório.

## 8. Fora do escopo da primeira versão

- Andares 4 a 10
- Renascimento, que ainda precisa de um bom prêmio
- Álbum de frutas, venda e troca
- Loja e itens pagos
- Mascotes, placar e modo cooperativo

## 9. Critério do primeiro teste

Seguir em frente só se jogadores que nunca viram o jogo:

1. entenderem o ciclo sem explicação;
2. perceberem que fruta rara vale mais e mudarem o caminho para buscá-la;
3. perceberem que cada disparo danifica o teto e fizerem o disparo final;
4. quiserem continuar depois do último andar disponível.

## 10. Pendências

Não programar sem nova decisão.

- **Motivo para voltar amanhã:** o jogo simulado dura cerca de 16 minutos e nada vem depois do andar 10. Ideias: álbum de frutas e renascimento. Decidir antes de fazer os andares 4 a 10.
- **Fruta rara com inventário cheio:** hoje ela fica no chão. Ideia: trocar por uma comum. Observar no teste se isso frustra.
- **Força ao sair e entrar:** os degraus já usados na subida não são salvos, então sair e entrar os rearma sem disparo. Decidir junto com os dados salvos.
- **Checagem de velocidade:** obrigatória antes de abrir ao público.
- **Server Authority:** recusado por enquanto. Reavaliar antes de placar ou trocas.
