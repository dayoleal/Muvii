<!--
  APP_STORE_LISTING.md
  MovieCatalog

  Criado por Dayô Araújo em 24/10/26.
-->

# Muvi — textos para o App Store Connect

Copie cada campo para o App Store Connect. Os limites de caracteres são os da Apple.

---

## Português (Brasil) — idioma principal

**Nome do app** (máx. 30)
```
Muvi: Diário de Filmes
```

**Subtítulo** (máx. 30)
```
Descubra, salve e avalie
```

**Texto promocional** (máx. 170 — pode ser alterado sem nova versão)
```
Descubra o que assistir hoje e guarde cada filme no seu diário. Favorite, marque como assistido e escreva suas reviews, tudo num app leve e bonito.
```

**Palavras-chave** (máx. 100, separadas por vírgula, sem espaços)
```
filmes,cinema,review,favoritos,lançamentos,clássicos,indie,assistidos,catálogo,elenco,avaliação
```

**Descrição** (máx. 4000)
```
Muvi é o seu diário de cinema. Explore o que está em alta, encontre filmes que valem a sessão e registre tudo o que você assistiu, do jeito que você sente.

DESCUBRA
• Sessões para todo gosto: Populares, Em Cartaz, Clássicos e Indie
• Busca rápida por título
• Filtros por ano de lançamento, gêneros e idioma original
• Role sem parar: novos filmes carregam conforme você explora

CONHEÇA CADA FILME
• Sinopse, nota, gêneros e duração
• Diretor, data de lançamento, idiomas e situação
• Elenco com foto de cada pessoa

GUARDE NO SEU DIÁRIO
• Favorite os filmes que você ama
• Marque o que já assistiu
• Escreva suas próprias reviews e edite quando quiser
• Veja tudo em "Meu diário", com filtros por favoritos, assistidos e reviews

PENSADO COM CUIDADO
• Visual inspirado em ingressos de cinema, papel e carimbos
• Compatível com VoiceOver
• Sem cadastro, sem conta e sem anúncios
• Seu diário fica salvo no seu aparelho; nenhum dado pessoal é coletado

Muvi usa a API do TMDB, mas não é endossado nem certificado pelo TMDB.
This product uses the TMDB API but is not endorsed or certified by TMDB.
```

**Novidades desta versão** (máx. 4000)
```
Primeira versão do Muvi! Descubra filmes, favorite, marque como assistido e escreva suas reviews no seu diário.
```

---

## English (U.S.) — localização adicional

**Name** (max 30)
```
Muvi: Movie Diary
```

**Subtitle** (max 30)
```
Discover, save and review
```

**Promotional text** (max 170)
```
Find what to watch tonight and keep every film in your own diary. Favorite, mark as watched and write your reviews, all in one light, good-looking app.
```

**Keywords** (max 100)
```
movies,cinema,film,reviews,favorites,watchlist,now playing,classics,indie,cast,ratings,tracker,log
```

**Description** (max 4000)
```
Muvi is your movie diary. Explore what's trending, find films worth your evening and log everything you watch, the way you feel it.

DISCOVER
• Sessions for every taste: Popular, Now Playing, Classics and Indie
• Fast search by title
• Filters for release year, genres and original language
• Endless scrolling: more films load as you explore

KNOW EVERY FILM
• Synopsis, rating, genres and runtime
• Director, release date, languages and status
• Cast with a photo of each person

KEEP IT IN YOUR DIARY
• Favorite the films you love
• Mark what you've watched
• Write your own reviews and edit them anytime
• See it all in "My diary", filtered by favorites, watched and reviews

MADE WITH CARE
• A look inspired by cinema tickets, paper and rubber stamps
• VoiceOver compatible
• No sign-up, no account and no ads
• Your diary stays on your device; no personal data is collected

Movie information is in English.

This product uses the TMDB API but is not endorsed or certified by TMDB.
```

**What's New**
```
First release of Muvi! Discover films, favorite them, mark them as watched and write reviews in your diary.
```

---

## Campos gerais

| Campo | Valor sugerido |
|---|---|
| Categoria principal | Entretenimento |
| Categoria secundária | Estilo de vida (opcional) |
| Preço | Grátis |
| Direitos autorais | `2026 Dayô Araújo` |
| URL de suporte (obrigatória) | Uma página sua (GitHub Pages, Notion público, etc.) com um e-mail de contato |
| URL de política de privacidade (obrigatória) | Uma página sua; texto sugerido abaixo |
| Classificação etária | Responda o questionário com "nenhum" em tudo; o app mostra pôsteres e sinopses de filmes de todos os tipos, então a Apple pode sugerir 12+ ou 17+ conforme as respostas sobre "conteúdo gerado por terceiros". Responda com honestidade. |
| Privacidade do app ("nutrition labels") | **Dados não coletados** (o diário fica só no aparelho e o app não usa SDKs de análise nem publicidade) |
| Criptografia | Já configurado no projeto (`ITSAppUsesNonExemptEncryption = NO`): o app usa apenas HTTPS padrão |
| Login para revisão | Não precisa de conta |

**Notas para a revisão da Apple** (campo "Notes")
```
O app não exige login. Todo o conteúdo de filmes vem da API pública do TMDB (themoviedb.org) e a atribuição exigida pelo TMDB está em "Meu diário" > ícone de informação (canto superior direito). O diário (favoritos, assistidos e reviews) é salvo apenas no aparelho. Para testar: abra qualquer filme, toque em "Favoritar" e depois em "Meu diário".
```

**Texto-base da política de privacidade** (adapte e publique em uma página sua)
```
Política de Privacidade do Muvi

O Muvi não coleta, armazena em servidores nem compartilha dados pessoais. Seu diário (favoritos, filmes assistidos e reviews) fica salvo apenas no seu aparelho.

Para mostrar informações de filmes, o app faz consultas à API do TMDB (The Movie Database). Essas consultas incluem os termos que você busca e os filtros que você escolhe, e podem expor o endereço IP do seu aparelho ao TMDB, como em qualquer acesso à internet. A política do TMDB está em https://www.themoviedb.org/privacy-policy.

O Muvi não usa anúncios, rastreamento nem ferramentas de análise.

Dúvidas: [seu e-mail]
Última atualização: 24/10/2026
```

---

## Antes de enviar (checklist)

1. **Gere um token novo no TMDB** e coloque em `Secrets.plist` (o antigo apareceu no histórico do git, veja o resumo da conversa).
2. Faça o Archive em **Release** com `Secrets.plist` presente na pasta `Config` (ele entra no app pelo Xcode).
3. Confirme o nome "Muvi: Diário de Filmes" disponível no App Store Connect; se não estiver, ajuste o nome (o nome na tela inicial, `Muvi`, já está definido no projeto).
4. Capturas de tela: iPhone 6,9" (obrigatório). O app é só iPhone.
5. O alvo de implantação é **iOS 26.2**; só aparelhos com essa versão ou mais nova poderão instalar.
6. Se um dia o app for pago ou tiver anúncios/compras, o TMDB exige licença comercial.
