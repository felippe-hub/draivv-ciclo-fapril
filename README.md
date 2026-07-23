# Draivv × Ciclo Fapril, S.A.

Proposta comercial em página única: prospecção outbound (**Draivv Reach**) e
autoridade em pesquisa e IA (**Draivv Rank**), em português europeu, sem valores.

Site estático. Sem framework, sem bundler, sem passo de build.

## Estrutura

```
index.html                    marcação e conteúdo
assets/css/styles.css         folha de estilos completa
assets/js/main.js             barra de progresso, revelação e contadores
assets/img/draivv-logo.png    lockup oficial (navbar)
assets/img/draivv-symbol.svg  símbolo vectorizado, fill="currentColor"
assets/img/favicon.svg        símbolo em Electric Blue
assets/img/og-image.png       cartão de partilha 1200×630
fotos/                        fotografias da equipa (ver fotos/LEIA-ME.txt)
vercel.json                   cabeçalhos, cache e configuração de deploy
robots.txt                    bloqueio de indexação (documento reservado)
package.json                  apenas o servidor local; não há dependências
deploy.sh                     publicação completa num comando
```

## Correr localmente

```bash
npm run dev          # http://localhost:3000
```

Ou, sem Node:

```bash
python3 -m http.server 3000
```

Abrir o `index.html` directamente também funciona — todos os caminhos são relativos.

## Deploy

Um comando, a partir desta pasta:

```bash
bash deploy.sh
```

Verifica as ferramentas, faz o commit, cria o repositório privado no GitHub,
liga o projeto à Vercel e publica em produção. Devolve o URL no fim.
Pode ser corrido as vezes que forem precisas — a partir da segunda limita-se
a enviar as alterações novas e a republicar.

A autenticação fica do teu lado: se faltar, o script pára e diz-te o que correr
(`gh auth login` ou `vercel login`). Não guarda nem pede credenciais.

Depois do primeiro deploy, cada `git push` para `main` publica automaticamente.
O `package.json` não tem script `build`, e o `vercel.json` fixa
`framework: null` e `outputDirectory: "."` — nada é compilado.

### Variáveis opcionais

```bash
GH_OWNER=outra-conta REPO_NAME=outro-nome bash deploy.sh
```

## Notas de implementação

- **Os ícones ficam inline no `index.html`**, num sprite `<symbol>`. Referências
  a ficheiros SVG externos (`<use href="sprite.svg#id">`) não funcionam no Safari
  sem polyfill — por isso o sprite não foi extraído para `assets/`.
- **O símbolo da marca no diagrama também é inline**, porque é animado e recebe
  cor da paleta. Para o usar noutro sítio, `assets/img/draivv-symbol.svg` está
  pronto com `fill="currentColor"`.
- **Movimento**: tudo respeita `prefers-reduced-motion`. Há também folha de
  impressão — o documento sai limpo em PDF via Ctrl/Cmd+P.

## Antes de partilhar o link

- [ ] Colocar as três fotografias em `fotos/` (`felippe.jpg`, `caturna.jpg`, `osanai.jpg`)
- [ ] Confirmar o e-mail em «Estratégia comercial» (secção 08)
- [ ] Reconfirmar as observações da secção 02 na data do envio

---

Documento reservado. Não indexável.
