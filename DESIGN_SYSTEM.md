# MovieCatalog — Design System

> O programa impresso de um cineclube independente.

O app parece o programa de uma sessão independente: papel cor de concha, tinta preta suave e **ingressos
coloridos**. Cada cor tem **um trabalho**: indicar em que sessão você está, como os ingressos de cor diferente
de uma bilheteria. O resto da personalidade vem dos **grafismos**: picote, carimbos, fita adesiva, traços à
mão e textura de papel.

Código: `MovieCatalog/Views/Theme/`. Cores: `Assets.xcassets/Palette`.

---

## 1. Cores

### Neutros
| Token (`Theme.`) | Asset | Claro | Escuro | Uso |
| --- | --- | --- | --- | --- |
| `paper` | `paper` | `#EBE5DB` | `#1A1917` | Fundo de todas as telas |
| `card` | `card` | `#F6F2EA` | `#262421` | Ingressos neutros, campos, pílulas |
| `ink` | `ink` | `#1E1D1B` | `#EDE7DD` | Texto, contornos, botões ativos |
| `inkMuted` | `inkMuted` | `#6E6A63` | `#A39E95` | Texto secundário |

### Cores de ingresso (uma por sessão)
| Sessão | Token | Asset | Valor | Texto | Marcas |
| --- | --- | --- | --- | --- | --- |
| Indie (sessão inicial) | `pinkQuartz` | `pinkQuartz` | `#E8B0CC` | `stockInk` | `tealStock` |
| Clássicos | `tealStock` | `stockTeal` | `#245C53` | `seashell` | `mustard` |
| Em Cartaz | `lavender` | `lavender` | `#8E95CD` | `stockInk` | `stockInk` |
| Populares | `mustard` | `mustard` | `#E3B731` | `stockInk` | `tealStock` |
| Busca e filtros | `card` | `card` | ver neutros | `ink` | `accent` |

Os pares estão em `TicketStock` (`fill`, `text`, `mark`, `outline`). `stockInk` (`#1E1D1B`) e `seashell` (`#EFE9DF`)
são tintas de impressão: não mudam no modo escuro, como tinta sobre papel.

### Destaque
| Token | Asset | Claro | Escuro | Uso |
| --- | --- | --- | --- | --- |
| `accent` | `accentTeal` | `#245C53` | `#6FAE9F` | Marcas pequenas: carimbos, ✶, fita, círculo à mão, duotone do banner |

`AccentColor` usa o mesmo valor.

**Regras**
- **Uma cor de ingresso por tela.** A lista inteira usa a cor da sessão escolhida; nunca misturar cores na mesma lista.
- A ficha técnica é sempre mostarda (o ingresso "clássico"); o erro é rosa.
- As bolinhas ao lado das categorias funcionam como **legenda** das cores.
- O sublinhado do título usa a cor da sessão.
- Sem vermelho, sem gradientes coloridos. O único gradiente é o fade do banner para `paper`.
- Gêneros **não têm cor**: são identificados por símbolo (ver §4).

## 2. Tipografia

| Papel | Token | Fonte | Uso |
| --- | --- | --- | --- |
| Letreiro | `Theme.marquee(_:)` | SF Pro Compressed Black | Título da tela, títulos de filme, títulos de seção |
| Números | `Theme.numeral(_:)` | SF Pro Expanded Semibold | Nota, ano, duração |
| Impressão | `Theme.printed(_:)` | SF Mono | **Só** o que uma impressora de ingresso imprimiria: número do ingresso (`Nº 07`) e carimbos |
| Leitura | `Theme.reading` | SF Pro (body) | Sinopse, slogan, mensagens |

Escala usada: 68 (título da tela), 56 (título de sheet), 38 (título do filme), 30 (seção), 28 (título no ingresso), body, footnote.

## 3. Forma e traço

- `Theme.stroke` = **1,4 pt** para todo contorno em `ink` (ingressos, pílulas, círculos).
- `Theme.ticketRadius` = 22 pt nos ingressos; 6–8 pt em pôsteres; pílulas são cápsulas; ações são círculos de 44 pt.
- Margem lateral: `Theme.margin` = 20 pt.
- Leves rotações (±0,6° nos ingressos, −2° no pôster, −8° a −12° nos carimbos) dão o ar de colagem. Não passar de 15°.

## 4. Grafismos (`Graphics.swift`, `TicketShape.swift`, `PaperGrain.swift`)

| Elemento | Componente | Onde |
| --- | --- | --- |
| Ingresso com recortes e picote | `TicketShape`, `TicketBackground`, `PerforationLine` | Cada filme, ficha técnica, tela de erro |
| Carimbo redondo | `Stamp`, `RatingStamp` | Nota do filme, estado vazio |
| Carimbo de palavra | `WordStamp` | "CANCELADA" no ingresso rosa de erro |
| Fita adesiva | `Tape` | Prende pôsteres |
| Círculo à mão | `HandDrawnCircle` | Categoria selecionada |
| Sublinhado ondulado | `Squiggle` | Sob o título da tela e dos filtros |
| Marca ✶ | `Theme.mark`, `SectionTitle` | Data da home, títulos de seção, loading |
| Textura de papel | `PaperGrain`, `PaperBackground` | Fundo de todas as telas, banner |
| Duotone | `MovieDetailBanner` | Backdrop em cinza + `accent` (blend *screen*) |
| Fotocópia | `.grayscale(1)` | Fotos do elenco |
| Símbolos de gênero | `GenreSymbol` | Ingressos, tags e filtros |

Símbolos de gênero: Ação `bolt`, Aventura `safari`, Animação `scribble.variable`, Comédia `theatermasks` ·
Crime `magnifyingglass`, Documentário `camera`, Drama `cloud.rain`, Família `house`, Fantasia `wand.and.stars` ·
História `scroll`, Terror `eye`, Música `music.note`, Mistério `questionmark`, Romance `heart` ·
Ficção científica `globe.americas`, Cinema TV `tv`, Thriller `exclamationmark.triangle`, Guerra `flag`, Faroeste `sun.dust`.

## 5. Componentes

- **Botões:** `CircleIcon` (`.outline` / `.filled`) para ações com ícone; `CapsuleButtonStyle` (`prominent` em `ink`, secundário contornado) para ações com texto.
- **Seleção:** pílula preenchida com `ink` (filtros) ou círculo à mão em `accent` (categorias).
- **Campos:** cápsula `card` com contorno `ink`.
- **Estados:** loading com ✶ girando (para com *Reduzir Movimento*), vazio com carimbo "?", erro como ingresso "CANCELADA".

### Diário (`Views/Components/Diary/`)
- **`ToggleCapsule`**: Favoritar e Assisti no detalhe do filme. Contornada quando desligada, preenchida com `ink` quando ligada; o ícone troca com `symbolEffect(.replace)`.
- **`MarkRating`** / **`MarkRatingLabel`**: nota de 1 a 5 desenhada com ✶ em `accent` (desligadas em `ink` a 18%). Ajustável pelo VoiceOver.
- **`ReviewCard`**: a review impressa num ingresso de papel; nota e título acima do picote, texto e data (fonte de impressão) abaixo; carimbo "VISTO" quando o filme foi assistido.
- **`DiaryRow`**: entrada do diário no ingresso de papel, com as marcas do usuário no canhoto.
- **Meu diário** é a "sessão" do próprio usuário: usa o **ingresso neutro** (`card`), não uma cor de sessão, e o mesmo filtro com círculo à mão das categorias, com a contagem em fonte de impressão.

## 6. Movimento

Poucos movimentos: o ✶ do loading, o aperto do ingresso ao tocar (`TicketPressStyle`), a troca suave do título da home e a ✶ da nota "crescendo" ao ser marcada, com feedback tátil. Todos respeitam *Reduzir Movimento* ou são curtos o suficiente para não incomodar.

## 7. Escrita

Português do Brasil, frases curtas, sem caixa alta em rótulos (exceto dentro de carimbos), sem pontos médios como separador.
